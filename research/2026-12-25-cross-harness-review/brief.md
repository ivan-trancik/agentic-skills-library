# Brief: review where the second harness can't run

25 December 2026. This is the question for a focused cycle, written before the cycle, in the shape `research/README.md` asks for: the incident, the gap, what must stay true, what the platforms allow, a candidate shape, and what the cycle must settle before `report.md` and `plan.md` exist. Versions in play: Claude Code 2.1.358, Codex CLI 0.166.0, claude.ai desktop app on a Max plan running Fable 5.2.

## The incident

In a claude.ai desktop-app project ("3D Printing Station"), the user asked Claude to "spin a thread with review-loop skill with Astra3-ultra to check all the instructions and fields in this project and suggest improvements". Claude answered that the review-loop skill is not installed and reviewed the project's instructions itself, in a thread it opened, with no rubric and no second pass. Both failures were honest and correct:

- The skill really isn't there. This library installs into `~/.claude/skills` and `~/.agents/skills` on one Mac. claude.ai's skill sync is one-way, downward: `~/.claude/skills/synced/` holds only Anthropic's built-ins (`"source": "anthropic-example"` in both manifests), and nothing uploads a local skill to claude.ai.
- The skill couldn't have run there anyway. `review-loop` reviews uncommitted work in a git checkout, drives the other harness's CLI through `reviewer.sh` and `refute.sh`, writes `.local/` state, and commits. A claude.ai project thread has no checkout, no Codex binary, and nothing to commit.

