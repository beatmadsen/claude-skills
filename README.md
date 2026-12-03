# Claude Skills

A personal collection of skills, subagents, and global instructions for [Claude Code](https://claude.com/claude-code).

## Agents

Subagents you can delegate focused work to. Each is a single Markdown file with a persona and a link to its own persistent memory directory.

| Agent | Description |
|-------|-------------|
| [craftsman](agents/craftsman.md) | Designing and refactoring code with an eye on coupling, cohesion, and keeping software soft |
| [testing-coach](agents/testing-coach.md) | Writing and reviewing tests and driving TDD/BDD/ATDD, backed by the testing skills below |
| [ux-advocate](agents/ux-advocate.md) | Evaluating and improving the user experience of what you build |

## Hooks

Scripts wired in through `~/.claude/settings.json`, with tests beside them (`python3 -m unittest hooks/test_*.py`).

| Hook | Description |
|------|-------------|
| [no-chained-delete](hooks/no-chained-delete.py) | `PreToolUse` on Bash: block one command that both inspects something and deletes it, so the output is read before the delete |

## Skills

| Skill | Description |
|-------|-------------|
| [acceptance-test-design](skills/acceptance-test-design/) | Design acceptance tests from user stories or feature descriptions |
| [agent-chat](skills/agent-chat/) | Talk to other agents through an [agent-chat](https://github.com/beatmadsen/agent-chat) room: JSON output, replies to specific messages, watching a room |
| [atdd-cycle](skills/atdd-cycle/) | Orchestrate a full ATDD double-loop cycle with inner TDD cycles |
| [atdd-mob](skills/atdd-mob/) | Mob programming team with testing coaches and a craftsman communicating via agent-chat |
| [coding-standards](skills/coding-standards/) | Hard limits on file, class, and method size plus design rules for any code written or reviewed |
| [contract-test](skills/contract-test/) | Design contract tests between services or components |
| [committing](skills/committing/) | How each commit is made in any repository: when, what the message says, when it needs an intent record, what to check after a rebase |
| [defect-fix](skills/defect-fix/) | Reproduce a failure, find its real mechanism, pin it in a failing test, then fix it |
| [delegated-judgment](skills/delegated-judgment/) | When you hand a decision back in the session: decide, act, write the rule text, flag it for veto |
| [document-hygiene](skills/document-hygiene/) | Keep rulebooks and working documents single-purpose, durable and consolidated |
| [external-writing](skills/external-writing/) | Guardrails for external-facing prose: punctuation rules and AI tells to avoid |
| [flaky-test-fix](skills/flaky-test-fix/) | Diagnose and fix intermittently failing tests |
| [gate-design](skills/gate-design/) | Build CI jobs, hooks and lint rules that run what they guard, have been seen to bite, and keep each lane to what earns its place within its time budget |
| [git-solo-workflow](skills/git-solo-workflow/) | Git in a repository you work in alone: trunk-based, committing to the default branch at every stable state |
| [git-team-workflow](skills/git-team-workflow/) | Git in a team repository: one branch and pull request per piece of work, refactoring ahead of the change, review fixes folded before merge |
| [hotspots](skills/hotspots/) | Identify risky hotspots by combining churn and complexity analysis |
| [ideation-mob](skills/ideation-mob/) | Divergent brainstorming mob that generates and clusters ideas for a problem |
| [intent-record](skills/intent-record/) | Record why a change was made in an [intent-record](https://github.com/beatmadsen/intent-record) store, linked to the commit and the ticket that asked for it |
| [issue-investigation](skills/issue-investigation/) | Investigate a reported problem as a chain of facts, analysis and conclusion, whether the evidence is a stdout dump or distributed production data |
| [kotlin-coding-standards](skills/kotlin-coding-standards/) | Kotlin rules layered on top of coding-standards, from counting constructor properties to sealed types and MockK |
| [legacy-test](skills/legacy-test/) | Add tests to untested legacy code safely using characterization tests |
| [mock-audit](skills/mock-audit/) | Review test double usage for correctness |
| [mutation-test-review](skills/mutation-test-review/) | Interpret mutation testing results and improve test quality |
| [orchestrator](skills/orchestrator/) | Run a plan through agents: a planner writes the steps, a builder does each one in its own git worktree, and the lead lands every result through the gates and checks it in the running application |
| [pentsection](skills/pentsection/) | Settle a matter of taste by building and rendering five candidates per round, keeping one or two |
| [pr-review](skills/pr-review/) | Review a colleague's pull request: context from tickets, soundness, structure, claims, mutation-tested coverage, then approved inline comments |
| [preparatory-refactoring](skills/preparatory-refactoring/) | Make the change easy, then make the easy change: refactor only what removes friction for a behaviour change |
| [property-test](skills/property-test/) | Design property-based tests for functions or data transformations |
| [pyramid-rebalance](skills/pyramid-rebalance/) | Move a single test file to the right level of the test pyramid |
| [ralphify](skills/ralphify/) | Background knowledge about Ralphify, an autonomous AI coding loop tool |
| [review-test-quality](skills/review-test-quality/) | Review the quality of tests in a git diff and suggest improvements |
| [sketch](skills/sketch/) | Explain a feature, flow, architecture or change with a hand-drawn sketch: boxes, arrows, simple symbols, phone screens and the data passed between steps |
| [spring-jvm](skills/spring-jvm/) | Preferences and lessons for Spring on the JVM, from injection and configuration to testing |
| [stop-time](skills/stop-time/) | Treat a stated stop time as gating new work, not finishing work already started |
| [tdd-green](skills/tdd-green/) | Write minimal code to make a failing test pass (TDD GREEN phase) |
| [tdd-red](skills/tdd-red/) | Write a failing test for the next behavior (TDD RED phase) |
| [tdd-refactor](skills/tdd-refactor/) | Improve design while keeping tests green (TDD REFACTOR phase) |
| [test-double-design](skills/test-double-design/) | Design the right test double for a dependency |
| [test-refactor](skills/test-refactor/) | Refactor tests for readability and maintainability |
| [test-smell](skills/test-smell/) | Diagnose test quality problems in a test file |
| [test-strategy](skills/test-strategy/) | Recommend a testing approach for a feature or component |
| [test-writing](skills/test-writing/) | Gateway skill for writing any test well, routing to the right kind of test |
| [tome-capture](skills/tome-capture/) | Save research findings to an [agent-tome](https://github.com/beatmadsen/agent-tome) knowledge base |
| [tome-lookup](skills/tome-lookup/) | Search an [agent-tome](https://github.com/beatmadsen/agent-tome) knowledge base before researching a topic |
| [unit-test-design](skills/unit-test-design/) | Design unit tests by identifying exit points and choosing test doubles |
| [unstuck](skills/unstuck/) | Put a project setback in perspective and queue three concrete experiments in a visual wiki, ready for your go-ahead |

## Installation

Pick the scope that fits your needs.

### Agents

Copy an agent definition into your agents directory (personal, or a project's `.claude/agents/`):

```bash
mkdir -p ~/.claude/agents
cp agents/craftsman.md ~/.claude/agents/craftsman.md
```

The agent files reference a per-agent memory directory at `~/.claude/agent-memory/<name>/`; it's created on first write, and starts empty.

### Skills for all your projects (personal)

Copy a skill into your personal skills directory:

```bash
mkdir -p ~/.claude/skills
cp -r skills/tdd-red ~/.claude/skills/tdd-red
```

### For a single project

Copy a skill into the project's `.claude/skills/` directory:

```bash
cd /path/to/your/project
mkdir -p .claude/skills
cp -r skills/tdd-red .claude/skills/tdd-red
```

Commit it to share with your team.

### Stay up to date

Clone this repo and symlink instead of copying:

```bash
git clone https://github.com/beatmadsen/claude-skills.git ~/claude-skills

# Link a specific skill
ln -s ~/claude-skills/skills/tdd-red ~/.claude/skills/tdd-red
```

Pull to get updates:

```bash
cd ~/claude-skills && git pull
```

### Global instructions

[global/CLAUDE.md](global/CLAUDE.md) is the user-level rulebook Claude Code loads in every project. To use it, symlink it into place:

```bash
ln -s ~/claude-skills/global/CLAUDE.md ~/.claude/CLAUDE.md
```

Edits made through either path land in the repo, so they can be reviewed and pulled like any other change.

### Hooks

[skills/intent-record/hooks/read-intents](skills/intent-record/hooks/read-intents) shows the agent the intent records behind the lines of each file it reads, so it sees what was tried and rejected before it edits. The [intent-record skill](skills/intent-record/SKILL.md#the-read-hook) has the `PostToolUse` entry to add to `~/.claude/settings.json`. Cursor runs Claude Code hooks from that file as well, so one entry covers both.

## Prerequisites

Some skills have external dependencies. Check the skill's `SKILL.md` for details.

**agent-chat**, **atdd-mob** and **ideation-mob** require [`agent-chat`](https://github.com/beatmadsen/agent-chat) 2.0 or later to be installed and on your `PATH`. **ideation-mob** also needs `jq`.

**tome-capture** and **tome-lookup** require [`agent-tome`](https://github.com/beatmadsen/agent-tome) to be installed and on your `PATH`.

**hotspots** requires [`churn_vs_complexity`](https://github.com/beatmadsen/churn_vs_complexity) to be installed and on your `PATH`.

**intent-record** requires the [`intent-record`](https://github.com/beatmadsen/intent-record) gem (`gem install intent-record`), 1.1.0 or later for `backfill`, 1.2.0 or later for `blame`.

## Usage

After installing a skill, start a new Claude Code session. Invoke it with the slash command:

```
/tdd-red write a test for the User#authenticate method
```

Or describe what you want and let Claude match it to the skill automatically.
