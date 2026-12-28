# Implementation plan: rung 1 from claude.ai projects

Derived from [brief.md](brief.md) — the post-mortem written on 28 December 2026 inside the claude.ai project that made the mistake — and from the user's direction of the same day, given with the brief: "projects in my claude still refuse to use the cross-family review", and "make the same-family reviews off unless specifically allowed, we do only cross-family reviews by default". Built on 28 December 2026 with Claude Code as the builder and Codex CLI 0.180.0-alpha.5.1 as the reviewer. The brief's own suggested replacement for the upload is beside it, [project-review.SKILL.candidate.md](project-review.SKILL.candidate.md), kept as received; what shipped is that candidate adapted to the same-family decision below.

Status boxes: `[ ]` open, `[x]` done, `[-]` dropped, with the reason next to it.

## Decisions

| Question | Decision |
|---|---|
| Phase 1 alone (user, 28 Dec) | The upload ships as the candidate, adapted. Phase 2 — `review-bundle.sh`, a refuter prompt worded for instruction text, the brief spliced like the rubric — is parked as a follow-up cycle, together with the brief's open questions 1 (transport), 4 and 5 (the stripping rule and what it hides), 7 (route 1 in place or a separate session) and 9 (other bundle targets). |
| Same-family off by default (user, 28 Dec: "we do only cross-family reviews by default") | Every ladder walks itself through rung 1 only — the other CLI at max, then medium, then its configured model, then Gemini where the skill has that rung. Rungs 2 and 3 run only when the user has allowed a same-family review: in the task's words, in an answer to the skill's offer, or in a standing instruction; no environment variable, so nothing can re-enable it silently. A gated review's rung line names the leave. Without a cross-family reviewer and without leave, the skill reports that no review ran: `review-plan` and `review-design` show the work unreviewed, `review-instructions` stops, `review-loop` ends without a commit, and the upload asks before any rung 3 audit. One fixed phrase — "only when the user has allowed a same-family review" — sits in all five files so `tests/check.sh` can hold it there. |
| Q6, rung 2 on claude.ai | Settled by the gate: a fresh thread on another Claude model is same-family, so it is off by default like every rung 2; the upload's ladder goes from rung 1 to the ask. |
| Q10, dated tool names | Kept as the candidate has them: the tool names carry their date, and the session is told to go by what a tool does, not its name. |
| Root cause 5, the reviewer misread | One line in the upload: the model and effort the user named when starting a thread set what the thread runs on, not who reviews. |
| Q2, Q3 (waiting, approval behaviour), Q8 (the strength pin) | Open. The checklist's new probes answer the first two; the pin re-check belongs to the next `tests/live.sh strength` run. |

## Items

### 1 The upload reaches rung 1 `[x]`
`claude-ai/project-review/SKILL.md` replaced by the adapted candidate: routes by the session's tools, the stripped bundle and fixed brief, honest step-downs that ask before rung 3, three last-line shapes, the four platform-claim sentences and the fixed last line gone. Rubric block and stamp unchanged (`rubric.md` untouched).

### 2 The same-family gate in the library `[x]`
`skills/review-plan`, `review-design`, `review-instructions`: the own-CLI rungs behind the gate, and the "nothing ran" line now offers the step for the user to allow. `skills/review-loop`: the own-CLI retries behind the gate; the loop asks nothing mid-run, so without standing leave it ends at "Finish", no commit, and the summary says so. `ask-gemini` unchanged: Gemini is cross-family and stays automatic.

### 3 Docs `[x]`
README ("Degrade honestly" gains the gate, the stale claude.ai sentence replaced, a Status paragraph for 28 December), `CHECKLIST.md` ("Reaching the user's computer" probes; the down-sync box reworded), this folder, the postscript in the 2026-12-25 plan, the cycle row in `research/README.md`, `AGENTS.md`'s checks sentence.

### 4 Tests `[x]`
`tests/check.sh`: the four platform-claim sentences and the old fixed last line must be absent from the upload; the route section, the bundle's end marker and the three last-line shapes present; the gate phrase present in the upload and all four review skills. `tests/validate.sh` re-run for the upload's new front matter.

### 5 Hands-on verification `[ ]`
Walk `CHECKLIST.md`, the new section included, in a throwaway project before the upload is used in a real one. Items 8 (the original checklist) and this one are the same debt: no probe has yet passed against live claude.ai.

### 6 Rollout `[ ]`
After merge, on each Mac: `git pull`, `./install.sh`, `./install.sh --zip`, and the re-upload at claude.ai/customize/plugins. The Mac that wrote the brief holds an uncommitted `CHECKLIST.md` edit that will conflict on pull. Until the re-upload, every project that uses the old upload keeps the trap of the brief's "Outside the library" note.

### 7 Phase 2, the bundle entry point `[ ]`
Parked for its own cycle, shaped by what item 5 learns: `skills/review-instructions/scripts/review-bundle.sh <folder>`, a refuter prompt for instruction text, a refute step in `review-instructions`'s repository mode too, and the upload's brief shrunk to "save the parts, run the script, send back report.md" and spliced by `./install.sh --zip` with the same byte-for-byte check as the rubric.
