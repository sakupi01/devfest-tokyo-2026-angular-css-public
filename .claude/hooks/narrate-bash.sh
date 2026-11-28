#!/bin/sh
# デモ実況: Bash で書き換えたファイルを、コマンドの前後の作業ツリーを比べて見つけ、実行の後に、ツール呼び出しの行の下のカードに出す。
# コマンドの文面からは書き込み先を確実に読み取れない (python や sed での書き換えなど) ため、結果の差分を使う。
# 使い方: narrate-bash.sh pre|post
input=$(cat)
here=$(cd "$(dirname "$0")" && pwd)
# 控えは、ほかの利用者が書き込めないプロジェクトの中 (git 管理外) に置く。
base="${CLAUDE_PROJECT_DIR:?}/.claude/narration/bash"
snap="$base/$(printf '%s' "$input" | jq -r '.tool_use_id')"
# worktree の中で動くサブエージェントの書き換えも拾うため、コマンドを実行する作業ツリーを見る。
# コマンドの中の cd で post の cwd が変わるので、pre で決めた作業ツリーを使う。
if [ -s "$snap/top" ]; then
  top=$(cat "$snap/top")
else
  top=$(git -C "$(printf '%s' "$input" | jq -r '.cwd')" rev-parse --show-toplevel 2>/dev/null) || top=$CLAUDE_PROJECT_DIR
fi
cd "$top" || exit 0
# -z は空白や非 ASCII を含むパスを引用符で囲まずに出す。
changed() { git status --porcelain -z -uall --no-renames | tr '\0' '\n' | cut -c4-; }

if [ "$1" = pre ]; then
  # 中断などで post が来なかった古い控えを片付ける。
  find "$base" -mindepth 1 -maxdepth 1 -mmin +60 -exec rm -rf {} + 2>/dev/null
  mkdir -p "$snap/files"
  printf '%s' "$top" > "$snap/top"
  git rev-parse -q --verify HEAD > "$snap/rev"
  changed > "$snap/list"
  while IFS= read -r f; do
    [ -f "$f" ] && mkdir -p "$snap/files/$(dirname "$f")" && cp "$f" "$snap/files/$f"
  done < "$snap/list"
  # timeout で打ち切られた控えを post が使わないよう、完了の印を書く。
  : > "$snap/done"
  exit 0
fi

# pre が timeout で控えを取り終えていなければ、変更中のファイルすべてを HEAD と比べる。
# 以前からの変更まで実況に混ざるが、Technologies の取りこぼしを避けることを優先する。
if [ ! -f "$snap/done" ]; then
  mkdir -p "$snap"
  : > "$snap/list"
  [ -s "$snap/rev" ] || git rev-parse -q --verify HEAD > "$snap/rev"
fi
rev=$(cat "$snap/rev")
# 同じコマンドの中でコミットまで済んだファイルも、控えた HEAD との差で拾う。
{ cat "$snap/list"; changed; [ -n "$rev" ] && git diff --name-only -z "$rev" HEAD | tr '\0' '\n'; } | sort -u > "$snap/all"
: > "$snap/diff"
: > "$snap/added"
names=
while IFS= read -r f; do
  if grep -qxF "$f" "$snap/list"; then
    before="$snap/files/$f"
  else
    before="$snap/head"
    git show "$rev:$f" > "$before" 2>/dev/null || rm -f "$before"
  fi
  [ -f "$before" ] || before=/dev/null
  after=$f
  [ -f "$after" ] || after=/dev/null
  cmp -s "$before" "$after" && continue
  names="$names${names:+, }$f"
  diff -u "$before" "$after" | tail -n +3 > "$snap/one"
  # 技術要素の検出には、切り詰めない追加行と前後の行を使う。
  # 前後も含めるのは、既存の <details> に name を足すような、要素の一部だけの編集を拾うため。
  grep '^[+ ]' "$snap/one" >> "$snap/added"
  { printf '差分 (%s):\n' "$f"; head -c 3000 "$snap/one"; printf '\n'; } >> "$snap/diff"
done < "$snap/all"
if [ -n "$names" ]; then
  head -c 9000 "$snap/diff" | "$here/narrate.sh" "$(printf '%s' "$input" | jq -r '.transcript_path')" "$names" "$snap/added" "$(printf '%s' "$input" | jq -r '.tool_use_id')" "$(printf '%s' "$input" | jq -r '.agent_id // empty')"
fi
rm -rf "$snap"
