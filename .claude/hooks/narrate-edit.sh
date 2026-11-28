#!/bin/sh
# デモ実況: Edit・Write・MultiEdit で行う編集の意図を、ツール呼び出しの行の下のカードに出す。
input=$(cat)
rel=$(printf '%s' "$input" | jq -r '. as $i | $i.tool_input.file_path | ltrimstr($i.cwd + "/")')
transcript=$(printf '%s' "$input" | jq -r '.transcript_path')
file=$(printf '%s' "$input" | jq -r '.tool_input.file_path')
[ -f "$file" ] || file=/dev/null
added=$(mktemp)
trap 'rm -f "$added"' EXIT
# 技術要素の検出には、切り詰めない追加側の内容と、置き換える箇所の前後を使う。
# 前後も含めるのは、既存の <details> に name を足すような、要素の一部だけの編集を拾うため。
printf '%s' "$input" | jq -r --rawfile f "$file" '
  def around: . as $o | ($f | index($o)) as $i
    | if $i == null then "" else $f[([$i - 400, 0] | max):($i + ($o | length) + 400)] end;
  if .tool_name == "Write" then .tool_input.content
  elif .tool_name == "MultiEdit" then .tool_input.edits | map(.new_string, (.old_string | around)) | join("\n")
  else .tool_input.new_string, (.tool_input.old_string | around) end' > "$added"
printf '%s' "$input" | jq -r '
  def pair: "変更前:\n" + (.old_string | .[0:1500]) + "\n\n変更後:\n" + (.new_string | .[0:1500]);
  if .tool_name == "Write" then "新しい内容:\n" + (.tool_input.content | .[0:2500])
  elif .tool_name == "MultiEdit" then .tool_input.edits | map(pair) | join("\n\n")
  else .tool_input | pair end' | "$(dirname "$0")/narrate.sh" "$transcript" "$rel" "$added" "$(printf '%s' "$input" | jq -r '.tool_use_id')" "$(printf '%s' "$input" | jq -r '.agent_id // empty')"
