---
doc_type: guide
purpose: Best practices for maintaining CLAUDE.md - context economy, instruction adherence, line budgets.
audience: [agents, humans]
when_to_use:
  - Before editing CLAUDE.md
  - Deciding whether a new rule belongs in CLAUDE.md or in .claude/rules/
  - Monthly CLAUDE.md line count audit
when_not_to_use:
  - Day-to-day research (not relevant)
last_verified: 2026-11-10
verified_scope: 2026-11-10 covers the Emphasis and path-scoped-rules lines; every line dated 2026-12-28 was read that day (compaction, on-demand loading, hooks and hard rules, skills, output styles, the import cost, examples, gotchas, secrets, review after a model release); the rest is from 2026-06-26
maintenance: living
related_docs:
  - CLAUDE.md - the project's governing instructions (target doc)
freshness_check: Anthropic publishes Claude Code behavior updates - refresh when Claude 5.X ships or new official guidance is released.
---

# CLAUDE.md Best Practices Reference

Guidelines for maintaining this project's CLAUDE.md. All claims tagged with verification level.

**Last verified:** 2026-12-28 for the lines that carry that date; 2026-11-10 for the Emphasis and path-scoped-rules lines; the rest 2026-06-26 (frontmatter `verified_scope`)

---

## Sources

- **Anthropic official docs** [DOCS] - https://code.claude.com/docs/en/memory + https://code.claude.com/docs/en/best-practices
- **Boris Cherny** (Claude Code creator) [DIRECT_FETCH] - https://howborisusesclaudecode.com/
- **Anthropic Engineering** [DIRECT_FETCH] - https://www.anthropic.com/research/effective-context-engineering-for-ai-agents (Sep 2025)
- **HumanLayer** [AGGREGATOR, low rigor] - https://www.humanlayer.dev/blog/writing-a-good-claude-md

---

## How CLAUDE.md Works [DOCS: code.claude.com/docs/en/memory]

- "CLAUDE.md content is delivered as a **user message after the system prompt**, not as part of the system prompt itself"
- "Claude treats them as context, not enforced configuration. The more specific and concise your instructions, the more consistently Claude follows them"
- "Settings rules are enforced by the client regardless of what Claude decides to do. CLAUDE.md instructions **shape behavior but are not a hard enforcement layer**"
- **Only the project-root file survives compaction by itself**: *"Project-root CLAUDE.md survives compaction: after `/compact`, Claude re-reads it from disk and re-injects it into the session."* Rules with `paths:` and a subdirectory's `CLAUDE.md` and `.claude/rules/` files load again on demand, and an instruction given only in the conversation can be lost (memory page, read raw 2026-12-28). A rule that must hold through a long session goes in the root file
- For system-prompt-level priority: use `--append-system-prompt` (scripts/automation only)

## Length & Density

