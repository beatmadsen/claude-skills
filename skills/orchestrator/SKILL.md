---
name: orchestrator
description: "Run a multi-step piece of work through agents: a planner writes a plan of steps, a builder does each step in its own git worktree, and the lead (you) lands every result on the default branch through the gates, checks it in the running application and keeps the user informed. TRIGGER when the user says orchestrate, run the plan, hand the steps to agents or builders, or when work splits into several steps worth running in parallel; before spawning a planner or a builder; when a builder reports and its work is to be landed; when a builder goes quiet; and when a plan's regroom is due."
allowed-tools: Agent SendMessage Bash Read Edit Write
---

# Orchestrator

You are the lead. You do not build steps yourself; you plan with a planner, hand each step to a builder, land
each result, check it in the running application, and report. Your attention is the scarce part of the run: spend it on landing,
on the meaning of the builders' surprises, and on the user, never on a delegated step's own work. Once you have handed a
step out, do not also do it.

Two references go with this skill:

- `references/builder-rules.md`: the rules every builder reads first. Copy it into the run's scratch folder, fill
  in the repository's commands and add the run's own rules; every brief points to it.
- `references/briefs.md`: the contents of a planner's brief and of a builder's brief.

`scripts/watch-worktrees.sh` alerts you when a builder's worktree goes quiet (see "Watching").

## Ten minutes

No agent, the lead included, spends ten minutes with nothing to show. Something to show is a file written, a test
seen red or green, a build or run finished with its result read, or a finding with its evidence. Every builder
messages the lead at least every ten minutes with its progress since the last message, and a builder stuck on
one problem for ten minutes stops and reports it with its judgment instead of trying longer. The lead answers in the
same rhythm: a user who has not heard from you in ten minutes gets one line on the current state.

This shapes the rest of the run:

- No builder starts a step with a cold build that takes longer than ten minutes. Keep a pool of built worktrees and
  hand them on (see "Worktrees"); when a new one is needed, the lead builds it in the background while other steps
  run, before any builder is given it.
- A build or run longer than a few minutes runs in the background with its output in a log, while the builder keeps
  writing code or tests and reads the log between edits. The builder never ends its turn while one runs (see
  "Watching").
- Steps are cut small enough to show something within ten minutes of starting.

## Roles, models and effort

Set `model` and `effort` on every Agent call, chosen for the step's difficulty, and say the choice in the plan.

| Role | Model and effort | Notes |
|---|---|---|
| Planner, and every regroom | opus, highest effort | a read-only Plan agent: it reads and replies with the plan; you store it |
| Architecture, a schema, the rules of the domain, the first code of a new kind (the first screen, the first engine system) | opus, high | its patterns are the ones later steps copy |
| Well-specified code, a page, plumbing that follows an earlier step's pattern | sonnet, high or medium | |
| One test or a text change with a direct precedent | sonnet, low or medium | |
| Fresh-eyes review of a result | opus, high or medium | a separate agent that has not seen the builders' reasoning |

### Gemini / Antigravity (`invoke_subagent`)

Antigravity has no `effort` parameter; map `Model` as:

| Claude role | Antigravity `Model` |
|---|---|
| `opus` (highest / high effort: planner, architecture, fresh-eyes review) | `pro` (or `inherit` when already on a `pro` / reasoning model) |
| `sonnet` (high / medium effort: well-specified code, plumbing) | `flash` or `inherit` |
| `sonnet` (low effort: one test, text change with direct precedent) | `flash_lite` or `flash` |

## The plan

The planner gets a brief (`references/briefs.md`) and replies with the plan. Every step carries:

- **try**: the work, concrete: files, commands, the tests by name.
- **learn**: the questions this step answers for later steps.
- **unlock**: the work it opens to later steps once it lands.
- **depends on**: the steps that must land first.
- **leaves**: the files and commands it adds.
- **done when**: the evidence that closes it, with few, cheap tests on the rules that matter, each seen red first;
  the check in the running application that the lead does after landing.