(The model request failed the same way for a different reason: no model named Astra3-ultra exists, so the thread fell back to the project default. Out of scope; a skill can't change which models an account offers.)

## The gap, generalised

The library's promise — an agent should not grade its own work — currently holds only where both CLIs are installed and the work is a diff in a checkout. The situations outside that boundary:

| Situation | What's missing | What "review" means there |
|---|---|---|
| claude.ai app (web, desktop, mobile): chats and Projects | Local skills, Codex, a checkout | Auditing project instructions, custom fields/memory, knowledge files, or any pasted prose |
| Claude Code where this library or Codex isn't installed (cloud sessions, another machine) | The counterpart CLI | The existing review targets, with no cross-agent reviewer to call |
| Codex hosted surfaces, equivalently | The counterpart CLI | Same |
| Both CLIs present, but the artifact isn't a diff | Nothing — a skill gap, not a harness gap | Auditing instruction files themselves: `CLAUDE.md`, `AGENTS.md`, skill prompts, project docs |

The last row is the quiet half of the incident: even on this Mac, no skill reviews *instructions as instructions*. `review-loop` would see a CLAUDE.md edit only as diff hunks.

## What must stay true

The library's invariants carry over unchanged: the reviewer is independent of the builder and may not change the work; must-fix findings only; the user stays the judge; the library stays small enough to read in one sitting.

One invariant must be added, and it is the heart of this brief: **degrade honestly, and say so.** Where the other harness is unreachable, there is a ladder of weaker reviewers, and the evidence from the October cycle (report, "Self-review degrades; cross-family judges accept fewer wrong answers") orders it:

1. **Another model family** — cross-family verification "substantially outperforms" self-verification, and similarity of solver and verifier predicts accepting wrong answers ([arXiv 2512.02304](https://arxiv.org/html/2512.02304v2)); judges favour their own family's outputs ([arXiv 2604.06996](https://arxiv.org/abs/2604.06996)).
2. **Same family, different model, fresh independent context** — independence alone is worth real F1 (0.376 vs 0.303/0.263 for multi-turn variants, [arXiv 2603.16244](https://arxiv.org/abs/2603.16244)), and Anthropic's own docs say a fresh context improves review. Family-level self-preference remains.
3. **Same model, fresh context** — the floor worth having.
4. **In-context self-review** — often harmful ([arXiv 2310.01798](https://arxiv.org/abs/2310.01798)); never present it as a review.

A skill that runs below rung 1 must name its rung in its output, in one line the user sees ("reviewed by the same model in a fresh thread; a cross-family review needs the Mac setup"). Silent degradation would counterfeit the library's core property. The incident's self-review-in-a-thread was roughly rung 3, unlabeled — the behaviour to replace.

## What the platforms allow (verified 25 December 2026, against official docs)

- **Upload**: claude.ai takes custom skills as ZIPs, per-user, via claude.ai/customize/plugins (older layout: Customize → Skills). `SKILL.md` under 500 lines; name ≤64 chars, lowercase/digits/hyphens, matching the folder; description ≤1,024 chars. Manual UI only — no CLI or API uploads to the consumer app, and the API `/skills` endpoint feeds the API, not claude.ai.
- **Execution**: skills run in claude.ai's code-execution sandbox with bash; bundled scripts run by relative path; packages install from approved sources; network egress follows the account toggle (on by default for Max). The sandbox cannot reach the user's Mac.
- **Projects**: Claude sees project instructions and knowledge files as context. Nothing lets Claude or a skill edit project instructions or fields — output is suggestions the user applies by hand.
- **Models and contexts**: no documented way to pin a model per thread or subagent; plugin agents are ignored in plain chat. So on claude.ai, rung 2 may not be reachable and rung 3 (a fresh thread or chat) is the likely ceiling — the cycle must confirm what independence a thread actually has from the project context it was spawned in.
- **Down-sync hazard and opportunity**: a plugin installed on claude.ai appears in Claude Code at the next session start. So the uploaded skill will also surface in Claude Code on this Mac — it must not share a name with a library skill, or it shadows or duplicates it. The same mechanism is a possible future distribution channel for the Claude side of the library; not this cycle's question.

Doc caveats: plan lists and upload-page labels conflict across Anthropic's pages and are shifting; re-verify the upload flow by hand during the cycle.

## Candidate shape

Three pieces, smallest first. The names are placeholders until the cycle settles them.

**A. `review-instructions` (this library, both CLIs).** A fourth review target beside plan, design and code: one round, no loop, modelled on `review-plan`'s 21 lines. The builder names the instruction files under review (a CLAUDE.md, an AGENTS.md, a skill prompt, project docs); the other harness reviews them read-only through the existing `reviewer.sh` with a new reviewer prompt — gaps, contradictions, wording a model will misread, instructions that can't be followed as written. Must-fix findings only; user judges. This keeps rung 1 wherever the library already works and gives the claude.ai variant a rubric to share.

**B. `project-review` (claude.ai upload).** A slim ZIP, nothing shared with the library at runtime: a `SKILL.md` carrying the same audit rubric, instructions to (1) read the project's instructions, fields and knowledge from context, (2) run the audit in a context as independent as the platform allows — a fresh thread at minimum, (3) have a second pass try to refute each finding before reporting, as `refute.sh` does at home, (4) end with suggested rewrites the user can paste, since nothing can edit project settings, and (5) print its rung on the ladder. Its description must catch the requests users actually make — "review loop", "review my project instructions", "check this project's setup" — so the incident's phrasing finds it instead of a shrug.

**C. One rubric, one build.** The audit rubric lives once in this repository and is baked into both A's reviewer prompt and B's ZIP by a build step (`./install.sh --zip` or a `tests/`-adjacent script). `install.sh --check` can verify A like any skill; it cannot see what's uploaded, so the ZIP build stamps the commit into B's `SKILL.md` and `--check` prints a reminder when the stamp is older than the rubric's last change. Upload stays a documented manual step.

**Rejected for now: a bridge.** Letting the claude.ai sandbox call the Mac's Codex (tunnel, queue, or a relay through Paradev) would preserve rung 1 everywhere, and Max-plan egress makes it technically imaginable. It adds a listening service, a credential, and a failure mode the library can't test offline, against a library whose whole value is being small and readable. Park it as a research question with a trigger: revisit if Anthropic ships remote skill execution or claude.ai-to-local-session messaging that makes the plumbing first-party.

## What the cycle must settle

1. The upload flow, hands-on: which page, which plan gates, whether a bare `.md` upload suffices for B (no scripts needed) or a ZIP is still right.
2. Thread independence on claude.ai: does a fresh thread inherit the project conversation, or only the project instructions? Measure with a planted-error test — a project whose instructions contain known contradictions, scored like `tests/live.sh` scores reviewers.
3. The down-sync behaviour: upload B, start a Claude Code session, see where it lands and confirm no shadowing of library skills; decide whether B's presence inside Claude Code is harmless, useful, or needs a "not on this Mac — use review-instructions" line in its own prompt.
4. The rubric: derive it from the October evidence (must-fix-only is the policy every surviving deployment converged on) and from what the incident's unaided review missed; decide whether A and B really can share it verbatim.
5. Whether Codex's hosted surface warrants a mirror of B, or the claude.ai side is where the user actually hits this.
6. Naming, including whether "review-loop" belongs in B's description as a trigger word even though B is one round, not a loop.

## Acceptance

- In a claude.ai project, the incident's request — review this project's instructions and fields — triggers B, which reports must-fix findings that survived a refutation pass, suggested rewrites, and its rung on the ladder, in that order.
- In either CLI, A audits named instruction files with the other harness reviewing, read-only, one round.
- `tests/check.sh` covers A's prompt and the ZIP build byte-for-byte reproducibly; `tests/live.sh` gains an A section; B gets a short manual checklist in its folder, since nothing can drive claude.ai headless.
- The README's skill table, the instruction block, and `install.sh` (including `retired_skills` hygiene and the staleness reminder) all know about A; B is documented as the one artifact the installer cannot manage.
- The library still reads in one sitting: A stays near `review-plan`'s size, B's `SKILL.md` well under the 500-line platform cap.

## Non-goals

Replicating the full loop on claude.ai (no checks to run, nothing to commit); editing project instructions in place; any model aliasing or selection; replacing `install.sh` with plugin down-sync; reviewing arbitrary attachments beyond the project's own instructions, fields and knowledge.
