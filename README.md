# Agentic skills library

Skills for coding agents, shared by Claude Code and OpenAI Codex, installed once for every project on this Mac.

## Goal

An agent should not grade its own work. The skills here make the two harnesses check each other: whichever one builds, the other reviews the plan before any code is written, the screenshots after a page changes, and the diff before the commit. The reviewer runs headless from the command line, reports only must-fix findings, and may not change the work. The user stays the judge of plans and designs. The code review loop runs without supervision and ends in a commit, never a push.

One skill reaches past the two harnesses. `ask-gemini` gives Gemini, a third model family, the jobs a Perplexity model council assigned it in November 2026: watching video and listening to audio, an independent second opinion on a decision that is costly to reverse, and, through the user, searching Gmail and Drive or asking a Gemini Notebook. Planning, coding and reviews stay with Claude and Codex, except on the ladder below.

**Degrade honestly.** Every review starts at the top — cross-harness, the most powerful model, the highest effort; the skills put `REVIEWER_STRENGTH=max` on every reviewer launch — and gives ground in a fixed order: effort first, then model, then harness. The harness rungs come from the October cycle's evidence (report, "Self-review degrades; cross-family judges accept fewer wrong answers"): rung 1, another model family — in the ranking of December 2026, strongest first, Claude, then Codex, then Gemini, so for either builder the other CLI comes before Gemini, which reviews through `ask-gemini`'s `--review` job; rung 2, the builder's own CLI on the strongest model that is not the builder's, in a fresh context; rung 3, the builder's own model, the floor worth having. Since 28 December 2026 the ladder walks itself through rung 1 only: rungs 2 and 3 are same-family and off by default, so one runs only when the user has allowed a same-family review — in the task's words, in an answer to the skill's offer, or in a standing instruction — and its rung line names that leave. Without a cross-family reviewer and without that leave, the honest outcome is no review, said plainly, with the offer left to the user. Within a CLI rung, a reviewer that fails at the top is retried at medium effort, then on its harness's own configured model, before the ladder moves on; Gemini's pin is already the highest effort that fits its deadline. In-context self-review sits below the ladder and is never presented as a review. A review that ran anywhere below the top names what ran in one line the user sees — a Codex reviewer that passed its deadline and answered on resume at medium effort counts, and its run record says `deadline: true`; silent degradation would counterfeit what this library is for. The review loop skips the Gemini rung only because its machinery parses schema'd findings, which `ask.sh` doesn't return. The family ranking is a dated fact, not a law: it lives in this paragraph and in `reviewer.sh`'s strength pins, and a research cycle re-checks it. On claude.ai, the `project-review` skill under `claude-ai/` carries the same rubric and chooses its route by the tools its session has: a project thread with a linked computer hands the material over, stripped, for a rung 1 review on that computer, and the same-model audit in a fresh thread runs only on the user's word, labelled the same way.

The library stays small on purpose: eight skills, one installer, one claude.ai upload, one instruction block and their checks, all readable in one sitting.

## Status

Second version, October 2026. Installed on this Mac with Codex CLI 0.160.1 and Claude Code 2.1.294. `tests/check.sh` holds this repository's checks, and `tests/live.sh` tests the real reviewers; `AGENTS.md` says when to run each.

The first [research cycle](research/README.md), in October 2026, compared the library with about twenty comparable libraries, both CLIs' built-in review commands, and the published evidence on cross-model review. It confirmed the design and produced an [implementation plan](research/2026-10-07-cross-agent-review-landscape/plan.md). The second version carries out its first part:

- The Claude reviewer can no longer edit: it has no editing tools, ignores every settings file, and may run only the listed checks. Plan and design reviewers are read-only in both harnesses.
- The Codex reviewer runs at the user's configured reasoning effort.
- The review loop runs three rounds at most and names the reason it stopped.
- A reviewer that runs too long is stopped, and a Codex reviewer is then asked for its findings so far.
- `ship`, now `land`, starts only when the user calls it by name.
- This repository has an `AGENTS.md` and checks of its own.