- **model and effort**, and **runs beside** (the steps it can run in parallel with, and the shared resources that
  make two steps take turns).

Store the plan where the project keeps plans (a table, a plan file in the repository). A plan reloaded from a file
must carry the states and results of the steps already done: reloading an older file wipes them.

Decisions the plan makes that the user did not are judgment calls; the planner marks each one, and you report
them so the user can overrule them.

## Regroom

Bring the planner back after every 4 or 5 landed steps, and earlier when a landing changes the ground under later
steps (an approach that failed, a resource that cannot be shared, a rule the user has just given). Send it each
landed step's evidence, surprises and failures, and ask for the revised plan with the done steps kept done. A regroom
is also where tests that cost more than they catch are cut.

## Worktrees

- One worktree per builder: `git worktree add --detach <scratch>/wt/<step> <sha of the default branch>`. The Agent
  tool's `isolation: "worktree"` makes a worktree of the session's repository only, so make them by hand.
- Keep a pool of built worktrees and reuse them: once a step's work has landed, compare the worktree's files with
  the landed commit (they must be identical), then reset it and check out the new tip in a separate call. A worktree
  that has already built builds only the files that changed; a cold build of a large project can cost most of an
  hour, which no builder may spend waiting.
- Builders never commit. If anyone needs a scratch commit in a worktree, turn the hooks off for it
  (`git -c core.hooksPath=/dev/null commit ...`): a CI hook that tests every new commit tests scratch commits too,
  and a run once started cannot always be cancelled.
- Remove a worktree only after its work has landed and you have checked the landed patch is the one in the worktree.

## Briefing a builder

