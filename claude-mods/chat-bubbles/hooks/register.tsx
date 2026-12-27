import type { Register } from 'claude-code'

// ── Layout ───────────────────────────────────────────────────────────────────
// Your prompts are bubbles on the right; Claude's replies stay plain text on the
// left, as the engine draws them (it lays tables and code out to the whole width).
// A bubble is as wide as its longest line plus padding, capped at the smaller of
// a share of the view and a column count, so long messages share one width.
const USER = { share: 0.85, max: 110 }
const PAD_X = 2
// The tail steps out two cells to the right (see caps()).
const TAIL = 2
const PLACEHOLDER = 'Γράψε κάτι…'

// ── Colors ───────────────────────────────────────────────────────────────────
// The bubbles' colors live here only; everything else comes from the theme
// (~/.claude/themes/mono.json), referenced by its key names.
const COLORS = {
  userFill: '#2c3a52',
  userText: '#e6e9ef',
  userHover: '#34445f',
  duration: 'subtle', // theme key
} as const

// ── Text measuring ───────────────────────────────────────────────────────────
// Terminal cells a character takes: 2 for wide (CJK, emoji), 0 for combining marks.
function cellWidth(cp: number): number {
  if ((cp >= 0x0300 && cp <= 0x036f) || (cp >= 0x200b && cp <= 0x200f) || cp === 0xfe0f) return 0
  if (
    (cp >= 0x1100 && cp <= 0x115f) || (cp >= 0x2e80 && cp <= 0xa4cf) ||
    (cp >= 0xac00 && cp <= 0xd7a3) || (cp >= 0xf900 && cp <= 0xfaff) ||
    (cp >= 0xfe30 && cp <= 0xfe4f) || (cp >= 0xff00 && cp <= 0xff60) ||
    (cp >= 0xffe0 && cp <= 0xffe6) || (cp >= 0x1f300 && cp <= 0x1faff) ||
    (cp >= 0x20000 && cp <= 0x3fffd)
  ) return 2
  return 1
}

function longestLine(text: string): number {
  let longest = 0
  for (const line of text.split('\n')) {
    let w = 0
    for (const ch of line) w += cellWidth(ch.codePointAt(0) ?? 0)
    longest = Math.max(longest, w)
  }
  return longest
}

function bubbleWidth(content: number, columns: number): number {
  const max = Math.max(20, Math.min(Math.floor(columns * USER.share), USER.max))
  return Math.min(max, content + PAD_X * 2)
}

// Half-height caps drawn with block characters: the fill covers only the inner
// half of the rows above and below the body, and corner quadrants round it off.
// The bottom cap runs TAIL cells past the body; with a quadrant beside the body's
// last row it makes the tail.
function caps(width: number) {
  return {
    top: '▗' + '▄'.repeat(width - 2) + '▖',
    bottom: '▝' + '▀'.repeat(width) + '▘',
  }
}

function duration(ms: number): string {
  const s = Math.max(1, Math.round(ms / 1000))
  return s < 60 ? `${s}s` : `${Math.floor(s / 60)}m ${s % 60}s`
}

// ── Hooks ────────────────────────────────────────────────────────────────────
export const register: Register = on => {
  // Your prompts: a bubble on the right.
  on('ui.render', { component: 'UserMessage' }, async ($, e, next) => {
    const p = e.props
    // Only what you typed: notifications, peers and teammates keep the engine's look.
    const isOwn =
      !p.task && !p.from &&
      (p.origin.kind === 'composer' || p.origin.kind === 'bridge' || p.origin.kind === 'unclassified')
    if (!isOwn || e.surface !== 'terminal' || p.text.trim() === '') return next(e)

    const { Box, Text } = $.ui.resolve(e)
    const text = p.text.replace(/\t/g, '    ').replace(/\s+$/, '')
    const width = bubbleWidth(longestLine(text), e.viewport?.columns ?? 100)
    const { top, bottom } = caps(width)
    // The whole bubble lights under the pointer, as the engine's row does.
    const scope = `bubble-${e.requestId}`.slice(0, 64)
    const edge = { color: COLORS.userFill, hover: { scope, color: COLORS.userHover } }

    return (
      <Box flexDirection="row" justifyContent="flex-end" width="100%" marginY={1}>
        <Box flexDirection="column" width={width + TAIL}>
          <Text {...edge}>{top + ' '.repeat(TAIL)}</Text>
          <Box flexDirection="row">
            <Box
              width={width}
              paddingX={PAD_X}
              backgroundColor={COLORS.userFill}
              hover={{ scope, backgroundColor: COLORS.userHover }}
            >
              <Text color={COLORS.userText}>{text}</Text>
            </Box>
            <Box width={1} flexDirection="column" justifyContent="flex-end">
              <Text {...edge}>▖</Text>
            </Box>
          </Box>
          <Text {...edge}>{bottom}</Text>
        </Box>
      </Box>
    )
  })

  // The line closing a turn ("Cogitated for 2s · done 11:42 AM"): just the duration.
  on('ui.render', { component: 'TurnDuration' }, async ($, e, next) => {
    // ctrl+o keeps the full line; a line waiting on background agents keeps its words.
    if (e.surface !== 'terminal' || e.props.isExpanded || e.props.waitingFor) return next(e)

    const { Box, Text } = $.ui.resolve(e)

    return (
      <Box paddingLeft={PAD_X}>
        <Text color={COLORS.duration}>{duration(e.props.durationMs)}</Text>
      </Box>
    )
  })

  // The hint in a new session's empty prompt.
  on('ui.render', { component: 'Placeholder' }, ($, e, next) =>
    next({ ...e, props: { ...e.props, text: PLACEHOLDER } }),
  )
}