Since then, each skill names its scripts relative to its own folder, and `./install.sh --check` reports whether the installed copies match this repository. The review loop now takes the CLIs' own review tests, gets its findings as JSON, has a second reviewer try to disprove them, keeps a ledger of every finding, and logs every round. The design review takes its screenshots with Playwright: the whole page in readable tiles, tablet, phone, dark mode and keyboard focus, a canary image that proves the reviewer saw them, and a Lighthouse accessibility audit. Only the reviewer sees those screenshots: the user gets the live page, opened in a browser tab and left running for them to try, in a Superset workspace through the `superset` CLI, checked on version 1.36.0. The Codex reviewer keeps the loop's own prompt rather than Codex's `review` command, which found one more bug in a two-case comparison but replies in a format the loop would have to parse; the prompt took over that command's rule not to stop at the first finding.

In November 2026 `ask-gemini` added Gemini 4 Argon as a specialist, run headless through the Antigravity CLI, `agy` 1.4.12, on a Google AI Pro plan. Before it was built, a test showed Argon reading a short clip and naming its colours, their times and a spoken number correctly, and showed that it can't reach anything outside its own folder. Claude Code and Codex then each ran the installed skill on that clip from start to finish. The reviewers can also run at maximum strength: `REVIEWER_STRENGTH=max` picks the strongest model and effort each harness offers, and the review log records the strength, model and effort of every round.

On 24 November 2026 Claude Code 2.1.331 began bundling a `/ship` command of its own, which a user skill of that name can't override: Claude Code skips the skill and says so at startup. The built-in pushes, opens a pull request and watches it, but never merges, so `ship` became `land`, and the installer removes the old installed copy.

In December 2026 Google retired Gemini 4 Argon, and `agy` 1.6.1 no longer offers it, so `ask-gemini` now runs Gemini Carbon, the replacement Google names, and its text says Gemini rather than a model's name. Fixing that uncovered a second problem: since 1.5.7 `agy` starts headless runs in auto mode, which reads files outside the workspace without asking, and the live test's checks on Gemini's folder had passed only because Argon never started. `ask.sh` now pins the default mode and hands `agy` the throwaway folder as its temporary folder, and each of those checks needs proof that Gemini tried and was refused.

Later in December 2026, a review asked for in a claude.ai project thread, where nothing of this library exists, got an unlabelled self-review instead — the incident behind the [2026-12-25 cross-harness review brief](research/2026-12-25-cross-harness-review/brief.md). The library now degrades honestly instead: the review ladder above, with Gemini as the second cross-family reviewer through `ask.sh --review` and fallback rungs in every review skill; `review-instructions`, a fourth review target that reads instruction files as instructions rather than diffs; and `project-review`, a slim claude.ai skill under `claude-ai/` that audits a project's instructions, fields and knowledge in a fresh thread with a refutation pass. One rubric feeds all of it: `./install.sh --zip` splices `skills/review-instructions/rubric.md` into the generated reviewer prompt and the upload's SKILL.md, stamps the upload with the rubric's hash, and builds a reproducible zip; `--check` reports drift and staleness. The upload itself stays manual — claude.ai gives no other way in — and its checklist, planted-error probes included, is `claude-ai/project-review/CHECKLIST.md`.

On 28 December 2026 the upload failed in a new way: asked to review a project's instructions, a project thread with the user's MacBook linked audited at rung 3 anyway, because the skill probed its own cloud container, found no library there and called the cross-family review out of reach — the incident, measured against a rung 1 rerun through the linked Mac, is the [2026-12-28 brief](research/2026-12-28-rung-1-from-claude-projects/brief.md). The upload now chooses its route by the tools its session has and hands a stripped bundle to a session on a linked computer, where the library reviews it cross-family. The same day the user turned the same-family rungs off by default across the library: every ladder now ends at its last cross-family reviewer, a same-family review runs only when the user allows it, and a skill that reaches that end without one reports that no review ran instead of reviewing anyway.

