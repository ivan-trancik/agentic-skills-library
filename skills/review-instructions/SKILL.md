---
name: review-instructions
description: Get instruction files — a CLAUDE.md or AGENTS.md, a skill prompt, docs that agents follow — reviewed as instructions by the other coding agent. Use after changing instruction files, or when the user asks to review or audit instructions.
---

Have the other coding agent review instruction files as instructions: not as a diff, but whether what they say can be followed. This is one round, with no loop: the user is the final judge of their own instructions. The reviewer is Codex if you are Claude Code, and Claude Code if you are Codex.

`${CLAUDE_SKILL_DIR}` in the commands below stands for this skill's folder, the one that holds this file.

If the user asked for the review at maximum strength, put `REVIEWER_STRENGTH=max` in front of the `reviewer.sh` command below. The reviewer then runs on the strongest model and effort its harness offers.

1. Write `.local/instructions-under-review.md`: why the review is happening, in a line or two, then the files under review, one per line, each with a few words on what it governs.
2. Run the reviewer from the repository root, in the foreground with a 10-minute timeout. The script keeps the reviewer read-only and stops it if it runs past eight minutes. Pass `codex` if you are Claude Code and `claude` if you are Codex:

   ```
   ${CLAUDE_SKILL_DIR}/scripts/reviewer.sh <codex|claude> ${CLAUDE_SKILL_DIR}/reviewer-prompt.md .local/instructions-review.md
   ```

3. If the reviewer can't run or writes nothing, walk down the review ladder (README, "Degrade honestly"), one rung at a time, and remember the rung that ran:
   - Gemini, another model family. Run it without asking — the user has settled that work files may go to the major model vendors' clouds — and skip to the next rung if `agy` isn't signed in or the run fails. Write `.local/gemini/instructions-brief.md` — the content of `.local/instructions-under-review.md`, then the whole of `${CLAUDE_SKILL_DIR}/rubric.md` — and run, from the ask-gemini skill installed beside this one, with the files under review as the files; log the job as that skill says:

     ```
     ${CLAUDE_SKILL_DIR}/../ask-gemini/scripts/ask.sh --review .local/gemini/instructions-brief.md .local/instructions-review.md <file ...>
     ```

   - Your own CLI, another model, in a fresh context: the step-2 command with your own CLI's name and `REVIEWER_MODEL` set to a model that is not the one you are running on — from Claude Code, `opus` unless you are on Opus, then `sonnet`; from Codex, another model `codex` offers.
   - Your own CLI and your own model in a fresh context, only when no other model is available to you.
   - If nothing ran, tell the user there was no review and stop. Never review the files in your own context and present that as a review.
4. Read `.local/instructions-review.md` and check each finding against the files. Show the user, in this order: one line naming the reviewer when it wasn't the other harness, as "Degrade honestly" asks; the findings you agree with, each with the smallest rewrite you'd make; and the findings you don't, with one line each on why. Then stop and wait for the user's decision. Don't edit the files without their word.
