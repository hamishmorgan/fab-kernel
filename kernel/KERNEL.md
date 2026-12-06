# Kernel

A **fab** is a software factory. Agents in a fab build and maintain software projects. The fab is also one of its own projects: it builds and maintains itself.

Each fab has an **owner**: the person who controls the fab, including its charter.

The **kernel** is the starting point for each fab. It contains a first charter, and the tasks that build and update a fab. The kernel has no authority over a fab.

Each fab has its own **charter**: a set of **decisions** that the fab obeys. A decision is one topic of the fab, with a value and the reason for that value. The charter lives in the fab, and the owner controls it. The first charter comes from the kernel. After that, the owner can change any part of it.

A decision without a value is **open**, and a decision with a value is **made**. The kernel makes a decision only if a strong reason that applies to most owners supports one value. If a good value depends on the owner, the kernel leaves the decision open. [`DECISIONS.md`](DECISIONS.md) defines the decision format.

## Requirements

You need these capabilities. If one is missing, stop, and tell the owner which one is missing.

1. Files on a filesystem.
2. Disk read and write.
3. Version control with atomic commits and revert.
4. Command execution.
5. Access to the repository of the kernel, to get the kernel.

## Get the kernel

The kernel is the `kernel/` directory of the repository that contains this file. Get only that directory. Read each file of the kernel in full. A summary can lose details that matter.

Record which version of the kernel you got. Keep your copy of the kernel outside the fab, and delete it when you finish: with the version that you recorded, you can get the same files again.

## Contents

[`README.md`](README.md) lists the files of the kernel.

## Tasks

Each task is one file. A task that includes another task refers to it.

- To build a new fab, do [`BOOTSTRAP.md`](BOOTSTRAP.md).
- To update the charter of a fab to a new kernel version, do [`SYNC.md`](SYNC.md).
