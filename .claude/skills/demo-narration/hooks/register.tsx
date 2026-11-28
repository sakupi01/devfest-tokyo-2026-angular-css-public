import type { EngineInterface, Register, Timer } from 'claude-code'

// .claude/hooks/narrate.sh がツール呼び出しごとに書く実況。
type Item = { name?: string; requirement?: string; text: string }
type Narration = { target: string; technologies: string[]; items: Item[] }

// 実況を付けうるツール。ほかのツールの行ではファイルを探さない。
const NARRATED = new Set(['Write', 'Edit', 'MultiEdit', 'Bash'])

const cards = new Map<string, Narration>()

// 書き込む側の narrate.sh と同じ CLAUDE_PROJECT_DIR から、実況のファイルの場所を決める。
async function pathOf($: EngineInterface, id: string) {
  const { CLAUDE_PROJECT_DIR } = await $.process.hookEnv()
  return `${CLAUDE_PROJECT_DIR}/.claude/narration/${id}.json`
}

async function load($: EngineInterface, id: string) {
  const cached = cards.get(id)
  if (cached) return cached
  const path = await pathOf($, id)
  if (!(await $.fs.exists(path))) return undefined
  const card = JSON.parse(await $.fs.read(path)) as Narration
  cards.set(id, card)
  return card
}

// 出ている実況。プロンプトの上の帯に出し、会話のスクロールで流れないようにする。
let latest: Narration | undefined

// 読み切れるよう、出した実況は次の実況が来ても MIN_SHOWN_MS は替えない。
const MIN_SHOWN_MS = 3_000
// 後の作業と取り違えないよう、出した実況は AUTO_CLOSE_MS で消す。
const AUTO_CLOSE_MS = 15_000

// MIN_SHOWN_MS の間に来た実況。出した順に1件ずつ出す。
const waiting: Narration[] = []
let isHeld = false
let timer: Timer | undefined

function display($: EngineInterface, card: Narration) {
  latest = card
  isHeld = true
  timer?.cancel()
  timer = $.clock.after(MIN_SHOWN_MS, () => release($))
  $.ui.invalidate('ui.render')
}

function release($: EngineInterface) {
  isHeld = false
  const next = waiting.shift()
  if (next) return display($, next)
  timer = $.clock.after(AUTO_CLOSE_MS - MIN_SHOWN_MS, () => {
    latest = undefined
    $.ui.invalidate('ui.render')
  })
}

async function show($: EngineInterface, tool: string, id: string) {
  if (!NARRATED.has(tool)) return
  const card = await load($, id)
  if (!card) return
  if (isHeld) waiting.push(card)
  else display($, card)
}

// tool.call のフックは、当たるツールのバックグラウンド化とライブ出力を止めるので使わない。
export const register: Register = on => {
  // 実況は、Edit・Write・MultiEdit では PreToolUse の設定フックが、Bash では PostToolUse の設定フックが書く。
  // 設定フックはこのフックの next の中で走るので、next の後には書き終わっている。
  on('classic.PostToolUse', async ($, e, next) => {
    const result = await next(e)
    await show($, e.tool_name, e.tool_use_id)
    return result
  })
  on('classic.PostToolUseFailure', async ($, e, next) => {
    const result = await next(e)
    await show($, e.tool_name, e.tool_use_id)
    return result
  })

  on('ui.render', { component: 'AbovePrompt' }, async ($, e, next) => {
    const card = latest
    if (e.props.hasSurvey || !card) return next(e)
    const { Box, Text } = $.ui.resolve(e)
    return (
      <Box flexDirection="column" borderStyle="round" borderColor="claude" paddingX={1}>
        <Text bold>🎙️ {card.target}</Text>
        {card.technologies.length > 0 ? (
          <Text bold color="suggestion">
            🧩 {card.technologies.join(' / ')}
          </Text>
        ) : null}
        {card.items.map(item =>
          item.name ? (
            <Box flexDirection="column" marginTop={1}>
              <Text bold color="success">
                ✨ {item.name}
                {item.requirement ? <Text color="subtle"> ({item.requirement})</Text> : null}
              </Text>
              <Text>{'   '}{item.text}</Text>
            </Box>
          ) : (
            <Box marginTop={1}>
              <Text>{item.text}</Text>
            </Box>
          ),
        )}
      </Box>
    )
  })
}