## The skills

| Skill | What it does |
|---|---|
| `review-plan` | One round of review on a plan before any code is written |
| `review-design` | One round of review on the look of a changed page, from screenshots; then the live page opens for the user |
| `review-loop` | Code review by the other agent, fixes, and repeat while the findings keep falling; then a commit |
| `review-instructions` | One round of review on instruction files — a CLAUDE.md or AGENTS.md, a skill prompt — as instructions, not diffs |
| `save-review` | The reviewer writes its findings to `.local/review.md` for another agent |
| `apply-review` | The builder fixes the findings it agrees with and asks the user about the rest |
| `land` | Checks, commit, take in the default branch, push, pull request, squash-merge; only when the user calls it by name |
| `ask-gemini` | Gemini watches a video, listens to audio or gives an independent second opinion; for Gmail, Drive and a Gemini Notebook, a prompt the user runs in Google's apps |

`instructions/` holds the default sequence for any task that adds or changes behaviour: plan, plan review, the user's go-ahead, build and the project's checks, design review where a page changed, the user's feedback, instructions review where instruction files changed, the code review loop, commit. Shipping only when the user calls `land` by name: `/land` in Claude Code, `$land` in Codex. Claude Code's own `/ship` is a different command: it pushes, opens a pull request and watches it, but never merges.

What lets the review loop run unsupervised:

- The reviewer reports only must-fix findings that pass the tests both CLIs' own review commands use: introduced by this change, shown to affect any other code it names, resting on no unstated assumption, and something the author would fix. Each comes as JSON, with a file and line, a failure scenario, and whether it was confirmed by running something, by reading the code, or neither.
- A second, fresh reviewer tries to disprove every finding that wasn't confirmed by running, and the disproved ones never reach the builder.
- The builder sorts the rest into accepted, deferred, rejected with one of five recorded reasons, or a choice it rules on. `.local/decisions.md` keeps one entry per finding, and a reworded repeat of a settled finding counts as that finding. A finding the builder still rejects after the reviewer raised it again goes to a fresh referee; only one the referee can't settle reaches the user.
- Each round's fixes are snapshotted as git trees, so the next round sees exactly what they changed, new files included, and checks first that no test was weakened.
- The loop runs three rounds at most. It stops sooner when the number of accepted findings rises, or when the diff has grown beyond its starting size by more than half, or by more than 200 lines where that allowance is larger. Its summary names the reason it stopped.
- The reviewer has no tool that can edit the work. In code reviews it may run the project's checks, which can write, and the Codex reviewer's sandbox can write in the repository, so a fingerprint of the work is taken before and after each review, and a change made during a review is caught.

## Install

```bash
./install.sh
```

This copies each skill to `~/.agents/skills/<name>`, which Codex reads, links it from `~/.claude/skills/<name>`, which Claude Code reads, and adds the instruction block to `~/.claude/CLAUDE.md` and `~/.codex/AGENTS.md`. Run it again after changing anything here. `./install.sh --check` reports each installed skill and instruction block as current, changed or missing, and notes when a CLI differs from the version `tests/live.sh` last passed on. `./install.sh --uninstall` removes exactly what it installed.

`claude-ai/project-review` is the one artifact the installer cannot manage. `./install.sh --zip` rebuilds its `SKILL.md` and `claude-ai/project-review.zip` from the shared rubric — the same bytes every time, so the build is checkable — and uploading the zip at claude.ai/customize/plugins stays a manual step, with the checklist in that folder. `--check` fails when a generated file drifts from the rubric and notes when the zip is missing or older than what it should hold; what claude.ai actually has, only the re-upload fixes.

Every installed copy carries a marker that names the commit it came from. The installer refuses to replace a same-name skill it didn't create, and removes only marked copies. A skill that was renamed or dropped is listed in `retired_skills` at the top of `install.sh`: installing and uninstalling remove its marked copy, and `--check` reports one left behind as stale. Edit the source here and reinstall; edits made to installed copies are overwritten. A script that several skills use, such as the reviewer runner, is a symlink here and becomes a file of its own in each installed copy.

