# Implementation plan: review where the second harness can't run

Derived straight from [brief.md](brief.md), not from a report: on 25 December 2026 the user folded the cycle into a build — "add this feature", then "add fallbacks and prioritize cross-harness reviews like claude codex and gemini for starters" — so the brief's open questions were settled by decision, by built checks, or parked in [the manual checklist](../../claude-ai/project-review/CHECKLIST.md). Built on the Mac Studio with Claude Code 2.1.358 and Codex CLI 0.180.0-alpha.5.1; the brief was written on the MacBook against Codex 0.166.0. The plan review ran through `review-plan` with Codex as reviewer; its five findings shaped the decisions below.

Status boxes: `[ ]` open, `[x]` done, `[-]` dropped, with the reason next to it.

## Decisions

| Question | Decision |
|---|---|
| Ladder order (user, 25 Dec) | Cross-family first and as long as possible: the other CLI, then Gemini through a new `ask.sh --review` job; only then the builder's own CLI on another model, then on its own model. Fallbacks go into every review skill, not only the new one. |
| Per-run consent (user, 25 Dec, after the build) | None for files going to OpenAI, Anthropic or Google — "we're always using cloud LLMs". The Gemini rung runs without asking; ask-gemini's other jobs stay offer-first as a judgment about the job, not the data. |
| Degradation order (user, 25 Dec, after the build) | Every review starts cross-harness on the most powerful model at the highest available effort — the skills put `REVIEWER_STRENGTH=max` on every launch — and gives ground effort-first, then model, then harness. Family ranking today: Claude, then Codex, then Gemini; it lives in the README's ladder paragraph and reviewer.sh's strength pins, and a cycle re-checks it. Gemini's "highest available" effort is the highest that fits its deadline — medium on Carbon, measured. |
| Codex max pin (user, 25 Dec, after the build) | Moved to `gpt-6.3-astra`, the catalog's most capable; `gpt-6-astra` had fallen to previous-generation. Effort stays `max`, the deepest reasoning level that fits the deadline: `ultra` delegates and `persistent` works to a 24-hour budget, so either would start only to be stopped at eight minutes — `REVIEWER_EFFORT=persistent` overrides when a review really should run that way. Checked on Codex 0.180.0-alpha.5.1; tests/check.sh now reads the pins from reviewer.sh, so the next move is one line. |
| Gemini plumbing | A third `ask.sh` job, `--review`, with its own prompt and model pin — the second-opinion prompt is decision-framed and would contradict a must-fix review brief. Logged like every job; `--added`/`--corrections` tell after a month whether the rung earns its place. |
| The loop | `review-loop` falls back to the own-CLI rungs only: `ask.sh` returns no findings its schemas can parse. Revisit if `agy` gains schema output. |
| Rung labels (Codex finding 2) | Fallback launches always set `REVIEWER_MODEL` explicitly, so the label can't lie; left unset, the runner inherits the user's configured model. |
| Fresh thread on claude.ai (finding 1) | `project-review` stops in a used thread and asks for a fresh one. No labelled continue: a used thread would be rung 4, which is never presented as a review. |
| Knowledge files (finding 3) | `project-review` reads each knowledge file's contents, not the list, and names any file it couldn't read in full. |
| Independence testing (finding 4) | The checklist carries two probes: a conversation-only marker that must not surface in a fresh thread, and two planted contradictions that must be found. Independence counts as unverified until the marker probe passes. |
| Stamp (finding 5) | A content hash of `rubric.md`, not a commit: deterministic from a dirty tree, so `--zip`, the checks and the end-of-work commit can run in any order. Deviation from the brief's "stamps the commit", recorded here. |
| Q1 bare `.md` upload | Unknown until tried by hand; the ZIP works either way. Checklist. |
| Q5 Codex hosted mirror | Dropped for now: the incident and the user's use are on claude.ai. Revisit if it recurs on Codex's hosted side. |
| Q6 "review loop" in B's description | Yes — the incident's phrasing must find the skill; the body says plainly it is one audited round, not a loop. |
| The bridge | Still rejected, as the brief says; the revisit trigger stands (first-party remote skill execution or claude.ai-to-local messaging). |

## Items

### 1 The ladder, stated and wired `[x]`
README's "Degrade honestly" paragraph; fallback rungs in `review-plan`, `review-design`, `review-loop` (own-CLI rungs only there), each starting its user-visible output with the rung line when below rung 1.

### 2 `ask.sh --review` `[x]`
`skills/ask-gemini/review-prompt.md`, the `review_model` pin, the job case, `log.sh` accepting `--job review`, SKILL.md's "A fallback review" section. Checked by `tests/check.sh` against the stub `agy` and by `tests/live.sh gemini` against the real one.

### 3 `review-instructions` `[x]`
The fourth review target: `SKILL.md`, `rubric.md` (the single source), the generated `reviewer-prompt.md`, the shared-runner symlink. One round, read-only, user judges. In the instruction block as the new step 4.

### 4 `project-review` `[x]`
`claude-ai/project-review/SKILL.md` (generated rubric block, hash stamp, surface check that defers to the library inside Claude Code, fresh-thread rule, refutation pass, report order from the brief's acceptance), `CHECKLIST.md`, gitignored zip.

### 5 One rubric, one build `[x]`
`./install.sh --zip` splices and stamps both generated files and builds the zip reproducibly; `--check` fails on drift and notes a missing or stale zip. Covered in `tests/check.sh` byte-for-byte, twice-built.

### 6 Docs and bookkeeping `[x]`
README (ladder, table row, eight skills, Status paragraph, Install paragraph, `--review` bullet), `AGENTS.md` (checks and the rubric convention), `instructions/how-to-work-on-a-task.md` (step 4, renumbered), `research/README.md` (cycle row).

### 7 Tests `[x]`
`tests/check.sh`: spliced blocks equal the rubric, stamp equals the hash, zip reproducible and matching the folder, platform limits on B's front matter, the fake-home flow with `--zip`, the `--review` stub run, `log.sh --job review`. `tests/validate.sh`: also validates `claude-ai/`. `tests/live.sh`: new `instructions` section (planted contradiction and dead path, both CLIs), and the `gemini` section checks the `--review` pin.

### 8 Hands-on claude.ai verification `[ ]`
The checklist, on the MacBook: upload flow and plan gating (Q1), the two thread-independence probes (Q2), down-sync and no shadowing (Q3). Until the marker probe passes, thread independence is unverified and `project-review`'s rung 3 claim rests on the platform's word.

### 9 Roll out to both Macs `[ ]`
After merge, on each machine: `git pull`, `./install.sh`, `./install.sh --zip`, and on whichever claude.ai account is used, the upload. The MacBook's uncommitted copy of the brief is superseded by this folder's.

## Postscript, 28 December 2026

The bridge's revisit trigger fired: a claude.ai project thread's own tools listed the user's MacBook and could start a Claude Code session on it, which makes the plumbing first-party. Item 8's open probes caught nothing because they were never run; the upload audited at rung 3 with the Mac linked. The new cycle, [2026-12-28 rung 1 from claude projects](../2026-12-28-rung-1-from-claude-projects/brief.md), reworks the upload and also supersedes two decisions above: the "Ladder order" and "Degradation order" rows describe 25 December, and since 28 December the same-family rungs — the builder's own CLI on another model, and its own model — run only when the user has allowed a same-family review.
