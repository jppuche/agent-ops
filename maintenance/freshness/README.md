# Kit freshness - how the kit keeps up with the vendor

Maintainer tooling, not product: `init-project` does not copy this folder into a project.

A cloud scheduled task runs once a week. It runs a detector that reads the vendor's official pages
raw and compares them with the markers in `state.json`. If nothing changed, the run ends and leaves
nothing. If something changed, the session classifies each change against the kit, edits what needs
editing, and opens a pull request whose body is the run's log. A script decides whether that pull
request may be merged by the run or waits for the maintainer.

## Files

| File | What it is |
|---|---|
| `detect.py` | The detector. `curl` plus parsing, no model. Writes its findings outside the repo. |
| `state.json` | Markers and hashes only: the last changelog entry processed, the doc indexes, a hash per section of every vendor page the kit cites, the announcement URLs already seen. No vendor text. |
| `check.py` | The gate. Reads the committed diff and prints `MERGE`, `HOLD` or `FAIL`. |
| `RUN.md` | The procedure the scheduled session follows. |

## What is watched

| Source | How a change is detected |
|---|---|
| Claude Code changelog, API release notes | entries above the marker (the last entry processed), or the marker entry's text changing |
| `llms.txt` of code.claude.com and of platform.claude.com (API reference excluded) | a page added, removed or retitled |
| Every code.claude.com / platform.claude.com doc page cited in `system/`, `agents/`, `skills/`, `docs-seed/` or `CLAUDE.md.template` | a section's hash changing, or the page returning 404 |
| claude.dev posts (`llms.txt`), anthropic.com sitemap (`news/`, `claude/`, `features/`, `research/`, one-segment pages), claude.com sitemap (`resources/articles/`, `resources/guides/`) | a URL not seen before |
| The model lineup | the ids in the *Claude API ID* row of the vendor's models overview differ from the ids in the *API id* row of the playbook's section 1 |

The watch list of doc pages is derived from the kit's own citations: cite a page and it is watched,
drop the citation and it is not. The engineering posts are covered through `research/`
(anthropic.com/engineering redirects there). Not covered: claude.com/blog (on 2026-11-24 its index
linked to claude.dev posts), the other sections of the claude.com sitemap (marketplace, customer
stories, webinars, translations), and any page behind a login. The `research/` and claude.com
lists started from the sitemaps as they were on 2026-12-23, when those sections were read by hand
(33 of 244 research pages and 47 of the claude.com entries, chosen by title): an entry from before
that date that was not chosen then will not come up by itself.

Nothing fetched is cut. A source longer than 60,000 characters is written as numbered part files,
and the run reads every part. Each run fetches at most 12 new doc pages and 8 new posts per source;
the rest are not marked as seen, so the next run fetches them.

**When the lineup changes**, the detector also writes whole, under `delta/lineup/`, the pages
section 1 of the playbook is verified against (models overview, pricing, effort, deprecations,
preserved thinking, Claude Code model configuration) and the overview, what's-new and prompting
pages of each new model. The run drafts the lineup update from them (`RUN.md`, *A lineup change*)
and the gate always holds it. The check has no marker: it compares the vendor's page with the
playbook, so it keeps reporting until the playbook names the new ids.

## The gate

`check.py` reads the diff between the base branch and the run's branch.

- **FAIL** (no merge, the pull request says why): an em dash or an invisible character in an added
  line; a URL outside the vendor's domains; a model id, price, Claude Code version, model version or
  setting name that is neither in the text the detector fetched nor already in the kit; a `state.json`
  that is not the detector's own output.
- **HOLD** (pull request left open for the maintainer): any file outside `system/*.md`,
  `CHANGELOG.md`, `UPGRADING.md`, `README.md`, `README.es.md` and `state.json`; a model version named
  outside the two version files; `last_verified` moved in the playbook; more than 200 kit lines
  changed; a lineup change, a lineup check that did not run, or a change to the *API id* row of
  the playbook's section 1 (read from git, not from the detector's report).
- **MERGE**: everything else. The run squash-merges its own pull request.

While a freshness pull request is open, later runs do not open another: they comment on it and stop.
The markers advance only by merging, so nothing is lost by leaving one open; it is re-detected.

## Operating it

- **Where it runs**: a cloud scheduled task on the maintainer's claude.ai account
  (claude.ai/code/routines, or *Scheduled* in the desktop app's Code tab). Each run is a full session
  under the task's *History*. A run marked as succeeded only means the session ended: the pull request
  body is the record of what it did.
- **Pause or stop**: the on/off switch on the task's page. Deleting the task is also done there.
- **Run by hand**: *Run now* on the task's page.
- **Locally**: `python maintenance/freshness/detect.py detect --out <a folder outside the repo>` shows
  what a run would find, without changing anything.
- **Undo a merge**: `git revert <commit>` on `main` and push. That also puts the markers back, so the
  next run finds the same changes again. The branch rules refuse a force-push to `main`.
- **Environment**: the task's cloud environment needs `claude.dev` in its allowed domains (the default
  allowlist covers the other sources, `claude.com` and `www.anthropic.com` included: cloud environments
  page, *Default allowed domains*, read raw 2026-12-22). Without it the run reports claude.dev as not read every week:
  that was the case in every cloud run from 2026-11-30 to 2026-12-21, so no claude.dev post reached
  the kit through this run in that time. The setting is at claude.ai/code: the environment selector,
  *Edit cloud environment*, *Network access*, *Additional allowed domains*. A source that is not
  read now also opens or updates the `kit freshness: source not read` issue on every run that reaches the detector (a run that finds an open
  freshness pull request stops before it). A new page or post that fails to fetch counts as unread
  and stays unseen, so the next run tries it again.
- **No connectors** are attached to the task, and it gets no web tools: the detector is the only
  reader of the network.
- **Notifications**: the session acts with the maintainer's GitHub identity, so GitHub sends no email
  for its pull requests or issues. When something needs a person, the run sends one push notification
  through the Claude app if that tool is available; otherwise check the task's history or the repository.

## Limits worth knowing

- The session that reads the vendor text is the same one that can push. The defence is that the text
  arrives as files from a script, that the allowed paths exclude everything a kit user executes, and
  that the merge verdict comes from `check.py`, not from the session. It is not the separation a
  second identity would give (a CI bot that cannot approve its own pull request).
- A parser that stops matching (the vendor changed a page's layout) makes that source "not read". It
  does not pass as "no changes".
- Scheduled tasks are a research preview: limits and behaviour can change.
- The cloud proxy cannot delete branches, so each run's `claude/kit-freshness-<date>` branch stays on
  the remote after its merge unless the repository deletes head branches automatically.
- First run, 2026-11-24: 92 seconds from start to merged pull request for a markers-only change. The
  session's permission classifier refused a `git reset --hard` in the preflight, which is why the
  procedure now only checks that the checkout is clean.
