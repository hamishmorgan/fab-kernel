# Terms

The kernel uses these terms, with these meanings only. The most important terms come first.

| Term | Meaning |
| --- | --- |
| fab | A software factory: agents that build and maintain software projects. |
| owner | The person who owns a fab, and controls it and its charter. |
| project | A codebase that a fab builds and maintains. The fab is one of its own projects. |
| kernel | The documents that each fab starts from: a first charter, and the tasks that build and update a fab. |
| task | A procedure in the kernel, in one file. |
| bootstrap | The task that builds a new fab from the kernel. |
| sync | The task that updates the charter of a fab to a kernel version, and keeps the owner's changes. |
| charter | The decisions of one fab. It lives in the fab, the owner controls it, and it is the main source of trust in the fab. |
| decision | One choice about a fab: a value that the fab obeys, and its reason. An open decision has no value until the owner answers it. A charter is a set of decisions. [`DECISIONS.md`](DECISIONS.md) defines the format. |
| strength | Who makes a kernel decision: the owner (open) or the kernel (recommended). |
| indicator | A concrete signal that usually agrees with the value of a decision. It is evidence only. |
| approval | A record that a person or agent with the right to approve a change agrees that it can merge. |
| friction | The cost that a check or an approval adds to a change. |
| gate | A check that a change must pass, for example tests, lint, or a review. |
| review | A check of a change against its goal, by an agent or a person that did not make the change. |
| finding | A problem that a review reports. |
| friction report | A record of friction that blocked a solution that seemed better. |
| trust level | How much approval a change to a path in a fab needs. |
| trust record | The list of rules that gives the trust level of each path in one project. |
| protected path | A path in a fab at the highest trust level, for example the charter. |
| proposal | A change that waits for approval, with its evidence and its risk. |
| kernel version | One state of the kernel. A fab records it, so that it can get the same files again. |
| kernel tracking | A fab's option to sync its charter with each new kernel version. |
| component | A part of a fab that does one job. |
| agent harness | The program that runs an agent and gives it tools. |