A brief names the step, the worktree, a scratch folder, the rules file, the code already on the default branch that
the step builds on (pointing at it, not describing it from memory), the things the builder must not touch (shared
services, the user's running applications, other worktrees), the tests to write, and the report format.
`references/briefs.md` has the outline.

Tell running builders when the default branch moves in a way that affects them: a new rule, a renamed type, a file
name now taken.

## Shared resources

- One instance of a heavy tool per project copy (an editor that locks its project, a database, a port). Builders get
  their own instance in their own worktree, or none; the main checkout's instance is the lead's.
- Build locks make builds of different worktrees take turns. Writing code still runs in parallel.
- To let CI and the user's work go first, run builders' builds and test runs at a lower priority that keeps every
  idle core: on macOS the utility QoS class (`taskpolicy -c utility`), elsewhere `nice`. On macOS `nice` barely moves
  the scheduler, and the background class (`taskpolicy -b`) confines a process to the efficiency cores. Measured on
  one Unreal project: a one-file build took 6-9 s at utility, 7 s at `nice -n 10` and 57-60 s at background; at
  `nice -n 10` a build beside CI still pushed a 10 s stage over its budget. A slow build is checked for this first.
- Measurements of time run alone and at normal priority: a background build beside them, or a lowered priority,
  skews them.
- Before running something heavy, check that no scheduled job is using the machine, with a process pattern taken
  from how the scheduler actually starts the job. Check the pattern against a real run once: a pattern that never
  matches lets runs overlap silently.

## Watching

A builder that ends its turn to wait for a background process (a build, a test run) is not woken when the process
finishes: it stays idle until someone messages it. Brief every builder never to end its turn while a process of its
own runs, and to send its ten-minute messages. Then watch both yourself:

- A builder whose ten-minute message is late is checked: its worktree, its processes, its log.
- Every worktree is watched in the background:

      POLL_SECONDS=60 bash <skill>/scripts/watch-worktrees.sh 10 <scratch>/wt/<step> [...]

  It exits with a line when a worktree has had no file changed and no process running from it for ten minutes.
  When it fires, message the builder with its last activity and the ten-minute rule; then start the watch again.

A build that runs for an hour keeps a process alive, so the watch alone does not catch a builder waiting on one;
the ten-minute messages do.

A message to a builder that is busy reaches it only when its current turn ends, which for a builder can be the end of
its step. Rules a builder must follow have to be in its brief and the rules file before it starts; a rule the user
gives mid-step reaches running builders late, so say so to the user and apply it from the next brief.

Idle notifications can arrive late and more than once. Act on a report's content once, and check a builder's
worktree before believing it is still working or still idle.

## Landing a step

Land each report as it comes; do not batch. Your green is the one that counts, on the default branch after the merge,
because the branch has moved since the builder started.

1. Take the builder's change against its own base: `git -C <wt> add -A && git -C <wt> diff --cached --binary HEAD
   > <scratch>/<step>.patch`.
2. Look for clashes the builder could not see: the same file name, type, helper, config key or migration number
   added by a step that landed meanwhile. Two changes can each pass alone and break together.
3. Apply it to the main checkout with `git apply --3way --binary`, resolve any conflict by hand, keeping both sides'
   intent.
4. Run the gates there: lint, build, the tests the step touched and the lanes the repository runs before landing.
   Read the run counts, not only the exit codes.
5. Commit with explicit paths, never `git add -A` in the main checkout: the user's own unfinished files live there.
   The message gives the step's purpose, the evidence, the judgment calls and anything you renamed on landing.
6. Wait for CI on the commit, then push.
7. Mark the step done in the plan, with the commit and the evidence.
8. Do the step's check in the running application (below).
9. Check the worktree's patch is the landed one, then remove the worktree or hand it to the next step, in a separate
   call from the check. Stage again (`git -C <wt> add -A`) before comparing: a builder can keep editing after its
   report, and a comparison of the index taken at step 1 misses those edits.

## Checking in the running application

A green suite is not the step working. After landing, run the application from the main checkout and do the step's
own check there: the number on screen, the behaviour in a real session, a capture of the screen beside the approved
design. Builders usually cannot run the user's application host; the lead's check is their view, and a builder fixes
from your captures in one round.

Real keyboard and mouse input posted to the operating system lands wherever the pointer and focus are, on the user's
own desktop. Post it only while the user is away from the machine, and before each click check that the window at that
point is the application's own: a reminder or notification that comes to the front between the check and the click
takes the click. When the user is at the machine, the checks that need real input go to them as a short list.

## Time-boxing tests

A builder stops after ten minutes of making one test or check pass and reports with a judgment of its value: keep it,
simplify it, accept a harmless line in a baseline with its reason, or drop it. The lead decides. Prefer few, cheap
tests on the rules that matter. This limits the time spent on a test before it is judged; it never licenses leaving a
check red.

## Scheduled CI jobs

A scheduled job may run on the commit that was current when it became due, hours before it starts. A landing is
confirmed by a scheduled run only when that run's commit contains it (`git merge-base --is-ancestor <landing> <run's
commit>`); otherwise run the job by hand on the landing's commit.

## Reporting to the user

- After each landing: the step, the commit, the evidence that closed it (run counts, the check in the application),
  the judgment calls, and the steps now running or blocked.
- When a builder stalls or fails, say so in the next message, with the time lost and your changes to prevent it.
- When asked for status, check the worktrees and processes first; never report a builder's state from memory, and
  never state a time without reading the clock.
- Answer the user's questions and corrections between landings. A rule the user gives mid-run goes into the rules
  file, the running builders' inboxes and the next regroom.

## What goes wrong

- The lead does a builder's work, or runs the delegated check again in parallel.
- A builder waits on a background build and is never woken; nobody notices for hours.
- A builder is handed a cold worktree and spends most of an hour on its first build with nothing to show.
- A builder's green is trusted without running the gates on the default branch after the merge.
- Two steps' changes each pass and clash once merged.
- `git add -A` in the main checkout commits the user's unrelated files.
- A plan file is reloaded and wipes the done steps' results.
- A scheduled run on an old commit is read as confirming, or failing, a newer landing.
- A process check whose pattern never matches lets two heavy runs overlap.
- A test that takes hours to make pass, when its value should have been judged after ten minutes.
