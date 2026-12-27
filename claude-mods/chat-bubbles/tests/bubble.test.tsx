import { expect, test } from 'claude-code/testing'

const base = { plugin: 'chat-bubbles', surface: 'terminal', component: 'UserMessage' } as const
const own = { origin: { kind: 'composer' }, isExpanded: true } as const

async function draw($: any, text: string, columns: number, extra: object = {}) {
  const ui = await $.ui.mount({ ...base, props: { ...own, text, ...extra }, viewport: { columns, rows: 40 } })
  const json = JSON.stringify(await ui.drawn())
  await ui.unmount()
  const top = json.match(/▗(▄*)▖/)
  // Body width: the top cap spans it exactly.
  return { width: top?.[1] !== undefined ? top[1].length + 2 : undefined, json }
}

test('a short prompt is as wide as its text plus padding', async $ => {
  expect((await draw($, 'ναι push', 200)).width).toBe(8 + 4)
})

test('a long prompt stops at 110 columns on a wide view', async $ => {
  expect((await draw($, 'x'.repeat(300), 200)).width).toBe(110)
})

test('a long prompt stops at 85% on a narrow view', async $ => {
  expect((await draw($, 'x'.repeat(300), 80)).width).toBe(68)
})

test('the tail steps two cells past the body', async $ => {
  const r = await draw($, 'ναι push', 200)
  expect(r.json).toContain('▗' + '▄'.repeat(10) + '▖')
  expect(r.json).toContain('▝' + '▀'.repeat(12) + '▘')
  expect(r.json).toContain('▖')
})

test('a background task notification keeps the engine look', async $ => {
  const r = await draw($, 'done', 200, { origin: { kind: 'task-notification' }, task: { id: 't1' } })
  expect(r.json).not.toContain('▗')
})

test('replies keep the engine drawing, tables included', async $ => {
  for (const text of ['Done.', '| a | b |\n|---|---|\n| 1 | 2 |']) {
    const ui = await $.ui.mount({
      plugin: 'chat-bubbles', surface: 'terminal', component: 'AssistantMessage',
      props: { text, isFirstOfReply: true }, viewport: { columns: 120, rows: 40 },
    })
    expect(JSON.stringify(await ui.drawn())).not.toContain('▗')
    await ui.unmount()
  }
})
