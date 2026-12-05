# fab-kernel

A starting point for **fab**: a software factory that builds itself.

## Why

Everyone who builds with agents makes different choices: which agents and models, which tracker, how much to review, what good code means, and how much to spend. These choices are not cosmetic. They decide how the whole factory works. And many of them will be different in six months.

So the kernel does not make those choices for you. It is our best current attempt at a healthy starting point: principles that we recommend, sensible defaults, and the questions that only you can answer. The factory asks you those questions, writes your answers into its own charter, and builds itself to fit.

From then on, the charter is yours. You can keep it in step with the kernel, or take it somewhere completely different. Both are valid.

## What this repository contains

The kernel is a small set of markdown documents. It contains no code.

An agent reads the kernel and builds the factory from nothing. At first, the agent does each job by hand, as the documents describe. Then the factory replaces its manual steps with code, one step at a time. When the factory runs, it maintains itself and your other projects.

The kernel is an experiment. We change it as we learn which principles and defaults make a healthy factory.

## How to use it

> **Status:** early design. The kernel is not complete, and a bootstrap does not work yet. See the [issues](https://github.com/hamishmorgan/fab-kernel/issues).

Start a coding agent in an empty directory, and give it this prompt:

```text
Build a fab in this directory from the kernel at
https://github.com/hamishmorgan/fab-kernel/blob/main/kernel/KERNEL.md
Read that file first and follow it.
```

`KERNEL.md` tells the agent everything else. When the agent needs a decision from you, it stops and asks.

The repository is private at the moment, so the agent must have access to it through your git credentials.

## Key concepts

This is a summary. The kernel itself is the authority.

- **Recommendations, defaults, and questions.** The kernel contains three kinds of guidance. A recommendation is a principle that we think is important, with the reason. A default is a reasonable starting value. A question has no good answer without your context, so the factory asks you. You can change all of them.
- **Charter.** Each fab has a charter: its principles and decisions. Bootstrap makes the first charter from the kernel and your answers. The charter is the main source of trust in a fab.
- **Trust levels.** Not all parts of a fab have the same level of trust. A change to a part needs approval that matches its level. The charter and the files that protect it are protected paths, at the highest level. Bootstrap helps you protect them.
- **Self-building.** Each component starts as a manual procedure that an agent follows (L0). Then it becomes a simple script (L1). Then it becomes a full implementation (L2).
- **Gates and risk.** Each change goes through gates: tests, lint, reviews, and more. A risk estimate decides if the change merges automatically or if a human must look at it. Your charter sets how much risk can merge without you.
- **Friction.** Agents do not work around a gate. They report the problem. Changes that make a gate less strict are welcome when the evidence supports them.
- **Kernel tracking.** A fab can track the kernel. When the kernel changes, the fab proposes matching changes to its charter, and you accept or reject each one. A fab can also stop tracking the kernel.
- **One fab, many projects.** One fab can serve many projects. The fab is its own first project.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). Agents: see [`AGENTS.md`](AGENTS.md).