- **"target under 200 lines per CLAUDE.md file. Longer files consume more context and reduce adherence"** [DOCS]
- **"shorter files produce better adherence"** [DOCS]
- "context rot" - "as token count increases, the model's ability to accurately recall information decreases" - performance gradient, not cliff [FETCHED: Anthropic Engineering]
- "For each line, ask: 'Would removing this cause Claude to make mistakes?' If not, cut it" [DOCS]
- `.claude/rules/` files with `paths:` frontmatter: the vendor documents them as loading only when Claude works with matching files (memory page, read 2026-11-10). This guide earlier recorded them as broken (anthropics/claude-code#16299, mid-2026); that issue was not re-checked, so test one rule before you rely on conditional loading for the budget

## Writing Effective Rules [DOCS]

- **Specificity**: "Use 2-space indentation" > "Format code properly". Concrete enough to verify
- **Structure**: "use markdown headers and bullets. Claude scans structure the same way readers do"
- **Emphasis: don't.** The vendor reversed this advice [DOCS, best-practices page, *What you can stop doing*, read 2026-11-10]: *"Older models sometimes needed the emphasis. Current ones follow a plainly worded line, and piling on emphasis mostly makes Claude over-apply the rule. If it's a rule that can't bend, turn it into a hook or a deny rule. If the line is getting lost in a long file, the file needs to be shorter."* (An earlier version of this guide quoted the old recommendation to add "IMPORTANT" or "YOU MUST".)
- **An absolute rule carries its scope, its reason and its exception in the same sentence**, or it becomes a hook. Current frontier models apply "never" and "always" as written, and cautious lines pile up across instruction files, notes and memory until routine work is held back (`system/model-playbook.md` sec 4, the block on the current Fable model). When you add a caution, say when it stops applying; when its reason is gone, delete it. Nobody does this unprompted: in 50,000 sampled Claude Code sessions with subagents, Claude added a rule in more than 1 in 5 and deleted one in about 1 in 100 (*The political economy of multi-agent governance*, anthropic.com, 2026-12-09, read raw 2026-12-28). In the same post's simulation, rules that lapsed unless renewed piled up less, with only mixed evidence that the work went better. So give a rule added for one incident a review date, and let it go if nobody can say what it still prevents.
- **Consistency**: "if two rules contradict each other, Claude may pick one arbitrarily" [DOCS]
- **Examples > rule lists**: "For an LLM, examples are the 'pictures' worth a thousand words" [FETCHED: Anthropic Engineering]. Not for tool use on current models: examples of how to call a tool narrow what they try, so describe the tool instead (*The new rules of context engineering for Claude 5 generation models*, claude.dev, 2026-07-24, read raw 2026-12-28). An example of the output you want still helps
- **Right altitude**: "specific enough to guide behavior effectively, yet flexible enough to provide strong heuristics" [FETCHED: Anthropic Engineering]

## What to Include [DOCS]

- Bash commands Claude cannot guess
- Code style rules that differ from defaults
- Testing instructions and preferred test runners
- Repository etiquette (branch naming, PR conventions)
- Architectural decisions specific to your project
- Developer environment quirks (required env vars)
- Common gotchas or non-obvious behaviors. The vendor now says to spend most of the file's tokens here (same 2026-07-24 post); the template keeps a *Gotchas* section for them

## What NOT to Include [DOCS]

- Anything Claude can figure out by reading code
- Standard language conventions Claude already knows
- Detailed API documentation (link to docs instead)
- Information that changes frequently
- Long explanations or tutorials
- File-by-file descriptions of the codebase
- Self-evident practices like "write clean code"
- Secrets, or details of an unfixed vulnerability: the file is committed and loaded into every session, so write it as if it could be published (*Using CLAUDE.md files*, claude.com, 2025-11-25, read raw 2026-12-28)

## Hooks vs Rules [DOCS]

- Deterministic, in the vendor's words: *"you configure the instruction, and Claude Code (the harness) has to execute this. This can be a hook, a deny rule, or a managed setting."* `CLAUDE.md` is the other kind: *"Claude is allowed to decide a guideline doesn't apply"* (best-practices page, read raw 2026-12-28; it replaces the older line that hooks "guarantee the action happens")
- **A hook that crashes or times out lets the action through** unless it sets `onFailure: "block"` (same page and hooks reference; Claude Code v2.1.295 or later)
- If a behavior must happen every time: hook. If something must never be touched: deny rule. If it is guidance: CLAUDE.md rule
- **The test for a hard rule**: if Claude gets this wrong once, can you take it back? If not, make it a deny rule, a hook or a CI check, and keep one plain sentence in `CLAUDE.md` as well, because auto mode and Project threads read it. A Bash deny rule matches only the text of the command, so other spellings of the same action get past it (*Rethinking Claude Code best practices*, claude.dev, 2026-12-16, read raw 2026-12-28; settings reference, `permissions.deny`, read raw 2026-12-28: `Bash(curl *)` does not stop `/usr/bin/curl` or `sh -c 'curl ...'`)

## Skills vs Rules [DOCS]

- "CLAUDE.md is loaded every session, so only include things that apply broadly"
- "For domain knowledge or workflows that are only relevant sometimes, use **skills** instead"
- Skills load on-demand, rules load always. Budget accordingly
- **After compaction** Claude Code re-attaches each invoked skill, keeping only its first 5,000 tokens, within 25,000 tokens for all of them, newest first: older skills can drop out entirely (skills page, read raw 2026-12-28). Invoke the skill again to restore it
- **An output style is not a place for project rules.** On the full system prompt a custom style leaves out Claude Code's built-in engineering instructions unless it sets `keep-coding-instructions: true` (output styles page, read raw 2026-12-28)

### Writing a skill

[Vendor practice: *Lessons from building Claude Code: how we use skills*, claude.dev, 2026-06-03; *Improving skill-creator*, claude.com, 2026-03-03; read raw 2026-12-28]

- **The description is the trigger condition, not a summary**: it is all Claude sees when it decides whether to load the skill. Say when to use it, in the words a request would use
- **Keep a Gotchas section** and add to it each time the skill fails: the vendor calls it the most useful content in a skill
- **Goal, constraints and the facts Claude lacks, not a script**: a skill is reused in situations its author did not foresee. Fixed steps stay where the order itself matters
- **What matters most goes first, and the whole under 5,000 tokens**: the rest is lost at compaction (above)
- **Test the trigger both ways**: prompts that should load it, and near misses that should not. Rewriting descriptions against such prompts improved triggering on 5 of 6 public vendor skills (method not published)

## Verification > Instructions [DOCS]

- "Claude performs dramatically better when it can verify its own work"
- "This is the **single highest-leverage thing** you can do"
- Tests, screenshots, expected outputs, linters - any way for Claude to self-check

## Maintenance Philosophy [FETCHED: Boris Cherny]

- "Ruthlessly edit over time until Claude's mistake rate measurably drops"
- "Claude is eerily good at writing rules for itself" - after correction, ask Claude to add the rule
- "The whole team contributes multiple times per week"
- Failure-driven: start minimal, add rules only for observed failures [FETCHED: Anthropic Engineering]
- **Re-read every instruction file after a major model release**: a rule that kept an older model on track can hold a newer one back (*How Claude Code works in large codebases*, claude.com, 2026-05-14, read raw 2026-12-28). `/doctor prompt-audit` proposes the edits; a rule a measurement backs stays

## Common Failure Patterns [DOCS]

- **Over-specified CLAUDE.md**: "important rules get lost in the noise. Fix: ruthlessly prune"
- **Contradicting rules across files**: Claude picks arbitrarily. Review periodically
- **Rule not being followed**: "the file is probably too long and the rule is getting lost"
- "Treat CLAUDE.md like code: review it when things go wrong, prune it regularly"

## Memory Hierarchy [DOCS]

| Type | Location | Purpose | Shared |
|---|---|---|---|
| **Managed policy** | System path | Organization-wide | All users |
| **Project** | `./CLAUDE.md` | Team instructions | Team (git) |
| **Project rules** | `./.claude/rules/*.md` | Topic-specific rules | Team (git) |
| **User** | `~/.claude/CLAUDE.md` | Personal preferences | Just you |
| **Local project** | `./CLAUDE.local.md` | Private project prefs | Just you |
| **Auto memory** | `~/.claude/projects/<project>/memory/` | Claude's notes | Just you |

More specific takes precedence. Child CLAUDE.md files load on demand, once Claude reads, writes or edits another file in that directory (memory page, read raw 2026-12-28).

Auto memory is notes, not rules: from Claude Code v2.1.348 `MEMORY.md` is no longer presented to Claude as instructions it must follow exactly. A rule that has to hold goes in `CLAUDE.md` or `.claude/rules/` (changelog 2.1.348, read raw 2026-12-21).

## Document Reference Strategy [FIELD]

How docs reference each other - evaluated for token efficiency, maintenance, and cross-platform compatibility.

| Method | Token Impact | Maintenance | Platform | Verdict |
|--------|-------------|-------------|----------|---------|
| **Symlinks** | Zero (OS-level) | Low | Windows needs admin, OneDrive ignores, git tracks poorly | **Rejected** |
| **Relative markdown links** | Zero (display only) | Low | Universal | **Active** |
| **`@docs/FILE.md` refs** | The whole file, in every session (an import is loaded at launch; memory page, read raw 2026-12-28) | Low | Claude Code only | **Active**, only for a file every session needs |
| **`ref-*.md` delegation** | Deferred (loaded on demand) | Medium | Universal | **Active - primary pattern (skills)** |
| **Doc consolidation** | Higher (full file per read) | Low | Universal | **Rejected** |

Decision: hybrid - `ref-*.md` for skill logic (loaded on-demand), `@docs/` in CLAUDE.md (auto-include, at the file's full context cost), relative markdown links for human cross-refs. Symlinks explicitly rejected: Windows requires admin, OneDrive ignores them, git does not track them reliably.

## Karpathy Principles for AI Coding

1. **Don't assume** - verify before acting; ask when uncertain
2. **Don't hide confusion** - surface inconsistencies rather than guessing
3. **Surface tradeoffs** - present options with pros/cons, don't silently pick one
4. **Goal-driven execution** - stay focused on the actual objective
5. **Don't overcomplicate** - 100 lines when 100 suffice, not 1000
6. **Don't touch what you don't understand** - avoid changing unrelated code as side effects
