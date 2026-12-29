---
doc_type: guide
purpose: Which Claude model, which effort level, and how to prompt it - for the main session and for every agent a project spawns. Model versions as a staffing choice are named here and, as evidence, in system/model-measurements.md (elsewhere: dated vendor citations only).
audience: [agents, humans]
when_to_use:
  - Before spawning any subagent (pick its model + effort, then shape its prompt)
  - When a session is too slow, too expensive, or too shallow - effort is the dial, not the prompt
  - When writing or reviewing a prompt for a review / verification / research agent
  - When a kit doc's model advice looks older than the current lineup
when_not_to_use:
  - Domain questions (-> the project's own domain docs / lessons-learned.md)
  - Deciding HOW MANY agents and at what rigor (-> agent-orchestration.md; that doc designs the fan-out, this one staffs it)
last_verified: 2026-12-22
maintenance: living
related_docs:
  - system/agent-orchestration.md - dispatch 2x2, vehicle menu, role library, verification contract
  - system/verification-contract.md - review-agent output protocol
  - skill agent-dispatch - the 60-second decision procedure (loads on demand)
  - system/templates/research-template.md - the research prefix every web delegation carries
freshness_check: The lineup changed five times in thirteen weeks (Opus 5.5 on 2026-09-22, Sonnet 5.5 on 2026-09-28, Haiku 5.5 on 2026-10-07, Fable 5.2 on 2026-11-09, Opus 5.6 and Sonnet 5.6 on 2026-12-21). Re-verify against platform.claude.com/docs/en/about-claude/models/overview and the per-model prompting page before trusting any number here. Treat anything older than a few weeks as a hypothesis.
---

# Model + Effort Playbook

**Last re-verified 2026-12-22** against the vendor pages listed under [Sources](#sources), each read raw.
What was re-read on each date, and every measurement behind a **measured** row, is in
`system/model-measurements.md`. The kit has measured nothing on Fable 5.2, Opus 5.6 or Sonnet 5.6: every
row for them is vendor guidance or the kit's inference, and the rows measured on Opus 5.5 and Sonnet 5.5
are history since 2026-12-21 (section 2, *When a measured row's model is superseded*).

- **[DOCS]** = from a vendor page, **read raw or quoted verbatim**. WebFetch passes pages through a
  summarizing model: fetch the raw markdown (the `.md` form of a `code.claude.com` page, with `curl` when
  the exact wording matters) or ask for verbatim quotes, and never record that model's paraphrase as the
  source's words. (On 2026-10-01 a WebFetch summary claimed a new `_FORCE` condition on
  `CLAUDE_CODE_EFFORT_LEVEL`; the raw page has no such thing.)
- **[PROJECT]** = the kit's mapping onto project work. Ours, not Anthropic's - argue with it freely.

---

## 1. The lineup [DOCS]

| | Fable 5.2 | Opus 5.6 | Sonnet 5.6 | Haiku 5.5 |
|---|---|---|---|---|
| Built for | demanding reasoning, long-horizon agentic work | long-running agentic coding and knowledge work | best speed / intelligence combination | high-volume, latency-sensitive work: classification, routing, extraction, subagent tasks |
| API id | `claude-fable-5-2` | `claude-opus-5-6` | `claude-sonnet-5-6` | `claude-haiku-5-5` |
| Price in / out per MTok | $8 / $40 (fast mode $16 / $80) | $4 / $20 (fast mode $8 / $40 - at launch on Google Cloud only) | $2 / $10 | $0.10 / $0.50, or $0.50 / $2.50 on a prompt over 100K tokens (see below) |
| Context / max output | 1M / 128K | 1M / 128K | 1M / 128K | 1M / 128K |
| Thinking | adaptive, always on | adaptive, always on | adaptive, always on | adaptive (always on in Claude Code) |
| Default effort - **API** | `high` | **`medium`** | **`medium`** | **`medium`** |
| Default effort - **Claude Code** | **`medium`** | **`medium`** | **`medium`** | **`medium`** |
| Reliable knowledge cutoff | Jun 2026 | Oct 2026 | Oct 2026 | Jun 2026 |
| Latency | moderate | moderate | fast | fastest |
| Retirement, not sooner than | 2027-11-09 | 2027-12-21 | 2027-12-21 | 2027-10-07 |

- **Opus 5.6 and Sonnet 5.6 released 2026-12-21**, at the prices of the models they replace, and are
  what `opus` and `sonnet` resolve to from Claude Code v2.1.354 (below). The vendor's summary of what
  changed: Opus 5.6 reads sources more deeply and does more to check its work, with its clearest gains
  in vision and spatial tasks; Sonnet 5.6 works more thoroughly than Sonnet 5.5 and, at default levels in
  Claude Code, cost around 10 percent more (launch post and Prompting Claude Sonnet 5.6, read raw
  2026-12-22). Section 4 has the behaviour that changes what the kit writes. **The kit has measured
  nothing on either model.**
- **Two things changed under the same alias.** Sonnet's API default effort went from `high` to `medium`
  and its thinking can no longer be turned off (a request that tries returns a 400). And on both models
  a level does not mean the same amount of thinking as on the 5.5 model it replaces (both what's-new
  pages, read raw 2026-12-22): section 3.
- **Opus 5.6 requires 30-day data retention** unless the organization is confirmed for zero data
  retention with it; Opus 5.5 has no such requirement (API release notes of December 21, 2026 and What's
  new in Claude Opus 5.6, read raw 2026-12-22). In Claude Code the default Opus is therefore now a model
  that requires retention: a project under ZDR sets `ANTHROPIC_DEFAULT_OPUS_MODEL` to stay on Opus 5.5
  (changelog 2.1.354). The models overview names only Opus 5.6 and Fable 5.2 in that warning, not
  Sonnet 5.6.
- **Two default-effort rows on purpose.** Claude Code applies its own defaults, and for Fable 5.2 they
  differ from the API's. The Claude Code row is the one that applies to kit projects. A level or an
  auto-compact window saved for Opus 5.5 or Sonnet 5.5 does not carry over: the 5.6 models start at
  `medium` until it is set again with `/effort` or `/autocompact` (changelog 2.1.354, read raw
  2026-12-22).
- **Fable 5.2 released 2026-11-09**, cheaper than Fable 5.1 ($10 / $50) and, per the vendor, up to 30%
  faster (launch post, read 2026-11-10; the one statement in this section not re-read on 2026-12-22). It is what the `fable` alias resolves to from Claude Code v2.1.321. No Fable model is the
  default on any plan: it is always an explicit choice (`/model fable`).
- **Haiku 5.5 released 2026-10-07** and is what the `haiku` alias resolves to on the Anthropic API. It is
  the first Haiku with effort levels (`low` to `max`). Reference the `haiku` alias, never the id, so a
  successor is picked up without an edit.
- **Haiku 5.5 is priced by prompt length - a cost slope, not a cliff.** A request whose prompt (input +
  cache read + cache write) exceeds 100K tokens pays $0.50 / $2.50 instead of $0.10 / $0.50 (cache read
  $0.05 instead of $0.01, 5-minute cache write $0.625 instead of $0.125); each request is priced on its
  own. Even above the line it costs 1/4 of Sonnet 5.6 on input, output and cache writes, and 1/2 on cache
  reads. **Splitting work to stay under 100K is not a rule**: price the whole task, orchestrator turns
  included, and compare models on cost per completed task, not per token (vendor: *Optimizing for cost
  and intelligence*, "Compare models on cost per task").
- **Same text, more tokens.** Haiku 5.5 uses the newer tokenizer: the same text counts as about 30% more
  tokens than on the previous Haiku. Size inputs from byte counts with that factor, not from an old count.
- **Sonnet 4.5 retired 2026-11-30** on the Anthropic-operated platforms (`claude-sonnet-4-5-20250929`
  and `claude-sonnet-4-5`; requests now return an error), replacement now `claude-sonnet-5-6`. It stays
  available as a deprecated model on Amazon Bedrock (`bedrock-runtime`) only (deprecations page and
  models overview, read raw 2026-12-22). It matters through the provider note below: in the Bedrock
  regions that keep an older version, the `sonnet` alias can still resolve to it.
- **A 1M window does not mean a session runs to 1M.** From Claude Code v2.1.334 a session on a current
  native-1M model (the Fable models, Sonnet 5 and later, Haiku 5.5, Opus 4.7 and later) uses `auto`,
  which is 400K: compaction runs at about 367K tokens. Desktop and cloud scheduled tasks, self-hosted
  environments and a resumed conversation already past 400K get 1M; more than about 180K tokens of system
  prompt, tools and instruction files per request raises the window for that conversation. `/autocompact
  1M` opts the current model out; a `modelSettings` entry with `autoCompactWindow` in a repository's
  `.claude/settings.json`, or `CLAUDE_CODE_AUTO_COMPACT_WINDOW=1000000`, does it for later sessions
  (model-config page, read raw 2026-12-07, re-read 2026-12-22). Signed in with a claude.ai subscription, `/autocompact` with a
  size (Claude Code v2.1.340 or later in a terminal or VS Code) also saves it to the account for the
  current model, and most cloud sessions follow it; cloud scheduled tasks, project threads and
  self-hosted sessions do not (model-config page, read raw 2026-12-14, re-read 2026-12-22). Size a single-session task
  against the window it will actually get, not the model's 1M.
- Cache reads cost 10% of base input - 2.5% on Fable 5.2 ($0.20), 5% on Opus 5.6 and Opus 5.5 ($0.20)
  and on Sonnet 5.6 and Sonnet 5.5 ($0.10). Batch API is 50% off (pricing page, read raw 2026-12-22).
- **Previous generation, still served**: Opus 5.5 and Sonnet 5.5, at the same prices as their
  successors, selected by model id only (`claude-opus-5-5`, `claude-sonnet-5-5`); retirement not sooner
  than 2027-09-22 and 2027-09-28. They are what the kit's **measured** Opus and Sonnet rows were measured
  on (section 2), and where some flagged 5.6 requests are re-run (section 4).
- **Legacy, still available**: Fable 5.1 ($10 / $50) and Fable 5, selected by model id only; Opus 5
  ($5 / $25, default `high`) and Sonnet 5 ($2 / $10, default `high`); the 4.x line. The kit does not
  staff any of them. `Mythos 5.2` is the same model as Fable 5.2 with reduced cybersecurity and biology
  safeguards, offered only to verified organizations: ignore it. (Prices and API effort defaults in this
  bullet were re-read on 2026-12-22.)

**How Claude Code resolves the aliases** (Anthropic API provider): `opus` -> Opus 5.6, `sonnet` ->
Sonnet 5.6, `haiku` -> Haiku 5.5, `fable` -> Fable 5.2, `best` -> the same model as `opus` (since
v2.1.321; earlier builds resolved `best` to the Fable model). **This is provider-dependent**
(model-config page, read raw 2026-12-22; the rows below hold from Claude Code v2.1.354):

| Provider | `opus` | `sonnet` | `haiku` |
|---|---|---|---|
| Anthropic API | Opus 5.6 | Sonnet 5.6 | Haiku 5.5 |
| Claude Platform on AWS | Opus 5.6 | Sonnet 5.6 | previous Haiku |
| Claude Models on Google Cloud (Anthropic managed) | Opus 5.6 | Sonnet 5.6 | previous Haiku |
| Amazon Bedrock, including Mantle | Opus 5.6 | Sonnet 5.6 | previous Haiku |
| Google Cloud's Agent Platform, Microsoft Foundry | Opus 5.6 | Sonnet 5.6 | previous Haiku |
| Claude apps gateway | set by the gateway | set by the gateway | previous Haiku if the gateway offers it, otherwise the newest Haiku it offers |

**An alias can still give an earlier version than its row** (same page, and Claude Code changelog
2.1.354, read raw 2026-12-22):

- **Enterprise plans**: Opus 5.6 and Sonnet 5.6 are off until an admin allows them, and the default
  stays on Opus 5.5 for now; `opus`, `sonnet` and saved 5.5 picks use the new models only after that.
- **Amazon Bedrock**: on the Mantle endpoint, where the 5.6 models are not available yet, and in the
  regions that keep an older version (EU and Asia Pacific regions on the Invoke API can keep Opus 5.5 and
  Sonnet 4.5).
- **Claude apps gateway**: it stays on the 5.5 models until an admin lists the 5.6 ones.
- **Fast mode on**: with a saved `opus` alias, new terminal and VS Code sessions stay on Opus 5.5 where
  Opus 5.6 cannot run fast.
- **An account without the new model** on Claude Platform on AWS, Claude Models on Google Cloud
  (Anthropic managed) or Bedrock Mantle is switched to an older Opus or Sonnet.

A pick of Opus 5.5 or Sonnet 5.5 saved to the account moved to 5.6; model ids written in settings files
stayed. To stay on the earlier model, name it (`/model claude-opus-5-5`). On Microsoft Foundry the
`default` is Sonnet 5.6 (deploy `claude-sonnet-5-6` or set `ANTHROPIC_DEFAULT_SONNET_MODEL`). Terminal
and VS Code sessions moved to Sonnet 5.6 on Amazon Bedrock start in auto mode when no mode is set
(`disableAutoMode` set to `"disable"` stops it).

In Claude apps gateway sessions `fable` resolves to Fable 5. **It is also version-dependent**: Opus 5.6
and Sonnet 5.6 require Claude Code v2.1.354 or later, Haiku 5.5 v2.1.293 or later, and Fable 5.2 v2.1.321
or later; an older build resolves to the previous model. Check your version before trusting the table.
Kit agent definitions use aliases, so they follow the current model without an edit. **That is how every
`opus` and `sonnet` role moved to a 5.6 model on 2026-12-21 with no change in the kit** (section 2 says
what that does to the measured rows), and why a role would silently run a generation back wherever one of
the exceptions above applies. **Every Haiku row in this playbook assumes the
Anthropic API**: on the other providers `haiku` is the previous generation, with a 200K window and no
effort parameter, and none of the kit's Haiku measurements apply to it. The kit does not support it:
on another provider, staff the Haiku roles on `sonnet`.

## 2. Which model [DOCS + PROJECT]

Anthropic's rule, verbatim (models overview, re-read raw 2026-12-22): *"If you're unsure which model to
use, start with Claude Opus 5.6 for most workloads. Use Claude Fable 5.2 for demanding reasoning and
long-horizon agentic work, or when your evals on Claude Opus 5.6 at higher effort still fall short."*

The rule has two triggers for Fable, and the kit uses both: the **kind of work** (demanding reasoning,
long-horizon agentic work, ambiguous problems), or **Opus at raised effort has actually failed**. A
hunch that a routine task is hard is neither.

**Where Opus 5.6 sits against Fable 5.2** [DOCS: launch post of 2026-12-21 and *Getting the most out of
Opus 5.6* (claude.dev, 2026-12-21), read 2026-12-22; vendor benchmarks and one team's starting guide,
not kit measurements]. The rule above did not change, but the gap it rests on did: on the launch post's
benchmark table Opus 5.6 scores above Fable 5.2 on each of the eleven rows that carry both (one of them
against Mythos 5.2), agentic coding included (57.6% against 50.2% on FrontierCode 2.0, both at `xhigh`;
read from the post's HTML reduced to text). The vendor's own starting guide gives Opus 5.6 the work with
drawings, screenshots, 3D or a mouse, open problems with a score to beat, and common features and bug
fixes at `medium`; it keeps Fable 5.2 for *"Managing a large team of agents, or days of unattended
work"*; and for a prompt that already works on Opus 5.5 it says to run both and compare time and cost
before switching. The verbatim rule still names Fable for demanding reasoning, so the two sources do
not say the same thing. **Whether part of the open-ended row below moves to Opus is a maintainer
decision that this entry does not take** [PROJECT, unmeasured]: the kit has compared the two on nothing.
The practice guide adds two head-to-head results on open-ended builds with a score, both by the vendor
(re-read raw 2026-12-28): Opus 5.6's work won 93 of 100 chess games and 112 of 144 simulated robot-soccer
games against Fable 5.2's. The post says Opus 5.6 had some practice building chess engines in training,
and argues that this does not explain most of the gain. The results bear on work with a score to beat, not on running agents or on judgment
without a score, and they do not settle the row.

**When a model is not good enough for a task, escalate in this order** [DOCS, *Which Claude model should
you build with?*, claude.dev, 2026-11-09]:

1. **Give it a way to check its own work**: a test, a build, a script that calls the endpoint. This is a
   tool that can fail, not a "verify your work" line (section 5 cuts those). Running the product end to
   end matters more than its unit tests (vendor practice, *How the Claude Code team thinks about
   verification*, claude.dev, 2026-11-16, read raw 2026-12-28).
2. **Raise effort one level.**
3. **Move to the next model up, starting at a lower effort** than the smaller model was on. Past `high`,
   one more effort level can cost as much as the bigger model: compare both on your own task.

Effort does not add knowledge or skill a model lacks; when that is what is missing, step 3 is the only
one that helps.

**How it failed says which step** [DOCS, *Claude Code effort level and model selection*, claude.com,
2026-07-07, and *Using Claude Code: Spending your effort*, claude.dev, 2026-09-25; read raw 2026-12-28].
It skipped a file, did not run the tests or stopped partway: raise effort. It had all the context, clearly
tried and was still wrong: change model. The vendor's failure breakdown on Terminal-Bench 3.0 points the
same way: more effort tended to reduce missed edge cases and did not fix a wrong approach.

**Before any of the three, audit the prompt and the context** [PROJECT: the order is the kit's inference,
and so is the reason, that a model change does not repair a contradictory prompt]. What the vendor
measured is the audit alone [DOCS, *What a task costs on Opus 5.5*, claude.dev, 2026-09-25, read raw
2026-12-28; one benchmark of 44 support tickets, "an example rather than a number to expect"]: removing
ritual steps and instructions that contradicted each other cut cost by a further 9% after the move to a
newer model at low effort.

**What delegation buys, per model pair** [DOCS: *Optimizing for cost and intelligence*, sec *Orchestrator
strategy*, read raw 2026-11-24; Anthropic-internal benchmarks, directional]. Delegation came out ahead
only for routine work with a long cost tail and for work larger than one context window; one dependent
chain, or work that fits in one context, did better on the orchestrator's model alone at a lower effort.
On the work-larger-than-one-context benchmark: Opus 5.5 with Sonnet 5.5 subagents cost about a third
less than one Opus 5.5 session per part at its default effort, at about the same score; Fable 5.2 as the
orchestrator in Opus 5.5's place cost 19% more at about the same score. Haiku 5.5 subagents on a coding
benchmark were an alternative to lowering effort, not better: added to Opus 5.5 at `medium`, they cut cost
per attempt by 32% and the pass rate by about 4 points. So the usual card for bulk work that outgrows one
context is an Opus orchestrator with Sonnet workers; Fable as the orchestrator is for the open-ended
judgment below, not for the fan-out itself. **Every figure in this paragraph is for the 5.5 models**:
on 2026-12-22 the page carried no Opus 5.6 or Sonnet 5.6 measurement, so read the ratios as the previous
generation's until the vendor or the kit re-runs them.

**When a measured row's model is superseded** [PROJECT]. A **measured** row holds for the model id it was
measured on. Once the alias moves to a newer model, the row's figures are history: treat the row as
vendor guidance until it is re-measured, say so where it is used, and keep the alias (the older model
retires on its own date). Pin the measured id instead only while it is still served and the decision
hinges on the measured figure; re-measure before that id's retirement date (section 1).

**After a model change, look past the model rows** [vendor practice on earlier models: *Harness design for long-running apps*, 2026-03-24, and *Scaling Managed Agents with stable interfaces*, 2026-04-08, anthropic.com; *Agent harness design*, claude.com, 2026-04-02; read raw 2026-12-28].
Gates, review rounds and roles also encode what the older model could not do alone. Take out one piece at
a time and compare the result on the same work; the vendor's own attempt to cut everything at once lost
the performance and hid which piece had carried it. A piece backed by a kit measurement stays until a new
measurement says otherwise.

**Applied on 2026-12-21** [PROJECT]. `opus` and `sonnet` now resolve to Opus 5.6 and Sonnet 5.6, so the
rows below that were **measured** or **observed** on Opus 5.5 or Sonnet 5.5 are history: the
`adversarial-reviewer` effort A/B, the vision pass, and the Sonnet arm of the `web-researcher` provenance
test. Each says so in its row. The kit keeps the aliases and pins no 5.5 id, because none of those
decisions hinges on a figure a 5.6 model is likely to reverse (each one chose the default effort or kept
the incumbent), and the vendor tells users to keep their 5.5 prompts and re-test effort. The three Haiku
rows were measured on the model those roles still run on; what aged in them is the comparison arm, not
the result. What is owed: the effort pins on the `opus` and `sonnet` roles re-tested on the 5.6 models
(section 3), before the 5.5 ids retire (2027-09-22 and 2027-09-28).

### The orchestrator is Opus or Fable [DOCS + PROJECT]

The kit does not assume which model runs the main session. The human picks it per project, and it can
change mid-project (`/model`). What the vendor says about the choice [DOCS, launch post and model-config
page, 2026-11-10]:

- **Opus is the daily driver**: most coding and knowledge work with a clear scope.
- **Fable is for work larger than a single sitting**: it sustains long autonomous sessions, investigates
  before acting and verifies its own work more often. The vendor's advice for it: describe the outcome
  and not the steps, hand it ambiguous problems (root-cause investigations, architecture decisions),
  skip verification reminders, and give it tasks you would normally break into pieces.
- Fable can also be the **advisor** to an Opus, Sonnet or Haiku main session (section 8 - deprecated in
  Claude Code, off from 2027-01-05), or the
  **orchestrator** that delegates simpler tasks to smaller models.
- On the vendor's own coding benchmark, Fable 5.2 at `high` scored about level with Opus 5.5 at `max`
  for roughly half the cost per task. One vendor benchmark about the previous Opus, not a kit
  measurement: it said "Opus at `xhigh` or `max`" was not the obviously cheaper step before Fable on
  hard work. With Opus 5.6 ahead of Fable 5.2 on the launch table (above), that comparison is open
  again in both directions. Compare cost per completed task on your own work.

**Switching the main model mid-session has a price** [DOCS, *Preserved thinking*, "Switching models
mid-conversation", read raw 2026-11-11; the cache and `/compact` advice is from the claude.dev post above]:

- **The prompt cache belongs to the model that wrote it.** The first turn on the new model pays the
  cache-write price on the whole conversation. Switch at a natural break: run `/compact` first, or start
  a new session from a short written plan.
- **Reasoning travels in fewer directions than the model ranking suggests.** A model reads its own
  thinking blocks and those of a fixed set of others; blocks it cannot read are dropped without an
  error. From the page's table (re-read raw 2026-12-22): Opus 5.6 reads Fable 5.2's, Sonnet 5.6's, Haiku
  5.5's and the 5.5 models'; Sonnet 5.6 reads Opus 5.5's, Sonnet 5.5's and Haiku 5.5's; Fable 5.2 reads
  the 5.5 models' and Haiku 5.5's. **Besides the model that wrote them, no model reads Opus 5.6's
  blocks, and only Opus 5.6 reads Sonnet 5.6's or Fable 5.2's.** So Fable to Opus (a planning session
  handed down for execution) now keeps the reasoning behind the plan, while Opus to Fable (escalating a
  stuck session) and Opus to Sonnet continue without it, and the model re-creates what it needs at the
  cost of output tokens. Put the decisions in a file before any switch; what is only in the thinking may
  not travel.

**A bounded round handed to a fresh Opus session** [PROJECT, **observed, one run**, 2026-11-14; not
measured]. A Fable main session wrote a brief; a new Opus session ran one research round end to end -
dispatched the researchers, verified the deciding claims on the raw pages (35 checks), wrote an addendum,
had it reviewed by a fresh reviewer and applied the review - and the Fable session came back only to read
the addendum and decide. No Fable turn ran in between.

- **What it saves**: the orchestrator's share of the round (its dispatch, verification and integration
  turns) runs on Opus instead of Fable, and the Fable session's context never holds the fetched pages or
  the subagents' returns. Neither saving was priced: there is no comparison against Fable running the
  same round, and the quality of the two was not compared.
- **What the brief must carry**: the question and the lanes being compared, the sources, the output
  files, what the round must not decide, and the **per-lane minimum of verified claims** with the
  disclosure of the orchestrator's vendor (`system/agent-orchestration.md` sec 5, Step 2b). The round's
  orchestrator is the one exposed to verification asymmetry, and it sees only the brief.
- **Why a session, not a subagent**: the round needs its own subagents and its own review, and a fresh
  context. The decision comes back through a file, which also suits the switching note above: nothing
  the Fable session reasoned has to travel through another model's context.

What changes for the kit when the main session is Fable [PROJECT]:

- **The judgment roles sit below the orchestrator.** `adversarial-reviewer` and `domain-analyst` pin
  `opus`. They still do their job - a fresh context and a different model are both sources of
  independence (section 5) - but the orchestrator should weigh a finding it can refute with evidence,
  not defer to it. For a gate where the reviewer's reasoning depth is the point, pass `model: fable` on
  that call.
- **Unpinned subagents inherit Fable.** A general-purpose agent or a workflow agent with no model runs
  on the session's model and draws on the same Fable allowance. Name a smaller model for stages that do
  not need it. The built-in Explore agent is the exception: with a Fable main session it runs on Opus
  (subscription plans, Console accounts and LLM gateways; on other providers it runs on Fable;
  feature-availability page, 2026-11-10).
- **Fable has its own allowance on some subscription plans** (a separate weekly limit), and on others it
  bills to usage credits. The project's `CLAUDE.md` *Environment* block says what the project may spend.
  **In `-p` runs and Agent SDK apps there is no consent prompt**: a Fable request that would bill to
  usage credits is billed without asking (model-config page, read raw 2026-11-24), so the guard is what
  the project dispatches, not the prompt.
- **Fable needs 30-day data retention**: it is not available under zero data retention unless Anthropic
  authorizes it (API release notes, 2026-11-09). A project under ZDR cannot staff `fable`, and since
  2026-12-21 it cannot take the default `opus` either without the same confirmation (section 1).

What changes when the main session is Opus: nothing in the roles. Section 8 described a Fable advisor at
decision points; Claude Code deprecated the advisor (off from 2027-01-05), so where Opus is not enough
for a decision, move that work to a Fable session instead.

How the kit staffs it [PROJECT] - rewrite the "Job" column for your project's jobs, keep the logic:

| Job | Model | Effort | Why |
|---|---|---|---|
| Main session / orchestrator, routine scope (a ticket, a defined change, day-to-day analysis) | Opus 5.6 | `medium` (its default) | vendor: *"Start with `medium`, the default"*, then test other levels on your own tasks, `low` included (effort page, read raw 2026-12-22). **Not measured by the kit** |
| Main session / orchestrator, open-ended scope (project kickoff, architecture or method decisions, ambiguous root cause, multi-agent orchestration, long unattended work) | Fable 5.2 | `medium` (its Claude Code default) for interactive work; `high` for the long unattended part | vendor: most of the capability gain is already present at `high`; above it gains are uneven. At `low` and `medium` it stops early more often (section 4). **Not measured by the kit.** Since 2026-12-21 the vendor's benchmarks put Opus 5.6 above Fable 5.2 while its rule still names Fable for demanding reasoning (above): whether part of this row moves to Opus is an open maintainer decision, and the kit has not compared the two |
| A structural change with high error cost, or a full validation gate | Opus 5.6 | `high` | one level above default for the error cost. Chosen on Opus 5.5 and not re-tested: Opus 5.6 checks more at every level (section 4), so `xhigh` only where a measured gain exists |
| Fidelity verifier - `.claude/agents/fidelity-verifier.md` | Haiku 5.5 | `high`, pinned | **measured** (2026-10-09, `system/model-measurements.md`): 20/20 claims in all 3 runs of the A/B, about 23x cheaper than the Sonnet 5.5 `medium` incumbent and about 1.9x slower; then the pre-registered provenance test, 12/12 in all 3 runs with 0 fabrications, the same as the incumbent. `high`, not lower: the lower the effort, the more Haiku 5.5 stops early on long tasks (section 4). Both tests were at the ceiling for both arms: a tie on that material, not evidence that Haiku matches Sonnet on harder checks (`system/model-measurements.md`, *Measuring a staffing change*) - add cases below the ceiling before relying on it there. The role forbids secondary facts it did not read in the artifact or a command output, and evidence taken from its own context |
| Adversarial reviewer - `.claude/agents/adversarial-reviewer.md` | Opus 5.6 | `medium`, pinned | **observed on Opus 5.5, one run per cell; history since 2026-12-21** (A/B on a real plan, `system/model-measurements.md`): the same criticals and HIGHs as `high`, in less time. On Opus 5.6 the pin is the vendor's default, not a measurement. For more coverage, add a second reviewer with a different angle, not more effort |
| Domain analyst - `.claude/agents/domain-analyst.md` | Opus 5.6 | `medium`, pinned | **not measured**: the default, by the rule in section 3. Same model as the adversarial reviewer, but a different angle and prompt - the pair is not two copies of one agent (`agent-orchestration.md` sec 1) |
| Vision pass on a rendered output (screenshot, chart, page capture) | Opus 5.6 | `medium` | **observed on Opus 5.5, one run per cell; history since 2026-12-21**: 11/11 at `low`, `medium` and `high` (`system/model-measurements.md`). The vendor presents vision as Opus 5.6's clearest gain over 5.5, so the ceiling result is unlikely to have got worse; not re-run. Past 2000 px wide the Read tool downscales the capture, so resolution - not effort - is the limit |
| Executor (owns the substrate) | Opus 5.6 | `medium`, pinned | the default; raise it per task when the work is long-horizon |
| Operator (pre/post-flight) - `.claude/agents/operator.md` | Haiku 5.5 | `high`, pinned | **measured** (k = 3, 2026-10-09, `system/model-measurements.md`): 4/4 planted faults in all 3 runs, 0 false faults, about 8x cheaper than the Sonnet 5.5 `medium` incumbent and about 2.3x slower. It invented a secondary fact in 2 of 3 runs, so the role now requires every secondary fact to come from a command it ran |
| Extractor - `.claude/agents/extractor.md`: transcribe / list / extract fields from named files; classify only by lookup against a key given in the prompt | Haiku 5.5 | `high`, pinned | **measured** (k = 3, 2026-10-09, 60-file corpus with 13 hard cases, `system/model-measurements.md`): within 1 error of the Sonnet 5.5 and Opus 5.5 arms on every run, at about 1/8 of Sonnet's cost and 1/24 of Opus's. `high` over `low` / `medium`: the narrowest cost spread and no coverage-line failure; `medium` once read every file whole and crossed the 100K tier. Subagent cost only - the orchestrator's integration turns were not priced. Never `xhigh` / `max` (section 4) |
| Web researcher - `.claude/agents/web-researcher.md` | Sonnet 5.6 | `high`, pinned | **measured on Sonnet 5.5; history since 2026-12-21** (2026-10-09, `system/model-measurements.md`): Haiku 5.5 at `high` with the date + nudge tied on accuracy and was about 6x cheaper, but failed the pre-registered provenance test - 3 fabricated events against 0 - so the role stayed on Sonnet. That result is about Haiku 5.5 and still keeps the role off it. What is unmeasured is Sonnet 5.6 at `high`, now one level above its default: the vendor says lower levels check less, that it *"sometimes makes many search and fetch calls to answer one question"*, and that on a hard question it can stop searching too early (section 4). The role's turn cap and fetch budget bound the first; watch for the second before lowering the pin. Never `low` |
| Multi-hour unattended run | Fable 5.2 | `high` | the vendor's stated fit for `high`: "hard coding, research, agentic work, and long unattended runs" |

**What the measurements decided** [PROJECT] - the tables, run counts, the provenance test and the
eval-design checklist are in `system/model-measurements.md`. Each cost ratio is against that role's
incumbent at the time, named in its row, and counts subagent tokens only: ratios are not comparable
across rows. **All of it predates 2026-12-21**: the Haiku results are on the model those roles still
run on; wherever a bullet compares against Sonnet or Opus, that arm was a 5.5 model.

- `extractor`, `operator` and `fidelity-verifier` run on Haiku at `high`. `web-researcher` stays on
  Sonnet at `high`: Haiku tied on accuracy and failed the pre-registered provenance test (3 fabricated
  events against 0).
- The fidelity and vision results were ceilings for every arm: sufficient on that material, not evidence
  that the cheaper arm matches on harder material.
- `adversarial-reviewer`: `medium` tied `high` on one frozen plan, and `high` took 39% longer.
- Outside extraction Haiku was 1.9x - 2.3x slower than the incumbent (more, smaller turns): price that
  into a latency-bound dispatch.
- **Firmly not on Haiku**: `adversarial-reviewer` and `domain-analyst` (judgment is the job); `executor`
  (long-horizon, owns the substrate); any security or `cerbero` analysis (stricter cyber safeguards, and a
  refusal has no server-side fallback - section 4).
- A full gate's three roles run on Opus, Opus and Haiku: the fidelity leg is a different model family
  from the two judgment legs, not only a fresh context.
- Before the next staffing A/B, read the checklist in `system/model-measurements.md`: headroom below the
  ceiling, cases a person can say are hard, a validated grader that is not the model under test, noise
  smaller than the decision, model and effort confirmed per run, a pre-registered rule, and cost per
  completed task with input, output and cache-read tokens recorded separately.

## 3. Effort - the primary dial [DOCS]

| Level | What it buys | Use for |
|---|---|---|
| `max` | unconstrained token spend | deepest reasoning; frontier problems |
| `xhigh` | extended, long-horizon | agentic / coding runs over 30 min, token budgets in the millions |
| `high` | as many tokens as the task needs | complex reasoning, difficult coding, agentic tasks |
| `medium` | balanced, moderate savings. **Default on Opus 5.6, Sonnet 5.6 and Haiku 5.5** (and on Fable 5.2 in Claude Code) | agentic work balancing speed / cost / quality |
| `low` | most efficient, some capability loss | simple tasks, latency-sensitive work, subagents |

Effort applies to *every* output token - thinking, prose, and tool calls. Lower effort means fewer and
terser tool calls; higher effort means more of them, plus plan-before-acting narration.

**What a level bought on Opus 5.5** [DOCS, *Optimizing for cost and intelligence*, SWE-bench Pro
reference, re-read raw 2026-12-22; one vendor benchmark on the previous Opus, not a kit measurement]:
measured against `high`, `medium` scored about 2.5 points lower for about 70% of the cost per task;
`low` about 8 points lower for about a third; `xhigh` about 1.4 points higher for 2.5 times the cost.
The steep part of that curve is below `high`, which is why the kit raises to `xhigh` only on a measured
gain. **The page carries no such curve for Opus 5.6 or Sonnet 5.6 yet.** What the vendor has published
for them is one benchmark in the launch post (FrontierCode 2.0, read 2026-12-22): at `medium` Opus 5.6
scored 56% against Opus 5.5's 31% at a lower cost per run; Sonnet 5.6 scored 47% against Sonnet 5.5's
15% at a higher cost ($0.59 against $0.37), and 42% at `low` for $0.48. One benchmark, chosen by the
vendor: it says the 5.6 defaults are not a step down, not what a level buys on your work.

**Gotchas that have teeth:**

- **Level names do not transfer between models, and every release so far has moved them.** For both
  5.6 models the vendor's instruction is to start at `medium`, set it explicitly, and test other levels
  on your own tasks. Opus 5.6: *"A level doesn't produce the same amount of thinking as on Claude Opus
  5.5"*, and *"Use `low` where quality holds."* Sonnet 5.6: *"The levels' calibration is different from
  Claude Sonnet 5.5's"*, its default is one level lower than Sonnet 5.5's, and `max` comes last because
  it *"can use many more tokens without improving the result"* (effort page and both prompting pages,
  read raw 2026-12-22). **So every `effort:` the kit pinned on an `opus` or `sonnet` role was chosen on
  a 5.5 model and is a starting point on 5.6, not a result** (section 2). The same happened one
  generation back: Opus 5.5 defaulted one level lower than Opus 5 and at `medium` matched or beat Opus 5
  at `high`. Whether a higher level buys quality on your work is a measurement, not an assumption.
- **`/effort` saves.** In Claude Code, `/effort` then Enter (or `/effort <level>`) stores the level as the
  default *for that model*, so it follows you into every later session on it; `s` applies it to this
  session only; `/effort auto` clears a saved level. A level set once in a hurry can quietly become
  policy. Two exceptions: **`max` applies to the current session only** unless set through
  `CLAUDE_CODE_EFFORT_LEVEL`, and a top-level `effortLevel` in *user* settings is ignored by Opus 5.5 and
  later models - they read only their own `modelSettings` entry. A level saved for Opus 5.5 or Sonnet 5.5
  does not follow the alias to 5.6 (section 1): the saved default is gone until it is set again. (A level saved before `/effort` became
per-model does not carry to newly released models - Claude Code 2.1.280.)
- **A subagent without an `effort` field inherits the session's level.** Spawn a general-purpose
  subagent from a `max` session and it runs at `max`. Checked-in agents that pin `effort:` are insulated
  from the session's level - but not from `CLAUDE_CODE_EFFORT_LEVEL`, which overrides frontmatter, nor
  from a `maxEffortLevel` cap. One more reason to prefer checked-in definitions for routine roles. Since
  Claude Code v2.1.292 an Agent call can also pass its own `effort`, which beats the pin for that
  invocation (section 7).
- **Low effort quietly disables the "source-first" rule.** Fable 5.1 at `low` calls search tools less
  and answers from memory more; Sonnet 5.6 at lower levels *"checks its work less"* (effort page), and on
  a hard question it can stop searching too early, which the vendor fixes by raising effort (section 4).
  Raise effort for the turns that must search or check.
- **Sonnet 5.6 at `max` can cost more for nothing, or return nothing.** Thinking counts toward the
  output limit, so at `max` it can use the limit up and leave an empty answer, and on long research it
  can keep searching until the context overflows (Prompting Claude Sonnet 5.6). Try `high` and `xhigh`
  first. (Sonnet 5.5 at `xhigh` / `max` started its own review rounds and reviewer subagents; the 5.6 page
  does not list that behaviour. Damper prompt kept in section 4.)
- **Effort is not a length dial.** It controls thinking, not visible response length. Prompt for
  length explicitly.
- **Hold top-level effort constant inside a cached conversation** - changing it restarts the prompt
  cache. Fable 5.2, Fable 5.1, Opus 5.6, Opus 5.5, Opus 5, Sonnet 5.6, Sonnet 5.5 and Haiku 5.5 support a
  per-message change that keeps the cache, on the platforms that offer it (effort page, read raw
  2026-12-22). In Claude Code, on those models from Fable 5.1, Opus 5.5, Sonnet 5.5 and Haiku 5.5 on,
  `/effort` keeps the cache by default with a subscription or an API key; on Amazon Bedrock, Google
  Cloud's Agent Platform or a Claude apps gateway it needs v2.1.347 or later; with a HIPAA configuration
  or `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS` set it does not (prompt-caching page, read raw 2026-12-28).
- **Haiku 5.5 is the first Haiku with effort**, and the vendor gives a level-by-level guide (Prompting
  Claude Haiku 5.5, "Use effort to control thinking", verbatim, re-read raw 2026-12-22):
  - *"`low` is the cheapest and fastest level. Use it for chat, short tool tasks, and simple,
    high-volume requests. In long agent prompts, the model is more likely to skip a search, stop early,
    or skip a check at this level."*
  - *"`medium` is the default. Start here for most work, including agentic coding."*
  - *"`high` suits knowledge work, longer agent tasks, and strict instruction following."*
  - *"`xhigh` and `max` are for work where a quality gain on your evals justifies the cost. Thinking and
    replies get much longer at these levels, so also run your evals on Claude Sonnet 5.6 and compare
    performance, cost, and speed."*

  Read the last line as a staffing rule: a Haiku job that needs `xhigh` is a Sonnet job until measured
  otherwise.

## 4. Prompting deltas that change what we write [DOCS]

Only the deltas that bite on kit work. API-only changes are listed at the end so nobody hunts for them.

**Opus 5.6** (what `opus` resolves to, and the default model, since 2026-12-21). Prompting Claude Opus
5.6 and What's new in Claude Opus 5.6, read raw 2026-12-22; *Getting the most out of Opus 5.6*
(claude.dev, 2026-12-21) where named. Vendor testing, none of it re-measured by the kit:

- Anthropic, verbatim: *"Keep the prompts you run on Claude Opus 5.5, and change them only where you see
  a behavior that this guide describes."* And: *"Claude Code builds its own requests and prompts, so you
  don't need to add this page's prompts to Claude Code itself."* The kit therefore adds none of the
  page's texts to its roles or templates. Each one below is a lever for a project that sees the
  behaviour, and each has a side effect the vendor measured. **Sections 5 and 6 stand through a chain of
  two pages** (keep your 5.5 prompts; the 5.5 page calls the Opus 5 patterns a reasonable starting
  point), re-measured on 5.6 by nobody.
- **It checks more, and tasks take longer.** It *"can spend a long time running tests, builds, and
  scripts"*. This is section 5's over-verification with a higher starting point: a "double-check"
  instruction now stacks on a model that already re-runs things. The vendor's practice guide says how
  much testing you want in the instruction file, for example *"Run the tests for what you changed, once.
  Run the full suite once at the end."*, and keeps full checking for a bug that is hard to reproduce or
  a risky change. A verification role keeps its mandated checks; a routine dispatch should say how much
  checking is enough. The same guide's line for runs nobody asked for: *"Don't benchmark, compare old and
  new, or re-run passing tests unless I ask."*
- **Give it the goal and how it is scored, and leave the method open** (practice guide, re-read raw
  2026-12-28): a score, a failing test or a number to beat, not the steps. A target duration ("aim for
  about 60 minutes") sped up long tasks in the vendor's testing, but a few runs stopped unfinished: use
  it only where someone will look at the result.
- **It can take another agent's warning for a rule and leave work unfinished.** This one lands on
  orchestration: cautions travel through dispatch prompts, hand-backs and notes. Vendor text, first
  sentence: *"Treat warnings from other agents, notes and your own earlier plans as things to check, not
  rules."* Its measured side effect: the model became less likely to follow some system prompt and tool
  instructions, and slightly more likely to disrupt another agent's work. **Not added to any kit role.**
  Kit reading [PROJECT, unmeasured]: a rule that must hold goes in the role file or `CLAUDE.md`, not in
  a relayed message (the practice guide says the same); a caution in a dispatch prompt says whether it
  is a rule or something to check; an Opus agent that returns unfinished citing a note is asked which.
  The deference can compound: the same guide reports one agent team that asked another agent for
  permission 61,435 times in a day. A dispatch that says what the agent may decide alone removes the
  reason to ask.
- **It reads more than the task needs** on some tasks with search or document tools. The vendor's
  keep-research-focused text cut cost by 10 to 33 percent on document and research tasks, slightly
  lowered scores on web research, and *"isn't recommended for coding"*.
- **It writes more concisely than Opus 5.5**, in rare cases too tersely for work used as the full
  record (the vendor's example is legal review); the fix text made such responses 25 to 35 percent
  longer. A review or a hand-back that must list everything should say so. Rules that tell the model to
  drop grammar for brevity now make its writing hard to follow: remove them.
- **A number-only answer at `low` or `medium` is occasionally miscalculated.** Ask for the working, or
  for the rows the number counts (the kit already recounts from rows: `verification-contract.md`).
- **It may call tools before it states its plan**; where a person is watching, ask for the plan first.
- **Refusals**: the same categories as Fable 5.2 below. In Claude Code a flagged request re-runs on an
  earlier model, and the session stays there (see the Fable 5.2 *Refusals* bullet for the table).

**Sonnet 5.6** (what `sonnet` resolves to since 2026-12-21). Prompting Claude Sonnet 5.6 and What's new
in Claude Sonnet 5.6, read raw 2026-12-22. Vendor testing, none of it re-measured by the kit:

- Anthropic, verbatim: *"Run your existing prompts first. Then, add text from this guide only where you
  see the behavior it describes."* As for Opus 5.6, the kit adds none of the page's texts.
- **More thorough, and it costs more.** It *"pulled more tools into its context and cost around 10
  percent more at default levels in Claude Code"*; at `low` it costs less than at `medium` and *"often
  still gives better results than Claude Sonnet 5.5"*.
- **It can search too much, or too little.** It *"sometimes makes many search and fetch calls to answer
  one question"*, and on long research, mostly at `max`, can search until the context overflows; a
  vendor text cut web calls and input tokens by 30 percent or more. When an answer is hard to find it
  can instead stop early: raise effort, and note *"A time limit in your system prompt can also make it
  stop early."* For `web-researcher` this cuts both ways: the turn cap and fetch budget bound the first,
  `high` guards the second, and a track prompt never carries a time limit. **The role still carries a
  search nudge adapted from the Sonnet 5.5 page** (below; in the body of `agents/web-researcher.md`,
  outside the verbatim research prefix), which pushes toward more searching; the 5.6 page no longer
  lists the answers-from-training behaviour it was written against. The nudge stays for now: no kit
  test isolated its effect in either direction, and the kit does not edit a role prompt on a vendor
  page alone. It is the first thing to test when the role is re-measured (with it, without it, and with
  the vendor's Sonnet 5.6 text).
- **It can stop to ask more than you want, and sometimes makes changes or sends messages nobody asked
  for.** In a
  subagent a question comes back as the final answer (as on Sonnet 5.5, below). The vendor's
  finish-the-task text made it stop much less, guess more, and edit beyond the request; a second
  paragraph (*"Make the smallest change that fully does what the user asked..."*) helped on office
  tasks, less on coding.
- **Its reports sometimes leave out important details.** The vendor's text asks for every change made
  and anything that failed, was assumed, or was not read or tested, stated only from tool results;
  reports got 20 to 25 percent longer. The kit's closing lines and provenance tags already ask for this
  shape; the rule that follows is the old one: review the output, not the summary.
- **It follows formatting instructions very closely**, so a format rule written for an earlier model
  can do more than intended. A role's output format is applied literally: say what is optional.
- **More requests can be refused.** It runs some safety classifiers that Sonnet 5.5 does not, so a dispatch
  that worked can be declined. Remove any instruction that asks the model to write its reasoning in the
  response (`reasoning_extraction`); the kit's roles ask for evidence, locators and conclusions.

**Opus 5.5** (previous Opus; the default model from 2026-09-22 to 2026-12-21, still served by id). Kept
because the Opus 5.6 page builds on it:

- Anthropic, verbatim: *"Existing Claude Opus 5 prompts should perform well without changes, and the
  patterns in Prompting Claude Opus 5 remain a reasonable starting point."* The 5.5 page does not revisit
  over-verification, over-delegation or severity-capped reviews. **Sections 5 and 6 therefore stand as
  the vendor's stated baseline for 5.5.** Since 2026-12-08 over-verification and mandated delegation
  have a vendor figure on Opus 5.5, from one small benchmark (section 5, *What the boilerplate costs*;
  `agent-orchestration.md` sec 2); severity-capped reviews still have none.
- Stronger code review: more bugs caught than Opus 5, fewer false alarms. Much more accurate on charts,
  diagrams and screenshots, even at its lowest effort.
- **It ends turns with a text report on long multipart tasks.** Anthropic warns that an unattended loop
  treating a text-only end of turn as "done" stops early. The equivalent for us: **a subagent's return is
  a report, not proof of completion.** Every checked-in role ends with mandated closing lines; if they
  are missing, the run is incomplete - resume the agent (`SendMessage`), do not accept it. A role on
  `haiku` is the exception: the hook sends it back at most twice, and if it is refused, or still partial
  or unclosed after that, it is re-dispatched fresh on a stronger model, not resumed (section 4).
- **Time pressure trades verification for speed.** Time budgets make agent teams finish sooner, but the
  vendor notes that under time pressure the model "might search and verify a little less". Never hand a
  verification agent a time budget or a "time matters" instruction.

**Sonnet 5.5** (previous Sonnet; the `sonnet` alias from 2026-09-28 to 2026-12-21, still served by id).
The search nudge in `agents/web-researcher.md` (adapted) and the damper below come from this page:

- Anthropic, verbatim: *"Existing Claude Sonnet 5 prompts should perform well without changes... For the
  hardest long-horizon work, an Opus model is the better choice."*
- **At `low` and `medium`, on long agentic tasks, it is more likely to stop and check in before it is
  done.** A subagent cannot ask anyone anything, so the check-in comes back *as its final answer* - a
  partial result shaped like a finished one. The vendor's fix is a higher effort, or this line:
  *"Keep working until everything the user asked for is done, and only stop to ask when you can't go on
  without the user or before a risky step."* `fidelity-verifier.md` carries an adapted version.
- **`max` can score lower, not just cost more.** From the Sonnet 5.5 launch post, verbatim: *"At Max
  effort, Sonnet 5.5 more often ran Claude Code's code-review skill, which splits the review across many
  subagents, and in two cases Cognition examined, this led to a timeout or to extra edits beyond the
  task's scope, and therefore to a lower score."* Two cases - thin evidence, but it points one way.
- At `xhigh` / `max`, damper (vendor: cut session cost by about a third at `max`, no quality change):
  *"When the work the user asked for is done and its checks pass, stop and report. Don't start extra
  rounds of review or hardening on your own, and don't launch reviewer sub-agents unless the user asked
  for a review."*
- **It answers from training knowledge when a search would catch a change.** Remove any "only use tools
  when strictly necessary" wording, and give research subagents the vendor's nudge verbatim: *"Use the
  search tool to check specifics that may have changed since your training, such as what is allowed,
  required or charged, even when you feel confident. For researched work such as a report or a
  comparison, gather current sources rather than writing from your training knowledge."*
- For dense charts, crop / zoom tools help more than raising effort.

**Opus 5** (legacy; kept because sections 5-6 were derived from it):

- Verifies its own work unprompted; explicit "double-check" / "re-verify" / "add a final verification
  step" instructions cause **over-verification**. Read section 5 before deleting anything.
- **Delegates to subagents more readily than earlier models.** Damper, verbatim: *"Delegate to a
  subagent only for large tasks that are genuinely independent and parallelizable... Do not delegate
  work you can finish yourself in a handful of tool calls, and do not use subagents to verify or
  double-check your own work. If one subagent can complete the task, use one rather than several, and
  keep spawn counts low."*
- Expands scope and narrates more than earlier models. Constrain narrow tasks explicitly.

**Fable 5.2** (released 2026-11-09; the `fable` alias from Claude Code v2.1.321) [DOCS: Prompting Claude Fable 5.2 and What's new in
Claude Fable 5.2, read raw 2026-11-10. None of this is measured by the kit]:

- **Effort**: `low` suits well-specified tasks and fast subagents; `medium` interactive coding and
  everyday knowledge work; `high` hard coding, research, agentic work and long unattended runs; `xhigh`
  only where you measured a gain; `max` for open-ended problems where time and tokens do not matter.
  Verbatim: *"Most of the gain in capability is already present at `high`."* Rerun any effort choice
  carried over from another model. A line asking it to think less ("answer directly") does not work at
  `medium` and above: lower the effort instead.
- **A turn can end before the work is done**, more often at `low` and `medium`: it closes with a list of
  what remains, an offer to continue, or a stop at an ordinary obstacle such as a timeout. The vendor's
  fix is a "Finishing work" block in the system prompt (on the prompting page; about half as many
  sessions ended with doable work left, for about 30% more output tokens). It removed most endings that ask
  permission, **not** endings that list what remains and then stop - so the kit's closing lines and
  "a return is a report, not proof of completion" still apply to a Fable agent.
- **It delegates as much as the harness invites.** On short tasks with a plain tool it rarely starts a subagent; where
  prompts, skills or agent files push delegation, it delegates readily. So standing "delegate" lines in
  a project's instructions now have a direct cost: read them before adding more. At `xhigh` and `max`
  it also starts subagents to review its own work, which Fable 5.1 did not.
- **Caution piles up, and it follows it literally.** Cautious lines accumulate in memory, notes,
  instruction files and messages between agents; a few early testers saw it ask for approvals it did
  not need or hold back routine work, mostly where several agents work together. The vendor's four
  remedies, each from a test: remove notes whose reason no longer holds; name the steps that need no
  approval (a general "act more freely" changed nothing); check what reviewer agents attach (a
  reviewer's "stop at the first error" suppressed retries); and **write the exception into the rule** -
  under a bare "never" rule it took an approved step in about one try in ten, and in about nine in ten
  when the rule itself said to get a go-ahead first. For this kit: an absolute rule states its scope,
  its reason and its exception in the same sentence, or it becomes a hook.
- **Approval rules are applied as written.** Name the exact actions they cover; a broad rule ("sending
  messages to people outside this conversation") held back about half of routine requests in the
  vendor's test. Answer a pause with the action you approve, not a bare "continue".
- **Style rules are followed closely**: a hard limit on sentence length makes its prose choppy. For
  final reports the vendor offers a "Communicating clearly" block (write for an intelligent reader who
  has not seen the tool calls; key points first; no terms coined during the work).
- **Code ownership changes what it does.** Told nothing, it adds to the existing structure and reports
  nearby problems instead of fixing them. Told the codebase is its own, it merges repeated code and
  makes related fixes unasked - with about 1.5x the output tokens and changes nobody requested, some
  left out of its summary. Say which you want, and review the diff, not the summary.
- **Refusals**: safety classifiers can return `stop_reason: "refusal"` with a category (`cyber`,
  `cryptanalysis`, `bio`, `frontier_llm`, `reasoning_extraction`, `general_harms`). `cryptanalysis` is a
  narrow safeguard for research aimed at breaking widely used cryptography (some benign math research
  trips it too; the Cyber Verification Program does not lift it); `frontier_llm` covers specific aspects
  of LLM development such as pretraining research, and per the vendor should not affect agentic coding
  or ordinary machine learning work. **In Claude Code a flagged request re-runs on an earlier model, and
  the session then continues on that model** until `/model` puts it back (model-config page, read raw
  2026-12-22; on the Anthropic API):

  | Your model | `cyber` | `bio` | `cryptanalysis` | `frontier_llm` |
  |---|---|---|---|---|
  | Fable 5.2 | Opus 4.8 | Opus 5 | Fable 5.1 | Opus 5 |
  | Opus 5.6 | Opus 4.8 | Opus 5 | Opus 5.5 | Opus 5.5 |
  | Sonnet 5.6 | Sonnet 5 | Sonnet 5.5 | Sonnet 5.5 | Sonnet 5 |

  So a flagged turn, and in the main conversation everything after it, does not run on the staffed
  model. **A subagent never pauses to ask**: with *Switch models when a message is flagged* on *Switch
  automatically* (or not yet chosen) its request re-runs on the fallback model and the session's model
  is unchanged; on *Ask each time* the subagent fails with an API error and the orchestrator decides
  what to do with the unfinished task. `reasoning_extraction` matters for prompts: do not ask an agent to
  reproduce its internal reasoning in its answer - ask for evidence, locators and conclusions.
- **Long tool chains can pass with little user-facing text.** Where a person is watching, ask for a
  one-line update every few tool calls.

**Fable 5.1** (legacy): goes quiet during long tool chains; in coding loops it may issue one tool call
per turn. Kept only because sections 2, 3 and 4 cite its documented behaviour.

**Haiku 5.5** (the `haiku` alias on the Anthropic API since 2026-10-07):

- **At `low`, in long agent prompts, it skips searches, stops early and skips checks** - mostly with a
  long system prompt; the vendor: *"With a short system prompt, Claude Haiku 5.5 rarely stops before the
  work is done."* The fix is a higher effort, or this text, verbatim (it is the guard `extractor.md`
  embeds - keep the two identical; `CLAUDE.md` has the `diff`):

<!-- BEGIN haiku-5-5-guard (verbatim, Prompting Claude Haiku 5.5) -->
```text
Keep working until everything the user asked for is done, and only stop to ask when you can't go on without the user or before a risky step.
When the work the user asked for is done and checked, stop and report. Don't add new features, docs, or refactors that weren't asked for. If you think one would help, mention it at the end instead of doing it.
```
<!-- END haiku-5-5-guard -->

  Raising effort costs more: *"In Anthropic's testing without the text, moving from `low` to `medium`
  effort roughly halved early stopping. It also more than doubled the output tokens for each attempt."*
- **At `low` and `medium` it can report a code change done without running a check** - the same failure
  documented for Sonnet 5.5 (section 3). Any Haiku agent that edits runnable code needs the vendor's
  verify paragraph (Prompting Claude Haiku 5.5, "Tell coding agents to verify their changes") or a
  higher effort. The kit's Haiku roles run at `high` and none edits code, so this bites only on ad-hoc
  dispatches.
- **Search needs today's date plus a nudge.** Give the date (*"The current date is {{current_date}}."*)
  and, at `low` effort or with a long system prompt, this text directly after it, verbatim: *"Your
  training data ends well before today's date. Records, office holders, prices, versions, rules and
  anything "latest" may have changed since then, so search for those before you answer, even when you
  feel sure. Facts that can't change need no search. When the answer depends on where the user is, put
  the user's country or region in the search query."* **Avoid blanket "always search" wording**: the
  vendor measured it making the model search on half the prompts that needed no search, with no gain in
  correct answers.
- **`xhigh` can end a turn with no visible text**: *"At `xhigh` effort in multi-turn chats, the model
  sometimes writes its whole answer in its thinking and ends the turn with no visible text."* A subagent
  whose report is empty has delivered nothing - one more reason never to run a Haiku role above `high`.
- **User text arriving inside a tool result may be ignored**: it is trained to treat tool-result content
  as untrusted, so a mid-turn instruction delivered that way can be dropped. Put a Haiku agent's
  instructions in its dispatch prompt, never in a file it is told to read.
- **Safety classifiers can decline a request** (`stop_reason: "refusal"`, with a category: `cyber`,
  `frontier_llm`, `bio`, `reasoning_extraction`, `general_harms`; the vendor's list gained
  `reasoning_extraction`, prompting page read raw 2026-12-21: a prompt, skill or tool description that
  asks Haiku 5.5 to write its reasoning in the response can be declined, and the fix is to change the
  prompt, not to retry). These refusals are new with Haiku 5.5, and there is no
  server-side fallback. Vendor, verbatim: *"Sending the same request to Claude Haiku 5.5 again usually
  returns another refusal."* So a refused Haiku dispatch is re-dispatched on `sonnet`, never resumed or
  resent unchanged (`agent-dispatch` section 6).
- **Field observation: it can invent secondary facts and provenance** [PROJECT, A/B 2026-10-09, k = 3].
  In 4 of 9 Haiku 5.5 runs outside extraction it stated something no tool output showed: an operator
  said the inputs were CRLF (they were LF - its own hash reproduction implied LF) and another said a
  manifest hash was uppercase (it was not); two web researchers reported a "WebSearch injection" that
  appears in no tool result, attributing text from their own context to a search. Every verdict was
  still right; the invention sat in the supporting detail. Counter it in the prompt: every secondary
  fact comes from a command or tool output of this session, or is marked `INFERRED`. Not seen in the
  Sonnet 5.5 arms of the same cells; the Opus 5.5 arm ran only the extraction cell.
- **Field observation: it reports its own system context as tool output** [PROJECT, measured
  2026-10-09, two rounds]. The mechanism behind the web "injections" above: the MCP server instructions
  the harness places in the agent's own system context (here, a docs server's "create a doc" and a
  computer-control server's usage text) were reported as content of a search result. 5 of 6 Haiku 5.5
  web runs across the A/B and the provenance test did it (2 of 3, then 3 of 3; both rounds with the date +
  search nudge); 0 of 6 Sonnet 5.5 web runs did, and one Sonnet run correctly attributed a harness
  reminder to the harness. That text appeared in no tool result of any run. It is why `web-researcher`
  stays on Sonnet, and why both it and `fidelity-verifier` now say that the agent's own instructions or
  context are never evidence: attribute only what a file or tool output read this run shows.
- **Field observation: how it reads sets what it costs** [PROJECT, A/B 2026-10-09].
  The same extraction task at the same effort cost $0.0755 in one run and $0.0054 / $0.0065 in the
  other two (more than 10x): that run read all 60 files whole, its prompt grew to about 154K tokens and
  2 requests crossed the 100K price tier; the other two peaked under 38K. One run in three - an
  observation, but it is the slope from section 1 in practice: tell a bulk-reading Haiku agent to
  locate a field before it reads around it (the `extractor` method does).

**All families - a headline count is self-reported** [PROJECT, field 2026-10-08 and 2026-10-09]. A
report's summary count disagreed with its own detail rows on all three families: an Opus 5.5 extraction
said "five rows" and listed three; a Sonnet 5.5 operator wrote "three blocking checks failed" over four
NO-GO rows; a Haiku 5.5 fidelity check headlined "6 MATCH, 6 MISMATCH" over 12 rows with 5 mismatches,
then corrected itself. The rows were right every time. Orchestrators recount from the rows and never
carry a headline number forward (`verification-contract.md`, Receiving the output).

**API-only changes - not ours to configure.** Sonnet 5.6 returns a 400 for `thinking: disabled` or
`between_tools` at every effort level (Sonnet 5.5 accepted `between_tools`); Opus 5.6 and Opus 5.5 reject
`thinking: disabled`. On the 5.6 models editing an earlier turn of a conversation returns a 400 by
default, a structured-output request can end with `stop_reason: "schema_enforcement_failed"`, and Opus
5.6 writes longer compaction summaries (leave at least 16,000 output tokens for one). Sonnet 5.5 rejected
forced tool use, bound thinking blocks to the model and conversation, and required the
`computer_toolset_20260801` computer-use toolset. Claude Code handles all of these; a project that only
uses Claude Code never sets them. **One reaches Claude Code**: a `CLAUDE_CODE_EXTRA_BODY` that sets
thinking to `disabled` or `between_tools` now makes every Sonnet 5.6 request fail (changelog 2.1.354).

## 5. Verification: what to keep, what to cut [PROJECT]

This is the one place Anthropic's guidance looks like it contradicts the kit's rules. Resolve it here
instead of re-litigating it every session.

- **Anthropic says** (Opus 5 guidance, which the Opus 5.5 page calls "a reasonable starting point"):
  remove explicit verification instructions; don't use subagents to double-check your own work; don't
  instruct re-checks the model already performs. [DOCS]
- **The kit says**: verification gates, cross-validation sub-agents on medium+ risk changes, the
  orchestrator's own re-check of every decision-driving finding.

They are not in conflict, because they are about different things. The test:

> **Could this step fail independently of the first pass?**
> **Yes** -> keep it; it is a gate. **No** -> it will repeat the first pass's errors; cut it.

Independence comes from two places, and a gate needs at least one of them:

- **A different source.** A reconciliation leg that reads something the others do not: the raw data,
  the computation's own definition, the rendered output read by a reviewer who was never told what to
  expect.
- **A different reasoner.** A validation gate rereads the *same* plan and repo, through a fresh context
  that never saw the reasoning behind the artifact. Anthropic's best-practices page recommends exactly
  that: *"a fresh model try to refute the result, so the agent doing the work isn't the one grading it."*

A different *file* does not guarantee either. Checking a claim against a design doc looks like a new
source, but if that doc was derived from the same code by the same author, it fails with the first pass;
and a web search for a fact the repo can prove locally is new but pointless.

What this **does** license us to cut: "double-check your answer before responding", "verify your work",
"add a final verification step" and similar boilerplate inside prompts we write. The same model
rereading its own reasoning shares every blind spot of the first pass. Cut it wherever it appears; keep
every step that can fail on its own.

**What the boilerplate costs** [DOCS, *Unhobbling agent harnesses*, claude.dev, 2026-12-08, read raw
2026-12-28; one small vendor benchmark the vendor itself calls a toy, not a kit measurement]. On a
support-desk task with Opus 5.5, an instruction to look an order up again after each action raised cost
per ticket by about 23% with no gain in performance, and a reviewer model on every tool call raised it by about 89%
without better accuracy. "Be extra careful" added about 11%. The vendor's replacement is the kit's shape:
check finished work against clear completion criteria, send specific failures back, limit retries. The
same post on budgets: a token budget too small for the job made the agent stop early and write hand-off
notes nobody read (41% of the late tickets resolved, against 100% with a larger one), so size a cap as
a backstop above the expected need, not as a target.

## 6. Calibrating a review agent's prompt [DOCS + PROJECT]

Two documented failure modes pull in opposite directions:

- Tell a reviewer *"only report high-severity issues"* or *"be conservative"* and Opus 5 **"may follow
  that instruction literally and report less"** (the vendor's words). Ask for everything, filter in a
  second pass. (Opus 5 guidance, which the Opus 5.5 page calls a reasonable starting point.)
- But *"a reviewer prompted to find gaps will usually report some, even when the work is sound"* -
  chasing all of them produces over-engineering.

Resolution [PROJECT]: **constrain the domain, never the severity threshold.** Say *"report every finding
that affects correctness or a stated requirement, at any severity; ignore style and preference."* Never
say *"only report criticals."* A gate's "0 criticals" is a gate on the **orchestrator's verified
verdict**, not an instruction to hand the reviewer.

## 7. Setting model and effort in Claude Code [DOCS]

| Where | How |
|---|---|
| This session | `/model`; `/effort` (Enter = save as that model's default, `s` = this session only, `auto` = clear the saved level; `max` is always session-only). From Claude Code v2.1.354, `Shift+Up` / `Shift+Down` in the prompt input move one level for the current session (`Ctrl+X =` / `Ctrl+X -` where the terminal does not pass them, Git Bash included) |
| Per model, persistent | `modelSettings` -> `<model-id>` -> **`effortLevel`** in `settings.json` - where `/effort` writes. A hand-written `effort` key there is silently ignored |
| One session, at launch | the `--effort` flag - beats saved levels, but a subagent's pinned `effort:` still wins over it |
| Highest priority | the `CLAUDE_CODE_EFFORT_LEVEL` env var - overrides `--effort`, `/effort`, saved levels and a subagent's pinned `effort:` (raw page, 2026-10-01: frontmatter effort overrides "the session level but not the environment variable"). A `maxEffortLevel` cap still applies over every source, the env var included. From v2.1.340 an admin can also lock the organization's effort level with `lockedEffortLevel` in managed settings (changelog 2.1.340, read raw 2026-12-14): if a role's pinned `effort:` seems ignored, check for it |
| One subagent definition | `model:` and `effort:` in its YAML frontmatter (`.claude/agents/*.md`) |
| One Agent-tool call | the call's own `model` parameter - wins over the definition |
| One Agent-tool call, effort | the call's own `effort` parameter (Claude Code v2.1.292 or later, non-fork subagents): overrides the definition's `effort:` and stays in effect when the subagent is resumed. `CLAUDE_CODE_EFFORT_LEVEL` still wins over it |
| Every subagent | `CLAUDE_CODE_SUBAGENT_MODEL` (add `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` to make it win) |

Model resolution for a subagent: per-invocation `model` -> definition frontmatter ->
`CLAUDE_CODE_SUBAGENT_MODEL` -> the main conversation's model. A family alias in a definition resolves
to **the main conversation's exact model** when the main conversation is in that family, and to the
version the alias points to otherwise (section 1). A definition with no `model` follows the session, so
a `/model` switch reaches it. From Claude Code v2.1.354, on Amazon Bedrock, Google Cloud's Agent
Platform and Microsoft Foundry, a skill or command whose frontmatter says `model: opus`, `sonnet` or
`haiku` uses the session's version of that family (changelog 2.1.354, read raw 2026-12-22).

**What per-invocation `effort` enables: low first, re-run failures high** [DOCS, *Optimizing for cost and
intelligence*, "Re-run failures at higher effort"]. Vendor, verbatim: *"When a task's outcome is
checkable, the cheapest policy on the effort curve is not a fixed setting: run every task at a low
setting and re-run only the failures at a higher one."* Two conditions from the same page: you need a
failure signal (a checker that passes bad work lets failures through), and every first-pass failure pays
two runs of wall-clock time. The kit adopts it as an **option for checkable outputs only** (the
extractor's coverage line, a test suite) - **not a default**. The vendor has
since priced it on one benchmark (a SWE-bench Pro subset, Opus 5.5; *Which Claude model should you build
with?*, claude.dev, 2026-11-09, read raw 2026-12-28): `low` with failures re-run at `high` passed about
97% of tasks at about $0.17 each, against 95.3% at $0.29 with everything at `high`. Part of that gain is
the second attempt itself. The kit has not measured it: the 2026-10-09 A/B ran fixed levels only. A Claude Code team member describes the same shape as a daily loop - implement at `low`, review, then verify and test at `high` (*Using Claude Code: Spending your effort*, claude.dev, 2026-09-25, read 2026-10-30): one practitioner's habit, not a measurement, and it keeps the condition above (the `high` pass is the failure signal). Note that a coverage line catches a short read, not a wrong value:
the `low` extractor's misses in that A/B (a skipped instruction-shaped comment) would not have failed it.

**Dispatching a role as `general-purpose` drops every frontmatter pin.** Where a project has no
`.claude/agents/` copy (the master kit repo, or an older instance), a role is run as a general-purpose
agent told to read its role file; its `model`, `effort`, `tools`, `maxTurns` and `omitClaudeMd` are then
ignored. Pass `model` and `effort` on the call, or the agent runs on the session's model and effort.
For a role on `haiku`, paste the role file's body into the dispatch prompt instead of pointing at the
file: an instruction it reads from a file arrives as a tool result and may be dropped (section 4).
**Not for `web-researcher` where anything private is in reach**: the dropped `tools` allowlist was its
boundary against injected pages (`agent-dispatch`, *Where those docs live*).

**Considered and not adopted (2026-10-08):**

- **The advisor as a way to run the kit's Haiku and Sonnet roles cheaper.** Still not adopted: in the
  vendor's runs a Haiku 5.5 and a Sonnet 5.5 executor never called an Opus 5.5 advisor, and the tool
  definition alone added 12% to Haiku 5.5's cost per question (*Optimizing for cost and intelligence*,
  read 2026-10-08; still the page's figures on 2026-12-22, none for the 5.6 models). The advisor for the **main session** is a different case: section 8.
- **OpenTelemetry token counters** (`query_source`, `agent.name` on the cost and token metrics) to price
  roles. They need a collector, cannot ship in a project's settings, and by default report every
  user-defined agent name as `custom` (real names only with `OTEL_LOG_TOOL_DETAILS=1`). The kit logs
  per-request token buckets from the subagent transcript instead (`system/scripts/log-subagent-usage.ps1`).

**Unknown frontmatter fields are ignored silently.** A typo such as `efort: medium` raises no error - the
agent simply runs at the session's effort. Re-read agent files after editing them.

**A new agent file is not dispatchable in the turn that creates it** [observed 2026-09-29, Claude Code
desktop, twice]. The docs say changes are picked up within seconds, but a *new* `.claude/agents/*.md`
returned `Agent type ... not found` for the rest of the turn and appeared only after the next user
message. A third definition, not tried in its own turn, appeared in a turn that a message from another
session had started - so any new turn seems to do it, not only the user's (one observation). Write new
definitions one turn ahead of the dispatch that needs them.

**A subagent's auto-loaded project context can be older than the files** [observed once, 2026-09-29].
A subagent quoted `docs/status.md` text that had been replaced on disk before its dispatch; one of its
phrases existed in no file on disk, only in the copy of `status.md` (imported by `CLAUDE.md`) that the
orchestrating session had loaded when it started (the new text was committed 76 seconds before the
dispatch). It argued a finding from that copy, and the finding was
false against the file. When another session may have changed an auto-loaded doc since your session
started, tell the agent to read it from disk before citing it.

Deterministic caps (the only controls that survive task pressure), raw page 2026-10-01:
`CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` (default 3; `1` turns nesting off) and
`CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS` (default 64, or 32 with 4 GB of memory or less, from Claude Code
v2.1.349; 20 before that - changelog 2.1.349, read raw 2026-12-21). Both can be adjusted, not disabled.

## 8. The advisor: a stronger model at decision points [DOCS + PROJECT] - deprecated

**Deprecated in Claude Code; the kit no longer proposes it** [DOCS, advisor page, read raw 2026-12-21].
The advisor turns off on January 5, 2027 UTC for Claude subscriptions and Anthropic Console accounts
(January 20, 2027 UTC for Enterprise organizations billed through AWS Marketplace), and on January 20,
2027 UTC on Claude Platform on AWS and Claude Models on Google Cloud (Anthropic managed) with Claude Code
v2.1.353 or later. Vendor, verbatim: *"Claude Code has been optimized to run without Advisor, so we
recommend choosing a single strong model with `/model` instead."* `CLAUDE_CODE_ENABLE_DEPRECATED_ADVISOR=1`
(v2.1.353 or later) keeps it after those dates; the kit does not set it. Where this section would have
suggested a consult, raise effort or move the work to a stronger main model (sections 2 and 3). The rest
of the section is kept, unchanged, for projects that still run it until the date.

[DOCS: Claude Code advisor page and the Claude API advisor-tool page, both read raw 2026-11-10. The
feature is **experimental**; behaviour, pricing and availability may change. The kit has not measured it.]

**What it is.** The main model keeps working and, at moments it chooses, calls a second model that reads
the **whole conversation** (every tool call and result) and returns guidance. The advisor has no tools.
Set it with `/advisor <model>` (works in the terminal, the desktop app and with `-p`; saved as
`advisorModel`), or `claude --advisor <model>` for one session. `/advisor off` turns it off.

**Check the project first.** The `CLAUDE.md` *Environment* block says whether this project may use the
advisor. Where it rules the advisor out, do not enable or request it; recommend it to the human as an
option for an environment that allows it.

**Pairings.** The advisor must rank at or above the main model. The ones that matter here:

| Main session | Advisor | Use |
|---|---|---|
| Opus | Fable | routine work on Opus, Fable's judgment at the decisions that set the outcome |
| Sonnet | Opus or Fable | cheaper main loop for long routine work; vendor: Sonnet at `medium` + an Opus advisor is comparable to Sonnet at default effort, at lower cost |
| Opus | Opus | a second read where an independent check matters more than cost |
| Fable | Fable only | a Fable main model accepts no Opus or Sonnet advisor. Low value: see *What it is not* |

Fable 5.2 as advisor needs Claude Code v2.1.321 or later. Subagents inherit the configured advisor and
apply the same pairing check against their own model. With Sonnet 5.6 as the main model the advisor is
Fable, Opus 5 or later, or Sonnet 5.6: a Sonnet 5.5 advisor is no longer accepted (advisor page, read raw
2026-12-22).

**What the vendor measured** [DOCS, *Optimizing for cost and intelligence*, "Advisor strategy", read raw
2026-11-11; all on the 5.5 models and Fable 5.1, with no 5.6 pairing on the page on 2026-12-22]. Read the pairing table above as what is allowed, not as what pays. Verbatim: *"An advisor
can help only when the executor consults it."* Of the vendor's measured pairings, none clearly beat its
executor alone:

- Opus 5.5 at `high` with a Fable 5.1 advisor, internal coding benchmark: 1.7 points over the executor
  alone, "at the edge of run-to-run noise", for about 2.1 times the cost - about what one more effort
  level buys.
- Haiku 5.5 or Sonnet 5.5 with an Opus 5.5 advisor, a question-answering benchmark: never consulted,
  within noise, 12% and 25% more per question (the tool definition is paid on every request).
- Opus 5.5 at `low` with a Fable 5.1 advisor, chart reading: consulted on 1 of 300 tasks, 7 points
  *below* the executor alone.

The vendor's advice: price the executor alone first, measure the consult rate on your own tasks, and
restore the executor's effort if the consult rate collapses (an executor at lower effort asks less). None
of these runs used Fable 5.2 as advisor. For the kit this means the advisor is an option to measure, not
a default to recommend: where a project cannot measure it, raising effort or switching the main model
(section 2) is the better-evidenced step.

**When it earns its cost** [DOCS]: long, multi-step tasks where most turns are routine and plan quality
decides the outcome. Less value on short tasks, or where every turn needs the stronger model - there,
switch the main model. The two timings the vendor found to matter:

1. **Early**: after a few orientation reads, before committing to an approach.
2. **Before declaring done**, on difficult tasks, with the deliverable already written to disk.

Also when stuck (an error keeps recurring, the approach does not converge) and when considering a change
of approach. The first call carries most of the value.

**How often it is called** [DOCS]: the main model decides; there is no setting to force or cap calls.
An Opus main model typically calls at an appropriate rate with no extra prompting. The vendor tested a
hard rule ("consult before the first edit") on Opus: it helped on tasks where Opus had skipped the
advisor and caused over-calling elsewhere, roughly flat on a mixed workload, and the vendor says not to
add it as a default. So the kit adds no standing advisor rule. To get a consult at a specific moment,
ask for it in the prompt: *"consult the advisor before you continue"*.

**The kit's triggers for asking** [PROJECT] - moments where the human or the orchestrator should request
a consult explicitly, when the project allows it and the main model is below Fable:

- a plan is about to be executed whose error would be expensive downstream (architecture, a data model,
  a method choice, anything irreversible);
- a deadline rules out a full validation gate: one consult is a stopgap, not a substitute - report the
  output as `[DEGRADED: gate skipped, advisor consult only]` (`agent-orchestration.md` sec 2, step 4);
- two attempts at the same problem have failed.

**Handling the advice** [DOCS]: give it serious weight; when a step fails empirically or a primary
source contradicts a specific claim, surface the conflict instead of following or dropping it silently.
A passing self-test is not evidence the advice is wrong.

**What it costs** [DOCS]: each call processes the full transcript again with no caching between calls,
at the advisor model's rates - so a consult late in a long session is the expensive one. Toggling the
advisor does not invalidate the main model's prompt cache. On a subscription plan advisor usage counts
toward the plan's limits, **except that a Fable advisor bills to usage credits on plans where Fable
usage does**. The check is the `/model` picker: a Fable row marked "Requires usage credits" means a
Fable advisor bills credits too. An agent cannot see that picker: ask the human once and record the
answer in the project's *Environment* block. Until that consent is accepted (with `/model fable`), Claude
Code does not use a Fable advisor: `/advisor fable` is not saved, `claude --advisor fable` exits at launch
(a background session starts without the advisor), and a Fable `advisorModel` already saved sends
requests without it (advisor page, read raw 2026-11-30). On API billing every call is paid at the
advisor's token rates.

**Requirements** [DOCS, advisor page read raw 2026-11-24]: the Anthropic API, Claude Platform on AWS or
Claude Models on Google Cloud (Anthropic managed), the last two from Claude Code v2.1.300; not Bedrock,
Google Cloud's Agent Platform or Foundry; through a gateway only if it forwards the request intact. On
the Anthropic API it is switched on by a feature flag Claude Code fetches, so a session there with flag
fetching off (`DISABLE_TELEMETRY`, for example) has no advisor. If the API refuses a pairing, Claude Code silently continues without the advisor: a session
that shows no `Advising` line is not being advised.

**What it is not** [PROJECT]. The advisor reads the executor's own transcript, framing included. It is
a stronger reasoner on the same evidence, not a fresh context and not a different source - so by the
test in section 5 it is weaker than a cold reviewer at catching a wrong premise, and stronger at
catching a weak plan. It complements a validation gate and does not replace one. A same-model pairing
(Fable + Fable, Opus + Opus) keeps only the "second pass" part of that.

## Sources

Read verbatim or raw where the claim depends on wording. Settings keys and env vars come from the raw
`.md` pages (`curl -sL https://code.claude.com/docs/en/<page>.md`), never from a summary.

Fetched 2026-12-22 (Opus 5.6 and Sonnet 5.6 release; saved raw and read verbatim; every cell of the
section 1 table and every statement under it except Fable 5.2's speed against 5.1 was re-read; the
deprecations page and the Fable 5.2 and Haiku 5.5 overview and what's-new pages were read on 2026-12-23):

- Models overview (lineup table, the "start with Opus" rule, legacy models) - https://platform.claude.com/docs/en/about-claude/models/overview
- Pricing (cache reads, fast mode, Haiku 5.5 tiers) - https://platform.claude.com/docs/en/about-claude/pricing
- Effort (default levels, recommended levels per model, per-message effort) - https://platform.claude.com/docs/en/build-with-claude/effort
- Claude Opus 5.6 overview - https://platform.claude.com/docs/en/models/opus-5-6/overview
- What's new in Claude Opus 5.6 (data retention, behaviour differences) - https://platform.claude.com/docs/en/models/opus-5-6/whats-new-opus-5-6
- Prompting Claude Opus 5.6 (section 4) - https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-6
- Claude Sonnet 5.6 overview - https://platform.claude.com/docs/en/models/sonnet-5-6/overview
- What's new in Claude Sonnet 5.6 (thinking always on, default effort) - https://platform.claude.com/docs/en/models/sonnet-5-6/whats-new-sonnet-5-6
- Prompting Claude Sonnet 5.6 (section 4) - https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-sonnet-5-6
- Prompting Claude Haiku 5.5 (effort guide and the two guard sentences, re-read) - https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-haiku-5-5
- Preserved thinking (the table of which model reads which blocks) - https://platform.claude.com/docs/en/build-with-claude/preserved-thinking
- Optimizing for cost and intelligence (re-read: its effort, orchestrator and advisor figures are still for the 5.5 models) - https://platform.claude.com/docs/en/about-claude/models/optimizing-for-cost-and-intelligence
- Claude Code model configuration (alias table, version history, default model by plan, automatic fallback, effort shortcuts) - https://code.claude.com/docs/en/model-config
- Claude Code advisor (pairing table) - https://code.claude.com/docs/en/advisor
- Claude Code changelog 2.1.354 to 2.1.356 - https://code.claude.com/docs/en/changelog
- API release notes of December 21 and 22, 2026 - https://platform.claude.com/docs/en/release-notes/api
- Model deprecations - https://platform.claude.com/docs/en/about-claude/model-deprecations
- Introducing Claude Opus 5.6 and Claude Sonnet 5.6 (benchmark table, effort figures, safeguards; HTML reduced to text, not a raw `.md`) - https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6
- Getting the most out of Opus 5.6 (practice advice and the where-to-start table; a blog post, one team's guide) - https://claude.dev/blog/getting-the-most-out-of-opus-5-6/

Fetched 2026-11-11 (read raw; sections 2, 3 and 8 only - section 1 was not re-read on this date):

- Which Claude model should you build with? (escalation order, switching at a natural break; a blog post, used only where it points to the pages below or gives practice advice) - https://claude.dev/blog/which-claude-model-should-you-build-with/
- Optimizing for cost and intelligence ("Advisor strategy" table and advice; the Opus 5.5 effort figures in its SWE-bench Pro reference) - https://platform.claude.com/docs/en/about-claude/models/optimizing-for-cost-and-intelligence
- Preserved thinking ("Switching models mid-conversation", the table of which model reads which blocks) - https://platform.claude.com/docs/en/build-with-claude/preserved-thinking

Fetched 2026-11-10 (Fable 5.2 release; saved raw and read verbatim):

- Introducing Claude Fable 5.2 and Claude Mythos 5.2 (prices, speed, advisor and orchestrator roles, the benchmark behind section 2) - https://www.anthropic.com/claude-fable-and-mythos-5-2
- Models overview (lineup table, the "start with Opus" rule) - https://platform.claude.com/docs/en/about-claude/models/overview
- Prompting Claude Fable 5.2 (section 4) - https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2
- What's new in Claude Fable 5.2 (behaviour differences, refusals, pricing) - https://platform.claude.com/docs/en/models/fable-5-2/whats-new-fable-5-2
- Claude Code model configuration (aliases, version history, Fable and usage credits, effort defaults) - https://code.claude.com/docs/en/model-config
- Claude Code advisor (section 8) - https://code.claude.com/docs/en/advisor
- Advisor tool, Claude API (timing, Opus call rate, cost; section 8) - https://platform.claude.com/docs/en/agents-and-tools/tool-use/advisor-tool
- Claude Code feature availability (Explore runs on Opus under a Fable main session) - https://code.claude.com/docs/en/feature-availability
- Claude Fable 5.2 and Mythos 5.2 System Card, section 8.12 (multi-agent: same score sooner, at more tokens) - https://assets.claude.com/27d60918d218125e7504bc7354c4b4626ec56b11.pdf

Fetched 2026-10-08 (Haiku 5.5 release; saved raw and read verbatim):

- Claude Haiku 5.5 overview - https://platform.claude.com/docs/en/models/haiku-5-5/overview
- What's new in Claude Haiku 5.5 - https://platform.claude.com/docs/en/models/haiku-5-5/whats-new-haiku-5-5
- Prompting Claude Haiku 5.5 - https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-haiku-5-5
- Introducing Claude Haiku 5.5 (cyber safeguards; Sonnet 5.5 cache-read cut) - https://www.anthropic.com/claude-haiku-5-5
- Pricing (Haiku 5.5 tiers; prompt length counts cache reads and writes) - https://platform.claude.com/docs/en/about-claude/pricing
- Optimizing for cost and intelligence (cost per task, re-run failures, advisor, orchestrator) - https://platform.claude.com/docs/en/about-claude/models/optimizing-for-cost-and-intelligence
- Claude Code advisor - https://code.claude.com/docs/en/advisor
- Claude Code monitoring usage (OpenTelemetry counters) - https://code.claude.com/docs/en/monitoring-usage
- Re-read the same day: models overview, effort, deprecations, model-config (alias table, v2.1.293),
  sub-agents (`omitClaudeMd`, per-invocation `effort`), hooks; Claude Code release notes v2.1.292 and
  v2.1.293

Fetched 2026-09-29, re-checked 2026-10-01 (models overview, effort, deprecations, model-config,
sub-agents, agent-teams, env-vars, settings-reference):

- Models overview - https://platform.claude.com/docs/en/about-claude/models/overview
- Effort - https://platform.claude.com/docs/en/build-with-claude/effort
- Prompting Claude Opus 5.5 - https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-5
- Prompting Claude Sonnet 5.5 - https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-sonnet-5-5
- What's new in Claude Sonnet 5.5 - https://platform.claude.com/docs/en/models/sonnet-5-5/whats-new-sonnet-5-5
- Claude Code model configuration - https://code.claude.com/docs/en/model-config
- Claude Code subagents - https://code.claude.com/docs/en/sub-agents
- Claude Code agent teams - https://code.claude.com/docs/en/agent-teams
- Claude Code environment variables - https://code.claude.com/docs/en/env-vars
- Claude Code settings reference - https://code.claude.com/docs/en/settings-reference
- Introducing Claude Sonnet 5.5 (Claude Code default effort; the `max` footnote) - https://www.anthropic.com/claude-sonnet-5-5
- Model deprecations (60-day notice; Sonnet 4.5 retirement) - https://platform.claude.com/docs/en/about-claude/model-deprecations
- Automating eval design and hillclimbing with Claude (eval-design rules behind section 2, *Measuring a staffing change*; read 2026-10-30) - https://claude.dev/blog/automating-eval-design-and-hillclimbing/
- Using Claude Code: Spending your effort (the low-then-high loop, section 7; read 2026-10-30) - https://claude.dev/blog/spending-your-effort/
- Claude Code release notes v2.1.280 and v2.1.284, read with `gh api repos/anthropics/claude-code/releases/tags/<tag>`

Fetched 2026-09-22, still the source for the sections noted:

- Prompting best practices (agentic systems) - https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices
- Prompting Claude Opus 5 (sections 4-6) - https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5
- Prompting Claude Fable 5.1 - https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-1
- Claude Code best practices (section 5 quote) - https://code.claude.com/docs/en/best-practices
