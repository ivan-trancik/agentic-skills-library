---
name: project-review
description: Audit this project's instructions, custom fields and knowledge files as instructions, in one reviewed round with a refutation pass and suggested rewrites. Use when the user asks for a review loop on the project, asks to review or audit the project's instructions, fields, knowledge or setup, or asks what in this project's configuration should improve.
---

Audit this claude.ai project's own setup — its instructions, custom fields and knowledge — as instructions: one round, against a fixed rubric, with a refutation pass before anything is reported. This is not the review loop that runs on the user's Mac: there is no second model family here, nothing to commit, and nothing on claude.ai can edit project settings, so the output is findings and rewrites the user applies by hand.

## Where you are

If you can run bash, check for the library this skill descends from:

```
test -f ~/.agents/skills/review-instructions/SKILL.md && echo library || echo no-library
```

If it prints `library`, you are in Claude Code on a machine that has the agentic-skills-library: stop and use its `review-instructions` skill instead, which brings a cross-family reviewer. This skill is for claude.ai, where that library can't run.

## One round, honestly labelled

On claude.ai the strongest honest review is rung 3 of the library's review ladder: the same model in a fresh thread. Rung 1, another model family, and rung 2, another model, need the Mac setup; rung 4, reviewing inside the conversation that shaped the material, is not a review and is never presented as one. So:

If this thread carries any conversation beyond the message that invoked this skill, stop. Ask the user to open a new thread in this project and invoke the skill there, and say why in one line: the audit must start from the project's stored context, not from a discussion of it.

## What to read

Collect, from the project context alone:

1. The project's instructions, in full.
2. Every custom field the project sets, such as styles or memory the project carries.
3. The contents of every knowledge file. If a file is listed but you cannot read it in full, don't guess at it; you will name it in the report.

## The audit

Check the material against this rubric, the same one the library's reviewers use:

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

## The refutation pass

Before reporting, switch roles: take each candidate finding and try to disprove it against the exact text it quotes, as the library's refute step does at home. A finding survives only if the text really supports it. Drop the rest, keeping a one-line note of each dropped finding and why it fell.

## The report

In this order:

1. The must-fix findings that survived, most important first and at most seven, each with where it is, what a session in this project would do wrong, and a suggested rewrite the user can paste.
2. The findings the refutation pass dropped, one line each.
3. Any knowledge file you could not read in full.
4. Last, one line naming the rung, in exactly this shape: "Reviewed at rung 3 of the review ladder — the same model in a fresh thread. A cross-family review needs the library on the Mac (review-instructions)."

Zero surviving findings is a valid result: say so plainly rather than inventing one.

<!-- project-review: rubric 5af34adcac29 from the agentic-skills-library; ./install.sh --zip refreshes it -->
