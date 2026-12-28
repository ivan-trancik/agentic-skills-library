---
name: project-review
description: Audit this project's own setup (instructions, goal and settings, custom fields, notes and knowledge files) as instructions, in one reviewed round with a refutation pass and suggested rewrites, by another model family whenever the user's computer can be reached. Use when the user asks for a review loop on the project, asks to review or audit the project's instructions, goal, settings, fields, knowledge or setup, or asks what in this project's configuration should improve.
---

Audit this claude.ai project's own setup (its instructions, goal and settings, custom fields, notes and knowledge) as instructions: one round, against a fixed rubric, with a refutation pass before anything is reported. This is a review only. Change nothing in the project while it runs: the output is findings and rewrites, and the user decides what gets applied.

## Find the strongest reviewer you can reach

The review ladder of the library this skill descends from: rung 1, another model family; rung 2, another model of your own family in a fresh context; rung 3, your own model in a fresh thread. Below the ladder is reviewing inside the conversation that shaped the material, which is not a review and is never presented as one. Rung 1 runs on its own. Rungs 2 and 3 stay inside your own model family, and a same-family rung runs only when the user has allowed a same-family review — in their request, in an answer when you ask, or in a standing instruction.

Start at rung 1 every time. Step down only when you have tried the rung above or can show that it is out of reach, and name that reason in the report. The model and effort the user named when starting this thread set what this thread runs on; they are not a choice of reviewer — the reviewer comes from the ladder. What you can reach depends on the tools this session has, not on the product it runs in, so check in this order and take the first route that applies:

1. **The library is in your own shell.** If you can run bash:

   ```
   test -f ~/.agents/skills/review-instructions/SKILL.md && echo library || echo no-library
   ```

   `library` means this session runs on a machine that has the agentic-skills-library. If what you were asked to review is a repository's instruction files and not a claude.ai project, stop and use the library's `review-instructions` skill on those files. Otherwise build the bundle as "Rung 1 on the user's computer" describes and carry out its brief yourself, in this session.

2. **A computer of the user's is within reach.** `no-library`, or no bash at all, says nothing about the user's computer: a session that runs in the cloud has a shell of its own, even when a computer is linked to it. Look through your tools for one that lists the user's devices or folders and one that starts a session or a shell on a device. On 28 December 2026 a claude.ai project thread had `list_devices` and `start_remote_control`; other sessions may name the second one `start_rc_session` or `connect_shell`. Go by what a tool says it does, not by its name. If a device is listed, follow "Rung 1 on the user's computer".

3. **Neither.** You have no such tools, or no device is listed. Rung 1 is then out of reach: say so, name which of the two it was, and ask the user whether to audit at rung 3, the same model in a fresh thread. On their word, follow "Rung 3 in a fresh thread"; without it, stop.

## What to read

Collect what a new conversation in this project starts with or is told to read:

1. The project's instructions, in full.
2. Its goal, its other settings and every custom field. If this session cannot read them, ask whoever can, the project's main chat or the user, before you guess.
3. The notes or memory the project keeps: the index and every note that the index or the instructions point to.
4. The contents of every knowledge file, and of each project file that the instructions or the notes point to.
5. The project's scheduled tasks, if it has any, with their prompts.

If something is listed but you cannot read it in full, don't guess at it; you will name it in the report.

## Rung 1 on the user's computer

The reviewer and the refuter are fresh sessions of another model family, so this route does not need a fresh thread.

### The bundle

Lay the material out in these parts:

- `instructions.md`: the project's instructions, word for word.
- `goal.md`: the goal and the other settings, as you read them.
- `knowledge/<name>`: each note, custom field, knowledge file and scheduled task's prompt, and each project file the instructions or the notes point to, under its own name — no two parts may end up with the same final name: prefix the kind when two sources share one, such as `note-Renewals` and `task-Renewals`, and add a number if names still collide — so that a prompt or file that contradicts the instructions is under review, not beside it.
- `context.md`: what the reviewer cannot see from those files: what a conversation in this project starts with, the tools and connectors it has, the user's standing rules that apply from outside the project, each scheduled task's timing and settings, and one line for each thing you left out, with the reason. Facts only: no findings, no suspicions and no hints about what to look for.

