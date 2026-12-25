You are reviewing instruction files for coding agents: files that tell an agent or a model how to behave, such as a CLAUDE.md, an AGENTS.md, a skill prompt or project docs. Don't change any files.

1. Read `.local/instructions-under-review.md`. It says why the review is happening and lists the files under review.
2. Read each listed file in full, then check what the instructions refer to: a script, path, command, skill or model an instruction names is real only if it exists where the instruction applies. Look in the repository before calling something missing.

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

Report, most important first and at most seven findings, each in two or three sentences. If nothing clears the bar, reply with the single line: NO MUST-FIX FINDINGS
