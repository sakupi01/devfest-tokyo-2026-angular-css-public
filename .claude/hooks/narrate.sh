#!/bin/sh
# デモ実況の共通部: 変更の意図を軽いモデルに説明させ、ツール呼び出しごとの JSON に書く。
# JSON は demo-narration プラグイン (.claude/skills/demo-narration) が読み、ツール呼び出しの行の下にカードで描く。
# フックの systemMessage はログの体裁でしか出ず、メインのモデルに書き写させる指示は守られなかったため。
# 使い方: narrate.sh <transcript_path> <対象ファイル> <追加した内容のファイル> <tool_use_id> [agent_id]
# サブエージェントのツール呼び出しの行はメインの画面に出ないため、agent_id があるときは systemMessage で出す。
#   標準入力: モデルに渡す変更内容 (長さを切り詰めたもの)
#   第3引数: 切り詰めていない、追加した側の内容。計画の Technologies の技術要素の検出に使う。
# 技術要素の検出は technologies.tsv の正規表現で機械的に行い、見落としを出さないことを優先する。
# 該当した技術名は、モデルの出力に依らず見出しに出す。
transcript=$1
target=$2
added=$3
tool_use_id=$4
agent=$5
here=$(cd "$(dirname "$0")" && pwd)
change=$(cat)

hits=
evidence=
tab=$(printf '\t')
while IFS="$tab" read -r name re; do
  if grep -Eq -- "$re" "$added"; then
    hits="$hits${hits:+ / }$name"
    evidence="$evidence- $name:
$(grep -E -m 3 -- "$re" "$added" | cut -c1-200)
"
  fi
done < "$here/technologies.tsv"

technologies=$(awk '/^## Technologies/{on=1; print FILENAME; next} /^## /{on=0} on && NF' "$CLAUDE_PROJECT_DIR"/docs/step-*/plan.md 2>/dev/null)
context=$(jq -rs '
  (map(select(.type == "user" and (.message.content | type) == "string")) | last | .message.content // "") as $req
  | (map(select(.type == "assistant") | .message.content[]? | select(.type == "text") | .text) | .[-2:] | join("\n")) as $said
  | "依頼:\n" + $req + "\n\n直前の発言:\n" + $said' "$transcript")
prompt=$(printf '%s\n\n計画で名指しした技術要素:\n%s\n\n変更から検出した技術要素と該当行:\n%s\n\n対象ファイル: %s\n%s\n' \
  "$context" "$technologies" "${evidence:-なし}" "$target" "$change")

common='コードを読み上げず、意図として言い換えよ。渡された依頼・発言・計画・変更内容に書かれていない事柄 (製品名、会社名、書かれていない仕様や理由) を推測で書くな。日本語の敬体で、前置きや見出しを付けずに本文だけを書け。'
# 技術要素の有無で指示を分け、該当しない編集の説明に指示文が混ざらないようにする。
if [ -n "$hits" ]; then
  system="あなたはライブコーディングのデモの実況者である。デモの見どころは、計画で名指しした技術要素が使われる場面である。ファイルの編集 (1回の操作で複数のファイルを書くこともある) で使った技術要素を、画面を見ている視聴者へ説明せよ。検出した技術要素のうち変更で実際に使っているものをすべて取り上げ、検出は文字列の照合なので、変更で使っていないと読み取れるものは取り上げるな。技術要素ごとに1行を、「技術名<TAB>PRD の機能要件の名前<TAB>説明」の形で書け。区切りはタブ文字である。技術名は検出した技術要素の名前をそのまま使え。説明は、その技術で画面や挙動がどうなるかを、敬体の1〜2文で述べよ。この形の行のほかは何も書くな。$common"
else
  system="あなたはライブコーディングのデモの実況者である。ファイルの編集 (1回の操作で複数のファイルを書くこともある) で何をするかを、画面を見ている視聴者へ1文で述べよ。$common"
fi

# モデルが遅れても失敗しても、フックの timeout の前に見出しだけは出す。
out=$(mktemp)
trap 'rm -f "$out"' EXIT
printf '%s' "$prompt" | (cd /tmp && exec claude -p --setting-sources '' --strict-mcp-config --model haiku --no-session-persistence --tools '' \
  --system-prompt "$system" > "$out" 2>/dev/null) &
pid=$!
i=0
while kill -0 "$pid" 2>/dev/null && [ "$i" -lt 45 ]; do sleep 1; i=$((i + 1)); done
kill "$pid" 2>/dev/null
# 技術要素ごとの行「技術名<TAB>機能要件<TAB>説明」を項目にし、形の合わない行は段落にする。
# モデルがタブ文字の代わりに「<TAB>」と書くことがあるので、それも区切りとして扱う。
card=$(sed 's/<TAB>/	/g' "$out" | jq -R -s --arg target "$target" --arg hits "$hits" '{
  target: $target,
  technologies: ($hits | if . == "" then [] else split(" / ") end),
  items: [split("\n")[] | select(test("\\S")) | split("\t")
    | if length >= 3 then {name: .[0], requirement: .[1], text: (.[2:] | join(" "))} else {text: join(" ")} end]
}')

if [ -n "$agent" ]; then
  printf '%s' "$card" | jq -c '{systemMessage: ([
    "🎙️ " + .target,
    (if (.technologies | length) > 0 then "🧩 " + (.technologies | join(" / ")) else empty end),
    (.items[] | if .name then "- " + .name + " (" + .requirement + ")\n  " + .text else .text end)
  ] | join("\n"))}'
  exit 0
fi
dir="$CLAUDE_PROJECT_DIR/.claude/narration"
mkdir -p "$dir"
# 書きかけをプラグインに読ませないよう、書き終えてから名前を付け替える。
[ -n "$card" ] && printf '%s' "$card" > "$dir/$tool_use_id.json.tmp" && mv "$dir/$tool_use_id.json.tmp" "$dir/$tool_use_id.json"
