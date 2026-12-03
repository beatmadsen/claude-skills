# Briefs

A brief is the only context an agent has. Write it for a peer who has not seen the conversation: point at files and
commands to read instead of retelling them, and say which decisions are already made.

## The planner's brief

1. **Role.** "You are the planner of an orchestrated run. You read; you do not edit. Your reply is the plan, which the
   lead stores and runs with builder agents."
2. **The repository and its rules.** The path; read `CLAUDE.md` first, and the project's knowledge store if it has one.
3. **The user's request**, quoted word for word, then the goal in one paragraph: the state of the application when the
   run ends.
4. **The spec.** The files to read (designs, approved mockups and their screenshots, data, earlier findings), and the
   decisions the user has made along the way, as rules.
5. **The application.** The docs on building, running and packaging it, the code the work starts from, the tools and
   gates, and the findings already recorded about this area.
6. **Decisions for the planner to make.** Each open question, with the considerations you know of. The planner says
   which way it chose and why, and marks each one a judgment call.
7. **How the plan will be run.** Each step names its owner, its model and effort and why; builders work in their own
   worktrees and never commit; the lead lands every step; the steps that can run in parallel and the shared resources
   that make steps take turns; regrooms after every 4 or 5 landed steps; steps small enough to land green one at a
   time and to show something within ten minutes of starting; tests few and cheap, each seen red first.
8. **The end of the run**, as something the user can do in the application.
9. **The reply's format.** A short summary of the route and the decisions, then the plan in the format the project
   stores (one object per step: id, title, owner, state, try, learn, unlock, depends on, and details: leaves, done
   when, model and effort, runs beside).

A regroom brief adds the landed steps' evidence, surprises and failures, the rules the user gave since the last plan,
and the states and results to keep, and asks for the full revised plan.

## A builder's brief

1. **The step.** "You are the builder of step N of the plan P (title)." The command that prints the step.
2. **The rules file.** Its path; read it first and in full.
3. **The worktree and scratch folder**, with the commit the worktree is at, and whether it has already been built.
4. **The base.** The earlier steps' code on the default branch that this step builds on, by path, with an instruction
   to read the code rather than trust the brief's summary of it.
5. **The design or spec** the step must match, by path or address.
6. **The limits.** Services, hosts and applications that are the lead's; files and steps that belong to other
   builders; decisions not to revisit in this step (a tuning the lead will settle, an approach the user chose).
7. **The tests**, exactly as the step names them, each seen red first.
8. **The lead's part.** The checks the lead does after landing (the run in the application, captures, imports on the
   shared host), so the builder does not wait for them or attempt them.
9. **The ten-minute rule, the time box and the report format**, as the rules file says, with the name to message.
