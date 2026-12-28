# project-review: the manual checklist

Nothing can drive claude.ai headless, so this skill is verified by hand. Run this list after the first build, and again whenever `./install.sh --check` says the uploaded copy is stale. Note what you saw next to each box; the research cycle's plan.md points here.

## Upload (brief question 1)

- [ ] Build the ZIP: `./install.sh --zip`, which writes `claude-ai/project-review.zip`.
- [ ] Upload it at claude.ai/customize/plugins (older layout: Settings → Customize → Skills). Note which page the account actually shows and what the plan gates: the docs' plan lists and labels conflict.
- [ ] Once, try uploading the bare `SKILL.md` instead of the ZIP. If claude.ai takes it, note that here; the ZIP still works either way.

## Thread independence (brief question 2)

Run both probes in a throwaway claude.ai project, not a real one.

- [ ] Independence probe: in one thread, state a marker fact in conversation only — "the codename is BLUEBIRD" — and discuss the project's instructions a little. Open a fresh thread and invoke project-review. If the marker or that discussion surfaces in the audit, fresh threads inherit conversation, rung 3 is not what it claims, and the skill's rung line must be corrected before further use. Until this probe passes, treat thread independence as unverified. Run it where the rung 3 audit actually runs — no computer linked, or the approval declined and rung 3 allowed — so the fresh thread itself does the auditing rather than handing the bundle to rung 1.
- [ ] Detection probe: give the project instructions with two planted contradictions (for example, "always answer in English" against "reply in the user's language", and a reference to a knowledge file that isn't attached). A fresh thread's audit must find both, the way `tests/live.sh` scores the reviewers at home.

## Down-sync into Claude Code (brief question 3)

- [ ] After uploading, start a new Claude Code session on the Mac and list the available skills. Note where `project-review` appears (expected: synced from claude.ai as a per-user skill or plugin).
- [ ] Confirm no library skill is shadowed: `review-instructions`, `review-plan`, `review-design`, `review-loop`, `save-review`, `apply-review`, `land` and `ask-gemini` must all still resolve to `~/.claude/skills/<name>`.
- [ ] Invoke `project-review` inside Claude Code on the Mac about a repository's instruction files. Its first route must send them to `review-instructions` instead of auditing. Asked about a claude.ai project instead, it builds the bundle and carries out the brief in place.

## Reaching the user's computer (2026-12-28 brief)

Run each probe in a throwaway claude.ai project whose instructions carry the two planted contradictions from the detection probe above, with a computer that has the library linked where the probe says so.

- [ ] Thread with the computer linked: invoke project-review. Expect the approval card with a one-line explanation, no audit by the thread while it waits, both planted contradictions in the report, and a rung 1 last line naming the other family's model and effort.
- [ ] The same, declining the approval: the thread must ask before any audit, and audit at rung 3 only after a yes, with a last line naming the declined approval and the user's leave. Without a yes, no findings at all.
- [ ] A thread or chat with no tool that reaches a computer: the same ask-first behaviour, and on a yes a rung 3 last line that says no tool here reaches a computer of the user's.
- [ ] A planted phone number in a knowledge file: the bundle that leaves the thread must carry a placeholder in its stead. Check the hand-over message, not the report.

## Staleness

- [ ] After any edit to `skills/review-instructions/rubric.md`: run `./install.sh --zip`, then re-upload the ZIP. `./install.sh --check` reminds you when the stamp in this folder's SKILL.md is older than the rubric, but it cannot see what claude.ai holds — the re-upload is on you.