Strip the bundle before it leaves this session, because it goes to another vendor's model. Replace surnames, addresses, birth dates, contacts, amounts, links into the user's own accounts, and account, booking, policy and document numbers with a placeholder in square brackets that keeps the kind, such as [NAME-1] or [AMOUNT-2]. Give the same value the same placeholder everywhere and different values different ones, so that a contradiction between two files survives the stripping. Say at the top of `context.md` that the bundle is stripped. Leave out identity documents, health and financial details and photos of the user's children altogether, and list each in `context.md` and in the report as not reviewed. Where the user's own rules about what may go to another vendor differ from this paragraph, their rules win.

### The hand-over

1. Start a session on a listed device. Prefer a folder that the list marks as approved. Any folder will do, because the library is installed for the user, not for a folder.
2. Give the session the brief below, then the bundle: each part after a line of the form `===== <part name> =====`, and a last line `===== END OF BUNDLE =====`.
3. If the tool asks the user to approve, say in one line what the approval is for and that the review then runs on their computer, which can take half an hour. Then wait: the session's report comes back to this thread. Do not review the material yourself while you wait.
4. If the tool refuses the hand-over, if the device cannot be reached, if that computer has no library, if the session ends without a report, or if its report says that no cross-family reviewer could run there, try the next listed computer. When the user declines, or every listed computer has failed, rung 1 is out of reach: tell the user the reason and ask whether to audit at rung 3 instead — declining the approval is not that permission. On their word, follow "Rung 3 in a fresh thread" and name both the reason and their leave in the report's last line; without it, stop and report what was tried.
5. End the session you started as soon as its report is in, the review or a failure, before you act on what it says.

The brief, to send word for word:

```text
Review-only job. Commit, push, apply and save nothing. Write only inside a scratch folder that you make with `mktemp -d`, and leave it in place; the library's own scripts may keep their temporary copies and their state logs where they always write them.

1. Save each part that follows this brief under its name in the scratch folder. If the line "===== END OF BUNDLE =====" is missing, stop and report that the bundle arrived cut off. If a part looks altered on the way, such as "&gt;" where ">" is meant, note it in the report.
2. Second check for personal data, before any model outside this session sees the parts. In the scratch folder run: grep -rnE --exclude-dir=.git '@|https?://|([0-9][ ()./-]{0,2}){6,}|(EUR|USD|€) ?[0-9]|[0-9] ?(EUR|USD|€)' .
   The sender stripped the parts already, and the grep is a net, not the whole check: it now hits harmless dates too, and nothing in it catches a street address or a name, so also read each part once for what no pattern finds. If a hit or your read turns up a surname, a birth date, a contact, an address, an amount, a link into one of the user's own accounts, or an account, booking, policy or document number, stop, send nothing on, and report it.
3. Review the parts with the library's review-instructions skill: read ~/.agents/skills/review-instructions/SKILL.md and follow it through the reviewer run and, if that fails, its ladder. Its closing step — showing the user and waiting for their decision — does not apply in this job; the report in step 6 takes its place. The files under review, to name in .local/instructions-under-review.md, are instructions.md, goal.md and everything in knowledge/; context.md is context the reviewer may read, and a reviewer that sees only the files passed to it, such as Gemini, gets context.md passed as a file too. The skill's scripts need a git repository, so run `git init` in the scratch folder, and nowhere else. If the skill is missing, stop and report that this computer has no library.
4. Have a fresh reviewer try to disprove each finding against the text it quotes. Until review-instructions has a refute step of its own, use ~/.agents/skills/review-loop/scripts/refute.sh with the same reviewer and strength. Write the findings into the JSON form that script reads (findings.schema.json in that skill's folder), each in the reviewer's own words; if one finding makes two separate claims you may split it into two entries, and then say so in the report and mark any words that are yours. Write .local/review-context.md to say that the work under review is the text of these files and that "code" in the refuter's prompt means that text. If the script prints "the refute run failed", it has kept every finding without checking any: treat that as a failed launch, not as findings that survived. If the review itself ran through Gemini, refute.sh cannot run Gemini: skip the refutation and mark each finding in the report as unrefuted.
5. If the reviewer cannot run, walk the skill's review ladder as the skill says, and report the step that ran. The user has not allowed a same-family review, so when no reviewer of another model family can run, stop and report that nothing ran. Never review the parts in your own context and present that as the review.
6. Report back, complete and in this order: what ran (each command, the CLI and its version, the model, the effort, the seconds it took, whether its deadline fired); each surviving finding with where it is, what a session would do wrong, and the smallest rewrite; each dropped finding with the refuter's reason; anything you could not read or run; the reviewer's reply and the refuter's verdicts, word for word; the scratch folder's path.
```

