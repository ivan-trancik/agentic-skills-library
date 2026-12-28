---
name: review-instructions
description: Get instruction files — a CLAUDE.md or AGENTS.md, a skill prompt, docs that agents follow — reviewed as instructions by the other coding agent. Use after changing instruction files, or when the user asks to review or audit instructions.
---

Have the other coding agent review instruction files as instructions: not as a diff, but whether what they say can be followed. This is one round, with no loop: the user is the final judge of their own instructions. The reviewer is Codex if you are Claude Code, and Claude Code if you are Codex.

`${CLAUDE_SKILL_DIR}` in the commands below stands for this skill's folder, the one that holds this file.

Put `REVIEWER_STRENGTH=max` in front of the `reviewer.sh` command below, so the review starts on the strongest model and effort the reviewer's harness offers; `REVIEWER_STRENGTH=default` runs the harness's own settings, which only the user's ask or the ladder's model step calls for.

1. Write `.local/instructions-under-review.md`: why the review is happening, in a line or two, then the files under review, one per line, each with a few words on what it governs.
2. Run the reviewer from the repository root, in the foreground with a 10-minute timeout. The script keeps the reviewer read-only and stops it if it runs past eight minutes. Pass `codex` if you are Claude Code and `claude` if you are Codex:

   ```
   ${CLAUDE_SKILL_DIR}/scripts/reviewer.sh <codex|claude> ${CLAUDE_SKILL_DIR}/reviewer-prompt.md .local/instructions-review.md
   ```

3. If the reviewer can't run or writes nothing, walk down the review ladder (README, "Degrade honestly") — effort first, then model, then harness — and remember the step that ran:
   - The step-2 reviewer again at `REVIEWER_EFFORT=medium`, then once more at `REVIEWER_STRENGTH=default REVIEWER_MODEL= REVIEWER_EFFORT=` — explicit, so a `max` in the environment doesn't keep the pins — on the harness's own configured model and effort.
   - Gemini, another model family. Run it without asking — the user has settled that work files may go to the major model vendors' clouds — and skip to the next rung if `agy` isn't signed in or the run fails. Write `.local/gemini/instructions-brief.md` — the content of `.local/instructions-under-review.md`, then the whole of `${CLAUDE_SKILL_DIR}/rubric.md` — and run, from the ask-gemini skill installed beside this one, with the files under review as the files; log the job as that skill says:

     ```
     ${CLAUDE_SKILL_DIR}/../ask-gemini/scripts/ask.sh --review .local/gemini/instructions-brief.md .local/instructions-review.md <file ...>
     ```

   - Your own CLI in a fresh context is a same-family rung, off by default: it runs only when the user has allowed a same-family review — in this task's words, in an answer when you offer it, or in a standing instruction. With that leave, the step-2 command with your own CLI's name, at `REVIEWER_STRENGTH=max` with `REVIEWER_MODEL` set to the strongest model your account offers that is not the one you are running on — from Claude Code, `best` unless that is what you are on, then `opus`, then `sonnet`; from Codex, the strongest other model `codex` offers — then that model at `REVIEWER_EFFORT=medium`, and your own model only when no other is available to you.
   - If nothing ran, tell the user there was no review and why, offer the same-family step for them to allow, and stop. Never review the files in your own context and present that as a review.
4. Read `.local/instructions-review.md` and check each finding against the files. Show the user, in this order: one line naming what ran whenever the review ran below the top — a ladder step, or a Codex run whose `.run.json` beside the output says `deadline: true`, meaning it answered at medium effort after the cutoff, and, for a same-family step, the leave the user gave — as "Degrade honestly" asks; the findings you agree with, each with the smallest rewrite you'd make; and the findings you don't, with one line each on why. Then stop and wait for the user's decision. Don't edit the files without their word.
