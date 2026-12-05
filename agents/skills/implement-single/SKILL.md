---
name: implement-single
description: Implement a design as a single pull request.
---

# Implementation of a design as a single pull request

## Process

1. Read the given design document, or use the design discussed so far in the chat if none is given.
   - The design document might be given as a local file, an online document, etc.
2. Spawn an implementor, an auditor, and a style reviewer as sub-agents, and coordinate them through the following steps rather than working on the steps yourself.
   1. Have the implementor implement the design.
      - Work in its own worktree or clone so that it never interferes with any existing worktree.
   2. Have the auditor audit the changes following the `review` skill.
   3. Have the style reviewer review the style of the changes following the `review-style` skill concurrently with the audit.
   4. If there are any audit findings of medium severity or above or any stylistic findings, have the implementor fix them and repeat from the audit until only audit findings of low severity or lower remain.
   5. Have the implementor create a pull request.
   6. Have the implementor keep monitoring the pull request every few minutes until it is merged or closed.
      - Address review comments on it.
      - Resolve conflicts with its base branch by merging the base branch, or by rebasing onto it if the conflicts are too large or the repository enforces rebases.
   - Keep the same three sub-agents throughout the steps rather than spawning new ones for every implementation or review.
   - Give each sub-agent all the details of the design and the earlier steps that it needs because sub-agents might not see the chat.
3. Report a summary of the pull request and its resolved and remaining findings with their resolution verdicts if any once it is created.
