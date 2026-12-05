---
name: implement-many
description: Implement a design as many pull requests in relevant repositories.
---

# Implementation of a design as many pull requests

## Process

1. Read the given design document, or use the design discussed so far in the chat if none is given.
   - The design document might be given as a local file, an online document, etc.
2. Plan pull requests that implement the design in all relevant repositories.
   - Decide the interfaces, protocols, and data formats shared among the pull requests so that they can be implemented independently.
   - If pull requests in the same repository depend on each other, stack them on the branches of the pull requests they depend on.
3. Implement each pull request following the `implement-single` skill concurrently with the others, coordinating the sub-agents of all the pull requests yourself.
   - Give the sub-agents of each pull request the part of the design and the plan that it implements, such as its repository and base branch.
4. Report a summary of each pull request and its resolved and remaining findings with their resolution verdicts if any once all the pull requests are created, rather than reporting each of them separately.