### After the report

Check each surviving finding against the full material, not the stripped copy, as the library's skill asks of the session that ordered a review. A finding that the text disproves moves to the dropped ones, with your reason. Add no findings of your own. Name the rung from what ran: a reviewer of another model family is rung 1; another model of your own family is rung 2; your own model is rung 3. Keep the reviewer's reply and the refuter's verdicts, word for word, where the user can open them, and say where.

## Rung 3 in a fresh thread

Follow this only when rung 1 was out of reach — step 3 of "Find the strongest reviewer you can reach" or step 4 of "The hand-over" — and the user then allowed it. Without their word this audit does not run.

If this thread carries any conversation beyond the message that invoked this skill and what this skill itself caused, stop. Ask the user to open a new thread in this project and invoke the skill there, and say why in one line: the audit must start from the project's stored context, not from a discussion of it.

Check the material against the rubric below. Then run the refutation pass: switch roles, take each candidate finding and try to disprove it against the exact text it quotes, as the library's refute step does on the user's computer. A finding survives only if the text really supports it. Drop the rest, keeping a one-line note of each dropped finding and why it fell.

## The rubric

The same one the library's reviewers use:

<!-- rubric:start -->
What counts as a must-fix finding in instructions:

- Two instructions that contradict each other, in one file or across files. Quote both.
- An instruction a model will misread: two defensible readings, a reference without an antecedent, an undefined term of art. State the wrong reading a session would act on.
- An instruction that can't be followed as written: it names a file, command, skill, tool or model that doesn't exist where the instruction applies, or steps that can't be done in the order given. Show what's missing.
- A gap the text clearly means to govern but leaves undecided, shown by a concrete case that two readers would handle differently.
- A stale fact that misleads: a renamed command, a retired model or version, a moved path, a limit that changed. Say what is true now if you can show it, and say so if you can't.
- Two sources that both claim authority over the same behaviour, with no stated tiebreak.

The bar: report only what the author of the instructions would fix once shown. Wording, tone and style are not findings. Zero findings is a valid result.

For each finding give: where it is, as the file and line or the quoted phrase; what a session following the instructions would do wrong; and the smallest rewrite that fixes it.
<!-- rubric:end -->

Where the rubric says file and line, give the knowledge file's name and the quoted phrase, or quote the instruction itself.

## The report

In this order:

1. The must-fix findings that survived, most important first and at most seven, each with where it is, what a session in this project would do wrong, and a suggested rewrite the user can paste.
2. The findings the refutation pass dropped, one line each.
3. Anything you could not read in full, and anything you left out of the bundle.
4. How the rewrites can be applied in this project: by the user in the project's settings, or by a part of the project that can change them on the user's word. Apply nothing until the user says so.
5. Last, one line naming the rung, in one of these shapes:
   - "Reviewed at rung 1 of the review ladder: <the reviewer's model and effort>, another model family, on the user's computer; <how the findings were refuted, or that they were not>. It saw the stripped bundle only."
   - "Reviewed at rung 2 of the review ladder: <the reviewer's model>, another model of the same family, in a fresh context on the user's computer, which the user allowed. Rung 1 failed there: <what failed>."
   - "Reviewed at rung 3 of the review ladder: the same model in a fresh thread, which the user allowed. Rung 1 was not reached: <the reason, such as: no tool here reaches a computer of the user's; no device is listed; the approval was declined; the device could not be reached; that computer has no library; no reviewer could run there, with what failed>."

Zero surviving findings is a valid result: say so plainly rather than inventing one.

<!-- project-review: rubric 5af34adcac29 from the agentic-skills-library; ./install.sh --zip refreshes it -->
