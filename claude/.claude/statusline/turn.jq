# Sums token usage of the current/last turn from a Claude Code transcript (JSONL).
# A turn starts at the last real user prompt (string content, not meta, not sidechain).
# Assistant entries repeat once per content block with the same message.id: keep the last per id.
# Usage: jq -n -c -f turn.jq transcript.jsonl
def h: if . >= 1000000 then ((. / 100000 | round) / 10 | tostring) + "M"
       elif . >= 1000 then ((. / 100 | round) / 10 | tostring) + "k"
       else tostring end;

reduce inputs as $e ({u: {}, start: null};
  if $e.type == "user" and ($e.isMeta | not) and ($e.isSidechain | not)
     and (($e.message.content | type) == "string")
  then {u: {}, start: $e.timestamp}
  elif $e.type == "assistant" and ($e.isSidechain | not) and ($e.message.usage != null)
  then .u[$e.message.id] = $e.message.usage
  else . end)
| .start as $start
| [.u[]] as $us
| {
    start: $start,
    calls: ($us | length),
    fresh: ($us | map(.input_tokens // 0) | add // 0),
    cache_read: ($us | map(.cache_read_input_tokens // 0) | add // 0),
    cache_write: ($us | map(.cache_creation_input_tokens // 0) | add // 0),
    out: ($us | map(.output_tokens // 0) | add // 0)
  }
| .in = (.fresh + .cache_read + .cache_write)
| .cached_pct = (if .in > 0 then (.cache_read * 100 / .in | floor) else 0 end)
| .uncached = (.fresh + .cache_write)          # input billed at (or above) full price
| .in_h = (.in | h) | .out_h = (.out | h) | .total_h = ((.in + .out) | h)
| .uncached_h = (.uncached | h) | .cache_read_h = (.cache_read | h)
