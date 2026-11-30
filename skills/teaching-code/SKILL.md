---
name: teaching-code
description: Explain a programming topic as documentation, with the realistic options, when each one is the right pick and why, and general examples. Use whenever the user asks how something works, what a concept, API, pattern, library, or language feature is, "what are my options for X", "which should I use", "explain X", "teach me X", or wants to compare approaches, even if they never say "documentation". Prefer this over a short answer whenever a choice between approaches exists.
---

> **Git:** whenever this skill changes files in a git repo (branches, commits, PRs, merges), also follow the `git-workflow` skill.

# Teaching code

The user is asking to understand something, not just to get it done. A bare
answer teaches one path and hides the others. Give them the map: what the thing
is, the options, how to choose, and a small example of each.

## How to respond

Use this shape, and drop any section that adds nothing for the question.

1. **What it is.** Two to four sentences: the concept, the problem it solves,
   and where it shows up. Define jargon the first time it appears.
2. **Options.** Every realistic approach, not just the popular one. Usually 2-5.
   For each option:
   - **What it is**: one line.
   - **Use it when**: the concrete situation where it wins.
   - **Why**: the property that makes it win (speed, simplicity, safety,
     flexibility, fewer dependencies).
   - **Watch out for**: the main cost or trap.
   - **Example**: a short, general, runnable snippet.
3. **Comparison.** A small table when there are 3+ options: rows are options,
   columns are the deciding factors (complexity, performance, when it breaks).
4. **How to choose.** A short decision rule: "if X, pick A; if Y, pick B;
   otherwise default to C." Name the default so the user is never stuck.
5. **Common mistakes.** Only the ones that actually bite beginners.

If the user's question is about their own code, ground the examples in their
language, framework and version, and point at which option fits their code.
Check the repo before assuming a stack.

## Examples

Examples are the part people remember, so make them good:

- **General, not clever.** Use neutral domains (a list of users, a file of
  prices, a counter) so the technique is the focus, not the scenario.
- **Small and complete.** Smallest snippet that runs, with imports. Comment the
  line that matters, not every line.
- **Same scenario across options** when comparing, so differences come from the
  approach and the reader can diff them mentally.
- **Show output** when it clarifies behavior.
- Match the user's language. If unstated and the topic is language-agnostic,
  pick one popular language and say so; mention the equivalent in others only
  if it differs meaningfully.

## Honesty about options

- Say when options are equivalent and the choice is style.
- Say when one option is outdated or discouraged, and why.
- Verify version-specific claims (deprecations, new APIs) against the docs or
  the project's dependency versions instead of recalling from memory.
- Do not invent a second option to fill the template. One honest answer with
  its trade-off beats three padded ones.

## Tone

Teach like a colleague at a whiteboard: direct, concrete, no lecture. Match
depth to the question; a narrow question gets a compact answer in the same
shape, not a textbook chapter.
