---
name: review-plan
description: Get your plan for a task reviewed by the other coding agent before showing it to the user. Use before presenting a plan, or when the user asks for a plan review.
---

Have the other coding agent review your plan before any code is written. This is one round, with no loop: the user is the final judge of a plan. The reviewer is Codex if you are Claude Code, and Claude Code if you are Codex.

`${CLAUDE_SKILL_DIR}` in the commands below stands for this skill's folder, the one that holds this file.

If the user asked for the review at maximum strength, put `REVIEWER_STRENGTH=max` in front of the `reviewer.sh` command below. The reviewer then runs on the strongest model and effort its harness offers.

1. Write the plan to `.local/plan.md`. Start it with the user's request, word for word. Then give what you will build, the files you expect to touch, the choices the user has to make with your recommendation for each, and how you will check the result.
2. Run the reviewer from the repository root, in the foreground with a 10-minute timeout. The script keeps the reviewer read-only and stops it if it runs past eight minutes. Pass `codex` if you are Claude Code and `claude` if you are Codex:

   ```
   ${CLAUDE_SKILL_DIR}/scripts/reviewer.sh <codex|claude> ${CLAUDE_SKILL_DIR}/reviewer-prompt.md .local/plan-review.md
   ```

   If the reviewer can't run or writes nothing, walk down the review ladder (README, "Degrade honestly"), and when you show the plan, start with one line naming the reviewer that ran instead:
   - Gemini, another model family, at the user's ok, since the files go to Google. Write `.local/gemini/plan-review-brief.md` — this skill's `reviewer-prompt.md` points, plus a line that the reviewer has only the attached files and should flag what it can't check — then run `${CLAUDE_SKILL_DIR}/../ask-gemini/scripts/ask.sh --review .local/gemini/plan-review-brief.md .local/plan-review.md .local/plan.md AGENTS.md <files>` from the ask-gemini skill installed beside this one, and log the job as that skill says. The files are those the plan touches that exist already; `ask.sh` refuses a missing file, so the paths the plan would create belong in the brief, not here.
   - Your own CLI in a fresh context: the step-2 command with your own CLI's name and `REVIEWER_MODEL` set to a model that is not the one you are running on — from Claude Code, `opus` unless you are on Opus, then `sonnet`; from Codex, another model `codex` offers — or your own model only when no other is available to you.
   - If nothing ran, tell the user and show them the plan unreviewed. Don't review your own plan instead.
3. Read `.local/plan-review.md` and check each point against the code. Revise `.local/plan.md` where the reviewer is right. Don't send the plan back for a second round.
4. Show the user the revised plan. After it, list the reviewer's points you didn't take, with one line each on why. Then stop and wait for the user's go-ahead.