Both locations are needed. Claude Code does not read `~/.agents/skills` itself but follows the symlink from `~/.claude/skills`. Codex also still reads `~/.codex/skills`, so a same-name skill there would shadow the installed one; the installer warns when it finds one. Both were checked on the versions above.

## What a project needs

- An `AGENTS.md` that says how to run its checks, such as tests and a typecheck. The skills refer to "the project's checks" and look there. Claude Code reads a project `AGENTS.md` natively since version 2.1.277 when there is no `CLAUDE.md`; a `CLAUDE.md` containing `@AGENTS.md` still works.
- A GitHub remote, for `land`.
- Google Chrome and Node.js, for `review-design`. Its scripts fetch Playwright 1.63.0 and Lighthouse 13.5.0 through `npx` on first use and drive the installed Chrome, so no browser is downloaded.
- `agy`, the Antigravity CLI, signed in with a paid Google AI Pro account, for `ask-gemini`, and ffmpeg for its frame checks. Its runs count against the plan's allowance for Gemini models, a weekly limit and a five-hour one, which `agy usage` shows as percentages; Google doesn't publish their size.

Working files go in `.local/` in the project. The scripts add `.local/` to the repo's local git exclude list if the project doesn't ignore it.

## How the reviewer is run

`skills/review-loop/scripts/reviewer.sh` runs the other agent from the command line: `codex exec` when Claude Code is the builder, `claude -p` when Codex is.

- Plan and design reviews are read-only. Codex runs in its `read-only` sandbox, and Claude gets only the `Read`, `Grep` and `Glob` tools.
- Code reviews pass `--run-checks`. Claude then also gets the shell, in `dontAsk` mode: it may run read-only commands and the exact check commands the builder listed in `.local/review-checks`, and every other command is denied. Codex runs in its `workspace-write` sandbox, which test suites need for their caches but which also lets it edit files, and it may keep scratch files in `.local/scratch/`. The checks themselves can write too, which is why the builder compares a fingerprint of the work before and after each review.
- Claude runs with `--restricted`, which ignores every settings file, so no allow rule in a user or project file can open the shell to it; the script passes on only the user's model and effort from `~/.claude/settings.json`. `--safe-mode` also leaves out CLAUDE.md, skills, plugins, hooks and MCP servers, which cut a one-word launch in `tests/live.sh` from about $0.10 to under a cent.
- Each reviewer runs on its harness's own model and reasoning effort, as set in `~/.codex/config.toml` and `~/.claude/settings.json`. `REVIEWER_MODEL` names another model, as the reviewing CLI names it, and `REVIEWER_EFFORT` another effort.
- `REVIEWER_STRENGTH=max` runs the reviewer on the strongest model and effort its harness offers. Since December 2026 the skills put it on every reviewer launch themselves, so a review runs at maximum strength unless the user asks for the harness's own settings. Claude runs as `best`, Claude Code's alias for Fable where the account has it and Opus otherwise, at `max` effort; no settings key can set that level, and the chosen effort also goes to Claude as `CLAUDE_CODE_EFFORT_LEVEL`, since that variable outranks the flag and the builder's environment may carry one. Codex runs as `gpt-6.3-astra`, the model its catalog calls its most capable, checked on 0.180.0-alpha.5.1 on 25 December 2026, at `max`, its deepest reasoning level that fits a deadline: `ultra` adds task delegation, and `persistent` works to a 24-hour budget, so an eight-minute reviewer would start either only to be stopped — `REVIEWER_EFFORT=persistent` overrides the pin where a review really should run that way. The pins are one block at the top of the script, and `tests/live.sh strength` checks them against the installed CLIs; `tests/check.sh` reads them from the script, so moving a pin is a one-line change. An explicit `REVIEWER_MODEL` or `REVIEWER_EFFORT` beats a pin. A model the account can't use fails the launch, so the review ends as "the reviewer wrote nothing"; set `REVIEWER_MODEL` then. Under `max` the Claude reviewer's budget cap rises from $5 to $20, since a max-effort review of a large diff on Fable can pass $5; a one-word launch at max effort cost about $0.07, against under a cent at the default. The deadline doesn't change. To run every review at maximum strength, set the variable where the builder's commands get their environment: `"env": {"REVIEWER_STRENGTH": "max"}` in `~/.claude/settings.json` for Claude Code, and `REVIEWER_STRENGTH = "max"` under `[shell_environment_policy.set]` in `~/.codex/config.toml` for Codex.
- `REVIEWER_TIMEOUT`, 480 seconds by default, is the reviewer's deadline. The script then stops the reviewer's whole process group, resumes a Codex reviewer once at `medium` effort for its findings so far, and stays within the builder's 10-minute command limit.
- `--schema <file>` makes the reviewer reply with JSON that matches the schema: `--json-schema` for Claude, `--output-schema` for Codex. Every run leaves a record beside its output: the harness, the strength, the model and effort asked for, the seconds it took, whether the deadline fired, and its cost or token counts.

