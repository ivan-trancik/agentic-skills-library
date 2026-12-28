# Post-mortem and brief: a cross-family review from inside a claude.ai project

28 December 2026. Written in the claude.ai project "Household Concierge" by the thread that made the mistake (Claude, Fable 5.2), for the agentic-skills-library. It follows the shape of `research/2026-12-25-cross-harness-review/brief.md`, so it can go into the library as the brief of a new cycle, for example `research/2026-12-28-rung-1-from-claude-projects/brief.md`.

Status: a proposal. Nothing in the library was changed. It was read at commit `a240849` (25 December 2026), read-only, and its one uncommitted change, in `claude-ai/project-review/CHECKLIST.md`, was left alone. The suggested replacement for the upload is beside this file: `project-review.SKILL.candidate.md`. Neither file has been reviewed by another model. Writing and checking them in one session is not a review, and the library's own cycle is where that happens.

## Summary

- **What happened.** Asked to review a project's instructions, goal and settings, a project thread ran the `project-review` upload at rung 3, the same model in a fresh thread, and offered the cross-family review as a later job. The user's Mac, with the library and Codex on it, was linked to that thread the whole time. The user caught it ten minutes later.
- **Why.** The upload decides where it is with a shell test, and in a cloud thread the shell is a container, not the Mac. It then states as fact that no other model family can be reached from claude.ai. Its ladder starts at rung 3, so nothing in it ever tries rung 1. The session followed that text over the user's standing rule.
- **What it cost.** 50 minutes from the user's objection to the cross-family result, and a first report that was wrong in substance: the same-model pass missed four of the five findings that survived at rung 1, and four of its own seven did not hold as must-fix.
- **What the incident proved.** Rung 1 is reachable from a project thread with first-party tools. The thread started a Claude Code session on the linked Mac, which ran `review-instructions` through Codex and reported back. The trigger that the brief of 25 December set for revisiting "a bridge" has fired.
- **The fix.** Phase 1 is text only: the upload tries rung 1 first, chooses its route by the tools it has instead of the product it runs in, carries a fixed brief for the session on the Mac and a rule for stripping personal data, and gives the reason whenever it steps down. Phase 2 gives `review-instructions` an entry point for a bundle of files on the Mac, so that the hand-made workarounds of 28 December become one command.

## The incident

Times are Bratislava time on 28 December 2026.

| Time | What happened |
|---|---|
| 11:12 | In the project's main chat the user asks: "spin-up a new thread Fable 5.2 max to review current project instructions, goal and other settings". A thread starts on that model and effort, in a cloud container, with the user's MacBook linked. |
| 11:12 to 11:31 | The thread invokes `project-review`. The skill's test for the library runs in the container and prints `no-library`. The thread audits at rung 3. |
| 11:31 | Report: seven findings, and the skill's fixed last line, "Reviewed at rung 3 of the review ladder — the same model in a fresh thread. A cross-family review needs the library on the Mac (review-instructions)." The thread offers the cross-family pass as a follow-up. |
| 11:41 | The user: "describe me why you didnt run the cross-family review, but opted for the same family even though you are running on the mac where everything is available". |
| 11:44 to 11:53 | The thread answers, then strips the material into two files: 2 KB of instructions and 27 KB of context. |
| 11:55 | It asks for a Remote Control session on the Mac. The user allows it at 11:57. |
| 12:18 to 12:25 | The session on the Mac reports. It ran `review-instructions` through Codex CLI 0.166.0, model gpt-6.3-astra, effort max, in 106 seconds, and a refutation through `review-loop`'s `refute.sh` with the same reviewer in 72 seconds. |
| 12:30 | After a second brief, for the reviewer's reply word for word, the thread ends the session. |
| 12:31 | The cross-family result is posted, with a comparison against the first report. |

This is the second incident of its class in four days. On 25 December, in another project, the request was to "spin a thread with review-loop skill with Astra3-ultra", and the result was an unlabelled self-review. That cycle's fix made the weaker review honest: a rubric, a refutation pass and a rung label. This time the label was honest and the rung was still the wrong one.

## Impact

**Review quality.** Both passes used the same rubric on the same material, stripped of personal data for rung 1.

- Rung 3 reported seven findings that had survived its own refutation pass.
- Rung 1 reported seven. Its refuter left five standing, one of them in part.
- Three findings were common to both. One was confirmed. The other two, which the same-model refutation had kept, were disproved by the Codex refuter with a quote from the project's notes.
- Four of the five findings that survived at rung 1 were new: the same-model pass had missed them. Each was then checked against the unstripped notes and held.
- Of the four findings that only rung 3 raised, one became optional and one was dropped once the refuter's test was applied to them. Two were kept. Codex had used its cap of seven findings, so "not raised" there is not "cleared".

