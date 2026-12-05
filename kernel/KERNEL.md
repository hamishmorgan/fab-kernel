# Kernel

A **fab** is a software factory. Agents in a fab build and maintain software projects. The fab is also one of its own projects: it builds and maintains itself.

Each fab has an **owner**: the person who makes the decisions for the fab.

The **kernel** is the starting point for each fab. It contains a first charter, and the procedures that build and update a fab. The kernel has no authority over a fab.

Each fab has its own **charter**: the principles and decisions that the fab obeys. The charter lives in the fab, and the owner controls it. The first charter comes from the kernel. After that, the owner can change any part of it.

A charter is made of **clauses**. Each clause is one principle or one decision. Each clause from the kernel has a **strength**: open, default, or recommended. The strength tells how strongly the kernel recommends the clause. [`CLAUSES.md`](CLAUSES.md) defines the strengths and the clause format.

## Requirements

You need these four capabilities. If one is missing, stop, and tell the owner which one is missing.

1. Files on a filesystem.
2. Disk read and write.
3. Version control with atomic commits and revert.
4. Command execution.

## Get the kernel

The kernel is the `kernel/` directory of the repository that contains this file. Get only that directory.

Record which version of the kernel you got, so that you can get the same files again.

## Contents

| File | Content |
| --- | --- |
| [`TERMS.md`](TERMS.md) | The terms of the kernel, with their meanings. |
| [`CLAUSES.md`](CLAUSES.md) | The clause format, and kernel tracking. |
| [`charter/CHARTER.md`](charter/CHARTER.md) | The first charter. |

## Update a fab

To update a fab that tracks the kernel, follow [Kernel tracking](CLAUSES.md#kernel-tracking).