## How Gemini is run

`skills/ask-gemini/scripts/ask.sh` runs Gemini with `agy -p` on the user's Google AI Pro plan, whichever agent builds. It writes Gemini's answer only when the run succeeded and Gemini opened every file it was given.

- Gemini works in a throwaway folder under `/tmp` that holds copies of the files and nothing else. On APFS the copies are clones, so a long video costs nothing to copy.
- The session's `--settings` deny every file write, command, URL fetch and MCP call, and every read under `/Users`, `/Volumes` and the home folder. They also pin the default agent mode and the `request-review` permission, in which headless `agy` refuses anything it would have to ask about, such as a read outside its folder. Such a refusal ends the turn without an answer. Web search stays open.
- The mode needs its own pin. Since `agy` 1.5.7 a headless run starts in auto mode unless `agentMode` is set, and since 1.5.14 auto mode reads files outside the workspace without asking. In a test on 1.6.1 without the pin, Gemini quoted `/etc/shells` and a file in another folder under `/tmp`. With `agentMode` set to the empty string, which is the default mode, both reads were refused.
- Even in the default mode `agy` reads its temporary folder, `$TMPDIR`, without asking. `ask.sh` runs it with `TMPDIR` set to the throwaway folder, and in the same test a read in the user's own temporary folder was then refused like any other.
- In a test on `agy` 1.4.12, the deny rules held with `toolPermission` set to `always-proceed`, but that setting let a read outside the folder through. Whether a session setting beats the global file is untested, so `ask.sh` won't run while `~/.gemini/antigravity-cli/settings.json` says `always-proceed` or sets `agentMode` to `auto`. With that key removed, `agy` still starts the user's own sessions in auto mode.
- The stream shows every file Gemini opened, with its path, and a file it didn't open fails the run.
- `GEMINI_TIMEOUT`, 480 seconds by default, is the deadline. `agy`'s own `--print-timeout` ends 30 seconds sooner, so a slow answer comes back marked as cut off. Each run leaves a record beside its answer: the model, seconds, status, tokens and conversation.
- The models are two pins at the top of `ask.sh`, one for each job, and both are `gemini-4-carbon-medium`. Carbon is the replacement Google names for Gemini 4 Argon, which it retired in December 2026. `GEMINI_MODEL` overrides the pins with any model that `agy models` lists. In one test, a minute of video with sound took about 8,000 input tokens.
- `--review` is the fallback-review job of the Degrade honestly ladder: a review skill composes the brief — what is under review and its own rubric — and passes the files under review, screenshots included, since Gemini reads images. Same walls, same record and logging. It runs without asking: the user settled in December 2026 that work files may go to the major model vendors' clouds.
- Second opinions ran at high effort on Argon, but Carbon at high effort doesn't fit the deadline. Given a four-line brief on `agy` 1.6.1, it made eleven web searches and hadn't answered when `agy`'s limit cut it off after seven and a half minutes. At medium effort it answered the same brief in two minutes, with three searches, and so did Neon at high effort.
- Gemini reads video at about one frame a second. On `agy` 1.4.12 no setting changed that. On 1.6.1 the model itself passes a frame rate and a time range to its file reader: in the tests it read each clip at one frame a second, and in some runs went over the clip or a part of it again at five or ten.
- The skill doesn't rely on those higher rates yet, and the media prompt still tells Gemini that it sees one frame a second. A prompt that mentioned higher rates was tried on 1.6.1. Of its three runs on a 12-second clip, one took 73 seconds over seven reads, and one asked for a range that starts at the clip's end, which Google rejects as empty media, so the run ended in an error. With the prompt as it is, three runs of three answered within 20 seconds.
- For a fast moment, the skill cuts a few seconds and slows them down with ffmpeg, so that Gemini sees more frames for each real second. In a test on 1.4.12 with two 0.3-second flashes, Argon could place each only within two seconds at normal speed, and within a quarter of a second once the part was slowed four times.
- From Codex, `ask.sh` runs inside the `workspace-write` sandbox when that sandbox has network access, and outside it otherwise. The sign-in in the keychain works from inside.
- `agy` updates itself whenever it runs, even for `--version`, so its version moves on its own, and so does the list of models it offers. `tests/live.sh gemini` checks the behaviour above against whatever version is installed: that `agy models` lists the pinned models, that each job answers on its pinned model before the deadline, and that Gemini tried each wall and was refused, which a run that never starts can't show.

