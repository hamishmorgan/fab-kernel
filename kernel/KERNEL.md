# Kernel

The kernel is the starting point for each fab. A fab is a software factory: agents that build and maintain software projects, including the fab itself.

The kernel has no authority over a fab. Each fab has its own charter, and the owner of the fab controls it. Each clause of the kernel has a strength: open, default, or recommended.

## Requirements

You need these four capabilities. If one is missing, stop, and tell the owner which one is missing.

1. Files on a filesystem.
2. Disk read and write.
3. Version control with atomic commits and revert.
4. Command execution.

## Get the kernel

You received a link to this file, in a repository.

1. Get the repository at one exact commit. If the link names a branch, use the commit that the branch points to when you get it.
2. Record that commit. It identifies the kernel that you use.
3. Use only the `kernel/` directory. Ignore all other files in the repository: they are for the development of the kernel, and they do not apply to a fab.

## Contents

| File | Content |
| --- | --- |
| [`TERMS.md`](TERMS.md) | The terms of the kernel, with their meanings. |
| [`CLAUSES.md`](CLAUSES.md) | The clause format, and kernel tracking. |
| [`charter/CHARTER.md`](charter/CHARTER.md) | The first charter. |

## Update a fab

To update a fab that tracks the kernel, follow [Kernel tracking](CLAUSES.md#kernel-tracking).