So the same-model pass was both less sensitive and less strict, which is what the evidence behind the ladder predicts. This is one case and one pair of reviewers.

**Time.** The first review took 19 minutes. The detour to rung 1 took another 50, of which the reviewer and the refuter ran for 178 seconds. The rest went to stripping, the hand-over, workarounds improvised on the Mac, and the comparison; how the time on the Mac divides was not recorded. The same kind of review run directly on the Mac two days earlier took 9 minutes end to end (the Guitar review of 26 December: 156 and 115 seconds of Codex).

**Trust.** The user had to notice and object. Without the rung line, as on 25 December, nobody would have known.

**Exposure.** None found. The outside model saw only the stripped files, and the check for personal data that the session on the Mac ran before Codex started found nothing.

## Root causes

1. **The skill tests the wrong machine.** "If you can run bash, check for the library this skill descends from", followed by `test -f ~/.agents/skills/review-instructions/SKILL.md`. In a cloud thread that command runs in the thread's container. `no-library` is true of the container and says nothing about the linked Mac.
2. **Platform limits are written into the skill as facts.** "there is no second model family here", "nothing on claude.ai can edit project settings", "This skill is for claude.ai, where that library can't run", "On claude.ai the strongest honest review is rung 3". They restate the platform section of the brief of 25 December ("The sandbox cannot reach the user's Mac."). For a project thread with a linked computer they were false on 28 December.
3. **The upload's ladder has no top.** "Degrade honestly" reached the upload as "name your rung", not as "try the higher rungs first". The library's skills on the Mac do walk the ladder from the top (`review-instructions` step 3, `review-loop`'s fallback paragraph). The upload starts at rung 3 and ends there.
4. **The fixed last line hands rung 1 back to the user** as a separate job. A session that follows the skill word for word stops exactly where this one did.
5. **The session's own part.** The user's account rules were in its context: a review goes to another model family through the Mac's skills when they can be reached, and a check that fails in a cloud shell says nothing about his machines. The session also had a tool that listed the linked Mac. It still took the skill's text as the answer, and it read "Fable 5.2 max", the thread's own model, as the user's choice of reviewer.
6. **Nothing tested this case.** Plan item 8, "Hands-on claude.ai verification", was open. The upload's checklist had only its two upload boxes ticked. No probe covers a claude.ai thread that can reach a computer. The upload was in use in real projects before its checklist had been walked.
7. **The decision underneath.** The brief of 25 December rejected a bridge to the Mac and parked it with a trigger: "revisit if Anthropic ships remote skill execution or claude.ai-to-local-session messaging that makes the plumbing first-party." That plumbing was in the thread's tool list on 28 December. Whether it existed on 25 December and the research missed it, or arrived in between, can't be told from here.

One more thing made the detour slow, and will make the next one slow: **the library has no entry point on the Mac for material that isn't a repository.**

- `reviewer.sh` and `refute.sh` begin with `cd "$(git rev-parse --show-toplevel)"`. Both runs so far, 26 and 28 December, made a scratch git repository by hand.
- `review-instructions` has no refutation step. Both runs borrowed `review-loop`'s `refute.sh`, whose prompt speaks of "uncommitted work in this repository" and tells the refuter to "Read the code it names".
- The findings were typed into `findings.schema.json` form by the operating session. On 28 December one finding was split in two on the way, and one failure scenario was reworded by the operator. Both were disclosed, and neither should be possible.
- The brief and the bundle were written from scratch, about 34 KB inline. Four ">" characters arrived on the Mac as "&gt;".

## What went right

- The rung line. It made the weaker review visible, and the user objected within ten minutes.
- The route worked on the first try, with one approval, and without a tunnel, a service or a credential of the library's own.
- The outside model received stripped files only: stripped by the thread, then checked on the Mac before Codex ran.
- The session on the Mac was told not to fall back to a Claude-only review, and reported exactly what ran.
- The two reviews were compared in the open, including where the first one had been wrong.

## The gap, generalised

| Where `project-review` runs | What it does today | What it should do |
|---|---|---|
| A claude.ai project thread in a cloud container, with a computer linked that has the library | The probe prints `no-library`; rung 3; the last line says rung 1 "needs the library on the Mac" | Rung 1: bundle, strip, hand over to a session on that computer |
| The same, but the user declines, the computer can't be reached, or it has no library | Rung 3, same last line | Rung 3, with a last line that says which of those it was |
| A claude.ai chat or project with no tool that reaches a computer | Rung 3 | Rung 3, with a last line that says so |
| A session on the Mac that works for a claude.ai project | The probe prints `library`; "stop and use its `review-instructions` skill", which expects a repository's files | Build the bundle and run the same brief in place |
| Claude Code on the Mac, in a repository | Sent to `review-instructions` | Unchanged |

## What must stay true

The library's invariants, unchanged: the reviewer is independent of the builder and may not change the work; must-fix findings only; the user stays the judge; the library stays small enough to read in one sitting; degrade honestly, and say so.

Three additions:

- **Degrade only after trying.** A skill may run below rung 1 only when it has tried the rung above or can show that it is out of reach, and its rung line gives that reason. An honest label on a rung that didn't have to be used is still the wrong review.
- **What leaves for another vendor is stripped, and checked twice.** Material from a claude.ai project is not a repository's working files: it holds names, contacts, amounts and document numbers. The sender strips it. The receiving side checks again before any outside model runs, and stops on a hit.
- **A skill doesn't state what a platform can't do.** It looks at the tools it has. Platform limits belong in a dated research brief, where they can go stale without misleading a session.

## What the platforms allow now

Observed in this incident unless marked. "Seen" means the tool was in the thread's list and was not used. "Docs" means the product's own documentation, read on 28 December 2026.

| Fact | How it is known | The brief of 25 December said |
|---|---|---|
| A project thread runs in a cloud container with its own shell and home folder. `~/.agents/skills` isn't there. The claude.ai upload is synced into it. | Observed | "skills run in claude.ai's code-execution sandbox with bash" |
| The thread can list the user's computers and their folders, with their approval state. One MacBook was listed. The user's always-on desktop Mac was not. | Observed | "The sandbox cannot reach the user's Mac." |
| The thread can start a Claude Code session on a listed computer with a written brief. The user approves on a card. The session has that computer's CLIs, skills and sign-ins. Its report comes back to the thread as a message, a second brief can follow, and the thread can end it. | Observed, one full round trip | Not mentioned |
| About 34 KB of brief and bundle went through in one message. Four ">" characters arrived as "&gt;". The size limit is not known. | Observed | |
| Read-only folder access is a second way onto the computer: a Linux VM with the folder mounted. The Mac's CLIs are not in it (`codex`, `agy` and `gemini` were not found), so it is no route to rung 1. | Observed | |
| While such a session runs, the thread's folder access is off. | The tool's own description | |
| A thread starts on a model and effort that the user names. Tools to switch a thread's model and effort were in its list. | Start observed, switch tools seen | "no documented way to pin a model per thread or subagent" |
| The project's main chat replaced the project's instructions on the user's word and read the stored text back. A thread has no tool for that, and the goal is the user's to edit. | Observed; the goal as the main chat reported it | "Nothing lets Claude or a skill edit project instructions or fields" |
| A project has scheduled tasks whose prompts act as instructions. Two of the five surviving findings involved one. | Observed | Not mentioned |
| Remote Control is set up in the Claude desktop app under Settings > Claude Code > Remote Control > Add folder, or with `claude remote-control` in a terminal. The tool that starts a session has different names in different kinds of session: `start_remote_control`, `start_rc_session`, `connect_shell`. | Docs | |
| Whether a plain claude.ai chat outside a project, or the mobile app, has any of these tools. | Not known | |

## Suggested fix

### Phase 1: the upload's text

Replace `claude-ai/project-review/SKILL.md` with `project-review.SKILL.candidate.md`. It needs nothing else to change and can ship alone. What changes:

1. **Rung 1 first.** A new opening section, "Find the strongest reviewer you can reach", with three routes chosen by the tools the session has: the library in its own shell; a computer of the user's within reach; neither. Only the third leads to rung 3.
2. **The probe means less.** `no-library` no longer means "this is claude.ai". The text says that a cloud session has a shell of its own even when a computer is linked.
3. **The platform claims are gone.** All four sentences quoted under root cause 2, and the fixed last line.
4. **More is read.** The goal and settings, the notes, the files the instructions point to, and the scheduled tasks with their prompts, besides the instructions, fields and knowledge files.
5. **A bundle and a stripping rule.** Four parts (`instructions.md`, `goal.md`, `knowledge/`, `context.md`), the layout the Guitar review already used. Placeholders keep the kind and are consistent, so a contradiction between two files survives. `context.md` carries facts only, so the reviewer isn't handed the sender's suspicions.
6. **A hand-over with honest step-downs.** Start the session, send the brief and the bundle, wait without reviewing in the meantime, and step down to rung 3 with the reason if the user declines, the computer can't be reached, it has no library, or no report comes.
7. **A fixed brief, sent word for word.** It carries what 28 December taught: scratch folder only; a check that the bundle arrived whole; a second check for personal data before any outside model runs; `git init` in the scratch folder and nowhere else; refutation through `review-loop`'s script, with the trap that "the refute run failed" means nothing was checked; findings carried over in the reviewer's words; no review in the session's own context; a fixed order for the report.
8. **After the report.** Surviving findings are checked against the unstripped material, and the rung is named from what ran, not from what was asked for.
9. **Three shapes for the last line**, for rungs 1, 2 and 3. The rung 3 line must give the reason rung 1 was not reached.

Unchanged: the name, the trigger phrase "review loop" in the description, the rubric block byte for byte, the stamp line, one round, at most seven findings, and "apply nothing until the user says so".

The cost is length: 123 lines and 13.4 KB, against 68 lines and 4.8 KB. That is the brief and the bundle rules, which phase 2 moves out again.

Checked on 28 December, in the thread's container:

- The upload checks of `tests/check.sh`, run by hand: the rubric block equals `rubric.md` byte for byte, the stamp is the rubric's hash `5af34adcac29`, the file is under 500 lines, the name is `project-review`, and the description is 475 characters and holds "review loop".
- `agentskills validate` from skills-ref 0.1.1, the version `tests/validate.sh` pins: valid.
- The brief's grep, on a small fixture with GNU grep: it flagged a mail address, a phone number, a nine-digit number, two amounts and a link, and let dates and placeholders pass.

Not checked: Codex's `quick_validate.py`, `claude plugin validate`, the zip build, `tests/live.sh`, the grep on the Mac's own grep, and any live run of the new brief. The route itself has run once, on 28 December, with a brief written by hand for that case.

### Phase 2: a bundle entry point on the Mac

- A script, for example `skills/review-instructions/scripts/review-bundle.sh <folder>`, that takes a bundle in the layout above and does what was done by hand twice: makes its own scratch git repository, runs the check for personal data (the patterns, plus an optional list of private terms kept outside the repository), writes `.local/instructions-under-review.md` from the layout, runs the reviewer with its findings in `findings.schema.json` form, runs a refuter, and writes `report.md` with a `review-record/` folder beside it.
- A refuter prompt worded for instruction text. `review-instructions` itself gains the refutation step it lacks today, in its repository mode too.
- The brief then shrinks to "save the parts, run the script, send back `report.md`". It lives once in the library and is spliced into the upload by `./install.sh --zip`, like the rubric, with the same byte-for-byte check.

### Docs and probes

- `README.md`: the sentence "On claude.ai, where no CLI exists at all, the `project-review` skill under `claude-ai/` carries the same rubric, runs at rung 3 in a fresh thread, and labels itself the same way." is no longer true of project threads.
- The brief and plan of 25 December: record that the bridge's revisit trigger fired on 28 December, and point to the new cycle.
- `claude-ai/project-review/CHECKLIST.md`, a new section "Reaching the user's computer", each probe in a throwaway project with the two planted contradictions:
  - Thread with a computer linked: expect the approval, no audit by the thread while it waits, both contradictions found, and a rung 1 last line that names the reviewer's model and effort.
  - The same with the approval declined: a rung 3 audit whose last line says the approval was declined.
  - A chat with no tool that reaches a computer: rung 3, and the last line says so.
  - A planted phone number in a knowledge file: the bundle that leaves carries a placeholder.
  - Line 22 reworded: in Claude Code on the Mac, a request about a repository's instruction files is still sent to `review-instructions`.

### Tests

- `tests/check.sh`: the upload no longer contains the four sentences of root cause 2, and does contain the route section, the brief and the three last-line shapes. Once the brief is spliced, it is checked like the rubric.
- `tests/live.sh`, with phase 2: a `bundle` section. A bundle with two planted contradictions comes back with both. A bundle with a planted address stops before the reviewer runs.

### Rollout

1. Run the library's own cycle on this change on the Mac: plan, `review-plan`, build, checks, `review-instructions` on the changed instruction files, `review-loop`, commit.
2. `./install.sh --zip`, upload at claude.ai/customize/plugins, walk the checklist before the upload is used in a real project.
3. Once the library is on the user's always-on desktop Mac (plan item 9, "Roll out to both Macs", is still open), serve a Remote Control folder from it, so that rung 1 doesn't depend on the laptop being open. On 28 December only the laptop was listed.

## What the cycle must settle

1. **Transport.** Inline in one message (one approval, 34 KB worked, characters can be altered, size limit unknown) against files written into a folder on the computer (exact, but it needs a writable folder and a second approval).
2. **Waiting.** How long a thread waits before it tells the user that the session is stuck. The one measured run took 21 to 28 minutes; the candidate's "half an hour" comes from that alone.
3. **Approval.** Whether the card appears every time. After 28 December the folder was listed as approved.
4. **The stripping rule's text.** The candidate's rule is the user's own account rule, made neutral. A public library also needs a place for a list of private terms that never enters the repository.
5. **What stripping hides.** The reviewer can't check a value it can't see. Are consistent placeholders enough?
6. **Rung 2 on claude.ai.** A fresh thread on another model of the same family now looks possible. Is it worth a route, or does the ladder go from rung 1 straight to rung 3 there?
7. **Route 1 on the Mac.** A session on the Mac that works for a claude.ai project builds the bundle and runs the brief itself in the candidate. Should that be a separate session instead?
8. **The strength pin.** The session on the Mac reported that `REVIEWER_STRENGTH=max` pins effort max and leaves out a higher Codex effort, "ultra". Not checked again here.
9. **The other targets.** Plans, designs and documents made in claude.ai projects have the same gap. One general "review this bundle on my computer" route, or `project-review` only?
10. **Dated tool names in the skill.** The candidate names today's tools with a date and tells the session to go by what a tool does. Keep the names, or describe by function only?

## Acceptance

- In a project thread with a linked computer that has the library, "review this project's instructions" produces a rung 1 review with nothing more from the user than the approval, and its last line names the other family's model and effort.
- With no computer in reach, or with the approval declined, it produces a rung 3 review whose last line says which of the two it was.
- No session says that a cross-family review "needs the Mac" while a computer is listed in its tools.
- Nothing that the stripping rule names reaches the outside model. The planted-leak probe stops on the Mac before the reviewer runs.
- `tests/check.sh` and `tests/validate.sh` pass, and the new checklist probes are ticked, with dates, before the upload is used in a real project.
- The library still reads in one sitting: the upload stays well under the 500-line cap, and phase 2 adds one script and one prompt.

## Non-goals

A tunnel, relay, listening service or credential of the library's own; a review loop on claude.ai, where one round stays one round; a skill that edits project settings; forbidding rung 3, which stays allowed and labelled.

## Outside the library

- Every project that uses the upload has the same trap until phase 1 ships. Until then a thread has to be told in words to run the review on the Mac.
- One line in the user's account instructions would close that for all projects at once: from a cloud thread, a linked computer counts as reachable, through a Remote Control session. Proposed to the user on 28 December.
- The Household Concierge project's notes hold the route and the pitfall. On the Mac, the session of 28 December saved one note to Claude's memory there: instruction reviews are expected cross-family.

## Appendix A: the brief that worked on 28 December

It is not reproduced, because it carried the household's stripped bundle. Its structure, which the candidate's brief condenses:

- Opening: "This is a review-only job on this Mac. Nothing is to be committed, pushed, applied, saved to a repository or sent to anyone except as described below."
- Goal, then seven steps: make a scratch folder; check by its last line that the bundle arrived whole; save part A as `instructions.md` and part B as `context.md`; run a grep for personal data over both and stop on any hit; follow `review-instructions` with a reviewer of another family at the strongest setting; run the refutation; stop after the review, with `git init` in the scratch folder only.
- Limits: outside models get only the two files; nothing is un-redacted; if Codex and Gemini can't run, stop and report, because "A review by a Claude model alone does not meet the goal, so do not fall back to one"; no questions unless blocked.
- A report in six fixed items, then the bundle between marker lines.

## Appendix B: evidence

- The library at commit `a240849`: `claude-ai/project-review/SKILL.md` and `CHECKLIST.md`, `skills/review-instructions/` (`SKILL.md`, `reviewer-prompt.md`, `rubric.md`), `skills/review-loop/` (`SKILL.md`, `refute-prompt.md`, `scripts/reviewer.sh`, `scripts/refute.sh`, the two schemas), `install.sh`, `tests/check.sh`, `tests/validate.sh`, `README.md`, and `research/2026-12-25-cross-harness-review/` (`brief.md`, `plan.md`).
- The Guitar review's `report.md` of 26 December, for the timing and the same two workarounds.
- In the Household Concierge project's files, folder `reviews/2026-12-28_instructions-review/`: the two stripped files the reviewer saw, and `codex-review_raw.md` with the reviewer's reply and the refuter's verdicts word for word. They are that project's material and stay there.
- The thread's own record for the timeline.