## The review log

`review-loop` appends one line per round to `~/.local/state/agentic-skills-library/review-loop.jsonl`, which outlives the workspace: the repository and branch, the strength, model and effort the reviewer ran at, how many findings were reported, refuted, accepted, rejected and disputed, how many lay in lines the previous fixes changed, the size of the work, the round's time and cost, and how the loop ended. For example:

```bash
log=~/.local/state/agentic-skills-library/review-loop.jsonl
jq -s 'map(select(.exit)) | group_by(.exit) | map({exit: .[0].exit, loops: length})' "$log"   # how loops end
jq -s '{reported: (map(.reported) | add), refuted: (map(.refuted) | add), accepted: (map(.accepted) | add)}' "$log"
jq -s 'map(select(.round > 1)) | {later_findings: (map(.reported) | add), in_previous_fix: (map(.in_previous_fix // 0) | add)}' "$log"
jq -s 'group_by(.strength) | map({strength: .[0].strength, rounds: length, reported: (map(.reported) | add), accepted: (map(.accepted) | add)})' "$log"   # by strength
```

`ask-gemini` keeps a log of its own beside it, `ask-gemini.jsonl`, with one line per job: the job, whether Gemini ran headless or in Google's app, whether it found something the builder had missed, and how many of its claims had to be corrected. After a month, that shows whether Gemini earns its place:

```bash
jq -s 'group_by(.job) | map({job: .[0].job, uses: length, added: (map(select(.added)) | length),
  corrections: (map(.corrections) | add)})' ~/.local/state/agentic-skills-library/ask-gemini.jsonl
```

## Research

`research/` holds the periodic research cycles that compare these skills with what comparable tools, standards and studies do, and the implementation plans derived from them. [research/README.md](research/README.md) describes the layout and how to run a cycle. The latest report is [2026-10-07 cross-agent review landscape](research/2026-10-07-cross-agent-review-landscape/report.md); the status boxes in its plan show what is done.

## Adding a skill

Add a folder under `skills/` with a `SKILL.md` that starts with `name` and `description` front matter. Put its scripts in `scripts/` and name them as `${CLAUDE_SKILL_DIR}/scripts/<name>`, after the line the other skills use to tell Codex what that stands for; a script another skill already has is a symlink to it. Run `tests/check.sh` and `tests/validate.sh`, and reinstall.

## License

[MIT](LICENSE).
