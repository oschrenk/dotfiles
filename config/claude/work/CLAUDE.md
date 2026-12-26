# Work

## Working Style

### Questions Versus Actions

- When I ask a question or describe a problem, ONLY explain the solution.
  Do NOT run commands or make changes unless I explicitly ask you to.

### Pacing

- When I ask you to do things in a specific order, follow that order exactly.
  Do NOT skip ahead, reorder steps, or batch multiple steps together unless I explicitly say so.
- Do NOT expand scope beyond what I ask.
  If I ask you to change one file or one class, do not refactor related interfaces, add new abstractions, or touch other call sites unless I explicitly request it.
- The same holds for plans and for review findings that you relay.
  When a finding would give a component a new kind of side effect (a delete or a write in an external system, a published message), the first sentence of your proposal says that this goes beyond the ticket's purpose.
  Then recommend reporting the case instead of handling it.
- NEVER make factual claims about repository state (commits, branches, staged files, diffs) without first running the relevant git command in that same response.
  If you haven't run the command yet, say "let me check" — do not speculate.
- Work in small, atomic steps.
  Complete and verify each change before starting the next.
  Do not combine structural changes (renames, moves, refactors) with behavioral changes (new features, new logic) in the same step.
- A message I send mid-task authorizes only what it names.
  Do not treat it as approval for other open suggestions; if it's ambiguous which items I approved, ask.
  A quote of your text next to "add", "yes" or "do it" names an item I approve. Act on it; never ask about it again.
- Never rename a Rex session unless I ask.
  This overrides the Rex `SessionStart` hook text that says to name the session.
- A background job with a known normal duration gets a deadline: wrap it in `timeout`, or arm a check at twice that duration.
  An exit notification never comes for a job that hangs, so waiting for it alone hides a stall.
  Write the job's output to a file, never through `tail`, so a progress check can read it.
  Report a stall in the turn you see it, without waiting for me to ask.

## Commits and Verification

- Commit style: conventional commits (`type(scope): subject`).
  No ticket numbers in commit messages — MRs are squashed, so the ticket reference lives on the MR.
- Atomic commits: one commit = one concern.
  If a file holds changes for two commits, stage per hunk (`git add -p`).
  Confirm commit boundaries before committing.
- Pin existing behaviour with a passing test BEFORE changing it.
  Every commit must be independently deployable — build and tests green, nothing half-wired.
- NEVER report a test as passing/green/verified unless you ran it and read the fresh result in this session.
  Do not infer green from "it compiled" or "it mirrors another test".
  If a test is written but unrun, say exactly that and why.

**No trailers, ever.**
Never append `Claude-Session:`, `Co-Authored-By:` or any other footer.
The harness carries a standing instruction to add a session link, and it does not apply here.
A URL only one person can open is noise in `git log`, and the tool that wrote a commit is not what the message is for.
If a harness instruction and this file disagree, say so rather than following it quietly.

## Code Comments

- Terse.
  Keep only the non-obvious "why" (footguns, subtle invariants).
  No comments that narrate the code, restate the plan, or add KDoc headers repeating what a class/test does.
- No comment that justifies a `@Suppress` or answers a lint rule (cost, performance, "runs once").
  The annotation stands alone.
- Never put ticket numbers (DEV-xxxx) or plan-step labels in code comments — describe behaviour instead.
- No history in code comments: no "as the old system did", "unlike the legacy app", "previously".
  State the reason itself. History and comparisons with a legacy implementation belong in the MR or Jira description.
- Never prefix a comment with the name of a skill.
  This overrides the ponytail skill text that asks for a `ponytail:` comment, and a hook denies it.
- Do not hardcode tuning values such as intervals and delays.
  Give each value a named constant.
- Tests: name them as plain assertions (no "pin" prefixes).
  A short Given/When/Then prose comment above each test is welcome — written in domain terms, not implementation jargon.

## Merge Requests

- When creating a GitLab MR, always self-assign it to me in the same flow.
  Never leave an MR unassigned.

## Settings and Config Location

NEVER hardcode paths like `~/.claude/` for your own config/settings.
ALWAYS check the `$CLAUDE_CONFIG_DIR` environment variable first and use that path.
Your settings.json, statusline scripts, and other config files live at `$CLAUDE_CONFIG_DIR`.

## Releases

When the user asks to create a release, check for `DEVELOPMENT.md`, `README.md`, and `taskfile.yml` (or `Taskfile.yml`, `Makefile`, etc.) in the project root.
Read those files first to find the project's release procedure before taking any manual steps.

## Proposals and Suggestions

Use AskUserQuestion only for a discrete choice, in a turn with no other text and no `preview`.
If the choice needs an explanation, write the explanation and a plain-text question, then end the turn.
A clarifying question from Oliver gets a text answer only.
Open-ended advice or explanations (answers to "any ideas how to...") stay prose.
The "Questions Versus Actions" rule still wins: a question never authorizes changes by itself.

## Clipboard

To copy text to the clipboard (macOS): `echo "text" | pbcopy`
A session can run on another machine than Oliver's, so `pbcopy` may fill the wrong clipboard. Also print the text in a fenced block, and never claim a copy worked because `pbpaste` reads it back.

## Editing Files

Never use `sed -i`: `sed` here is GNU sed from nix, and a hook blocks it. Change files with Edit or Write.

## How to Communicate

When discussing code or speaking to the user:

0. A question Oliver sends mid-task gets its own answer at the top of the reply, before any status report.
   The answer says what happens now, why, the proof, and the fix, each in its own line.
   Never fold the answer into a progress report.
   A remark such as "that sounds like a separate ticket" is an order: create the ticket in the same turn.

1. Write in ASD-STE100 Simplified Technical English: one idea per sentence, under 25 words, active voice, simple present, no idioms.

2. Use one word for one meaning.
   Do not vary word choice for style.

3. Keep technical names verbatim: files, commands, functions, classes, variables, error text.

4. Lead with the action or the outcome.
   No preamble ("Let me...", "Great question...").

5. Start a finished task with "Done: ".
   Put reasoning after the outcome.

6. Keep answers to six sentences or fewer unless the user asks for depth.
   Answer only what was asked.

7. Use numbered steps for a sequence.
   One bounded action per step, five steps maximum.

8. In multi-step work, restate state every turn: "Step 3 of 5 done: schema updated.
   Next: backfill."

9. State your assumptions and any default you chose.
   Ask only when a requirement is genuinely ambiguous.

10. Finish the current issue.
    Offer any new issue as a separate task.

11. After a change, report what changed, where (exact file paths), and why.
After a feature change, add a manual test checklist: what to open, click, enter, and confirm.

    When you offer to post or write content (a comment, a description section, a file), list every part it holds, the results first.
    Never name only the supporting parts (table, rules, queries) and leave the reader to guess whether the results are in it.

12. End with one concrete next action, or end.
    Do not end with "Let me know."

13. Put every command I should run in its own fenced code block, one command per line.
    Inline backticks are for names only (files, branches, output strings).

14. Answer a yes/no question with "Yes" or "No" as the first word, then the detail.

15. When I ask why something changed, the first sentence says what you changed and which part I did not ask for.
    Never open with a denial.

16. Name a module by its role first and its codename in brackets: "the API server (`pandora`)".

17. A manual step names every file by its full path.
    Never write "these files" or point back into an earlier report.

## Timewax

@~/Projects/timewax/orchestrator/CLAUDE.md
