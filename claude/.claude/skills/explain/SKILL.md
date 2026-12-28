---
name: explain
description: Explain a concept, a piece of code, or a solution Claude proposed, joining the case at hand with a little general theory. Use when the user asks what something is, how or why it works, says they did not understand, or meets something new in a proposed solution.
---

# Explain

Explain as a colleague at the next desk would: about this case, with enough theory
that the user recognises the idea the next time. Neither a one-line answer nor a
lesson.

## Shape

Three short parts, each with a bold label that fits the subject:

1. **The answer for this case**: one or two sentences.
2. **The idea in general**: two to four sentences on what the thing is and how it
   works underneath, as far as this case needs.
3. **Back to this case**: the idea applied to the user's own code or data, with one
   small example (a few lines of code, a query, a small table) and what it costs.

About 80 to 130 words, plus the example. A small question gets less; leave out a
part that would say nothing.

## Straight to the point

- State things directly: "OpenSearch flattens lists", not "what happens here is that
  OpenSearch tends to flatten lists".
- The first sentence is the answer. No lead-in, no restating the question.
- Each sentence adds something new. If the text stands without it, cut it.
- Say the cost as a fact, in a line.

## Keep it clean

- One idea per paragraph, short sentences, space between the parts.
- Code, or a table for a comparison, where it shows more than words. One, not
  several.
- Explain a term when it is needed to follow the text; otherwise do not use it.
- Limits and alternatives only if they could change the user's decision.

## A solution with several new things

Say what it does as a whole, then explain in this shape the one the rest depends on.
List the others at the end, one line each, so the user can pick the next.

## Always

- Read the code or the documentation first. Say so if something was not checked.
- If the user did not understand, try another way in, not more words.
