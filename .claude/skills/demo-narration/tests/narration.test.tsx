import { expect, mock, test } from 'claude-code/testing'
import type { Engine, On } from 'claude-code/testing'

const BAND = {
  plugin: 'demo-narration',
  surface: 'terminal',
  component: 'AbovePrompt',
  props: { hasSurvey: false },
} as const

// narrate.sh が書いた実況のファイルを、テストのフックで置き換える。
function narrations(on: On, targets: Record<string, string>) {
  // 設定フックの代わり。実況のファイルを書き終えた後の状態から始める。
  on('classic.PostToolUse', () => ({}))
  on('process.hookEnv', () => ({ value: { CLAUDE_PROJECT_DIR: '/project' } }))
  on('fs.exists', (_, e) => ({ value: idOf(e.path) in targets }))
  on('fs.read', (_, e) => ({
    value: JSON.stringify({ target: targets[idOf(e.path)], technologies: [], items: [] }),
  }))
}

function idOf(path: string) {
  return path.replace(/^.*\//, '').replace(/\.json$/, '')
}

async function edit($: Engine, id: string) {
  await $.classic.PostToolUse({
    tool_name: 'Edit',
    tool_input: {},
    tool_response: {},
    tool_use_id: id,
  })
}

async function shown($: Engine) {
  const ui = await $.ui.mount(BAND)
  const title = await ui.find({ type: 'Text', text: /🎙️/ })
  await ui.unmount()
  return title?.text
}

test('実況は 15 秒で消える', async ($, on) => {
  const clock = mock.clock(on)
  narrations(on, { a: 'a.ts' })

  await edit($, 'a')
  expect(await shown($)).toBe('🎙️ a.ts')

  await clock.advance(14_999)
  expect(await shown($)).toBe('🎙️ a.ts')

  await clock.advance(1)
  expect(await shown($)).toBeUndefined()
})

test('続く実況は、前の実況を 3 秒出してから出す', async ($, on) => {
  const clock = mock.clock(on)
  narrations(on, { a: 'a.ts', b: 'b.ts', c: 'c.ts' })

  await edit($, 'a')
  await clock.advance(1_000)
  await edit($, 'b')
  await edit($, 'c')
  expect(await shown($)).toBe('🎙️ a.ts')

  await clock.advance(1_999)
  expect(await shown($)).toBe('🎙️ a.ts')

  await clock.advance(1)
  expect(await shown($)).toBe('🎙️ b.ts')

  await clock.advance(3_000)
  expect(await shown($)).toBe('🎙️ c.ts')

  // 消える時刻は、c を出した時から数える。
  await clock.advance(14_999)
  expect(await shown($)).toBe('🎙️ c.ts')

  await clock.advance(1)
  expect(await shown($)).toBeUndefined()
})

test('3 秒を過ぎた実況は、次の実況ですぐに替わる', async ($, on) => {
  const clock = mock.clock(on)
  narrations(on, { a: 'a.ts', b: 'b.ts' })

  await edit($, 'a')
  await clock.advance(4_000)
  await edit($, 'b')
  expect(await shown($)).toBe('🎙️ b.ts')

  // 消える時刻は、b を出した時から数える。
  await clock.advance(14_999)
  expect(await shown($)).toBe('🎙️ b.ts')
})

test('実況の無いツールは、出ている実況を替えない', async ($, on) => {
  mock.clock(on)
  narrations(on, { a: 'a.ts' })

  await edit($, 'a')
  await edit($, 'none')
  expect(await shown($)).toBe('🎙️ a.ts')
})
