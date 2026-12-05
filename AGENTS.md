# Instructions for agents

These instructions are for agents that help to develop the fab kernel.

**If you were told to bootstrap or update a fab, these instructions do not apply to you.** Stop reading this file. Read `kernel/KERNEL.md`, and read nothing outside `kernel/`.

## Before you start

Read [`README.md`](README.md). It defines the purpose of this repository, the layout, the workflow, and the terms. This file does not repeat that information.

## Rules

### Workflow

- Make each change on a branch. Open a pull request.
- Never push to `main`. Never merge a pull request. Only the owner merges.
- Keep one topic in each pull request. Refer to the issue that the pull request is for.
- If a decision belongs to the owner, do not guess. Open an issue with the `decision` label.

### The kernel (`kernel/`)

- Use markdown only. For structured data, use markdown with frontmatter.
- Keep the kernel portable. Do not name specific tools, agent harnesses, or services. The kernel can assume only the four hard requirements in the README.
- Do not add `AGENTS.md`, `CLAUDE.md`, or any other agent-harness instruction file in `kernel/`. Some harnesses load such files automatically for every file below them. Then an agent that develops the kernel would also get the instructions for a fab, and the two sets of rules would conflict. `kernel/KERNEL.md` is the only entry point to the kernel.
- Changes that make a gate or policy less strict are welcome. Give evidence, as the review rules in the README say.

### Records

- Do not put trial results, friction reports, or history into files. Put them in issues, with the correct label.
- `main` contains only current truth. Delete text that is no longer true. Do not add changelogs or `old/` directories.

### Writing

- Write documents, commit messages, issues, and pull requests in the style of ASD-STE100 Simplified Technical English: short sentences, active voice, and one term for one concept.
- Use the terms in the README. Do not make new terms for concepts that already have one.
