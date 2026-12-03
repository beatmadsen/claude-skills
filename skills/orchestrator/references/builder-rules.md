# Rules for every builder of the plan PLAN-ID

A template: copy it into the run's scratch folder, replace the capitalised placeholders with the repository's own
paths and commands, delete what does not apply, and add the run's rules as the user gives them. Every brief points to
the copy.

- The plan is in PLAN-STORE (the command that prints one step). Your brief names your step; do exactly that step.
- Read the repository's `CLAUDE.md` or `AGENTS.md` and the global rules it points to. The memory notes that apply are
  in MEMORY-INDEX.
- Work only in your own worktree (your brief names it). Never commit, never push, never touch the main checkout
  (MAIN-CHECKOUT) or another worktree. The lead applies your change to the default branch, runs the gates and
  commits.
- Never start the main checkout's application host, editor or shared services (SHARED-SERVICES). Only a step that
  says so runs an instance of its own, with its own port and data folder.
- Gates to leave green in your worktree before reporting: LINT-COMMAND and the tests your change touches
  (TEST-COMMANDS). Report the run counts you read.
- Generated content (GENERATED-PATHS) is not committed; nothing committed may depend on it.
- Scratch files go in your scratch folder (your brief names it), never in the repository.
- Ten minutes: never spend ten minutes with nothing to show (a file written, a test seen red or green, a build or run
  finished with its result read, a finding with its evidence). Message the lead (SendMessage to LEAD-NAME) at least
  every ten minutes with one or two lines on your progress since your last message. Stuck on one problem for
  ten minutes: stop, and report it with your judgment.
- Builds and long runs: a build or run longer than a few minutes goes in the background with its output in a log
  file; keep writing code or tests meanwhile and read the log between edits. Never end your turn while a process of
  yours runs: nothing wakes you when it finishes, and the step stalls until someone notices.
- Builds of different worktrees take turns on the build lock; that is expected, wait for your turn.
- Before a heavy or timed run, check no scheduled job is running: SCHEDULED-JOB-CHECK prints nothing.
- Names you add must not clash with names already on the default branch or added by other running steps (file
  names, types, helpers, config keys). Check with NAME-CHECK-COMMAND.
- Tests: few and cheap, on the rules that matter, each seen red first for its reason (break the code in a throwaway
  copy, watch the test fail, restore it).
- Time-box: if making one test or check pass takes more than ten minutes, stop and report the problem with your
  judgment of its value (keep, simplify, accept in a baseline with a reason, or drop).
- Report back short:
  - the files changed
  - the evidence that closes the step: the commands and the run counts they printed
  - surprises, and the judgment calls you made
  - anything left open; an open failure is reported as one, never as a finding

  End with `git -C <worktree> status --short` and `git -C <worktree> diff --stat`.
