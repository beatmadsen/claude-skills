---
name: review-response
description: How to handle review comments on the user's own pull request: discuss each comment with the user before changing anything, then apply their choice, draft the replies and ask for another look. TRIGGER when the user says a reviewer commented on their PR, shares review comments, or asks to address or answer them. For reviewing someone else's pull request use pr-review.
---

# Responding to review comments on your own pull request

The decisions about a reviewer's comments are the user's. Commits, pushing and the description follow `git-team-workflow`. Prose that goes to the reviewer follows `external-writing`.

## Discuss before editing

- Fetch every comment (reviews, inline and general) and read the code each one points at.
- When the user brings comments without saying to fix them, discuss first, one comment at a time: what the reviewer says, what the code does, a recommendation.
- Make no edit, commit, push or reply for a comment until the user has chosen how to handle it. This pause is the procedure, not a deferral. If the user says to address or fix the comments, act on them.
- When a comment suggests a library or another approach, read it before answering, and judge it against the user's stated principle for the work.
- When asked to explain a reviewer's point, explain it for someone who does not know the domain: a plain comparison, then what in the code the point is about. No jargon.

## Apply the user's choice

- One commit per comment, as in `git-team-workflow`, verified the way the repository verifies.
- A comment the user declines or postpones gets no code change, only a reply.

## Reply

- Draft each reply in the user's voice for them to approve. Post it only when told to, as a reply on the reviewer's thread, not as a new comment: `gh api repos/{owner}/{repo}/pulls/<n>/comments/<id>/replies -f body=...`
- State the user's principles as their preference for the kind of test or code at hand, not as a rule for the team. Leave out offers to discuss further unless the user asks for one.
- A reply that says "fixed" or "done" names the commit.

## After the push

- Pushing dismisses approvals in most repositories. Suggest asking every reviewer whose approval was dismissed to look again, and draft the message: which commits are new, and which one changes production code or build files.
- Check CI on the head commit before the message says it passes.
