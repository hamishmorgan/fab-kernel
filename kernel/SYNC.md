# Sync

This task syncs the charter of a fab with one kernel version. Bootstrap does it once, to make the first charter. A fab that tracks the kernel does it again for each new kernel version.

The agent that does this task acts for the owner, with the owner present. The trust clauses of the charter apply to the agents that the fab runs, not to this agent.

## Goal

At the end:

- The charter contains each change from the kernel version that the owner accepted.
- No decision of the owner changed without the owner's approval.
- Each open clause has the owner's answer, or the owner chose to answer later.
- The fab obeys the clauses in the `trust` area that need files: the instructions of `trust/charter-first`, and the trust record of `trust/levels`.
- The `kernel` field of the charter names the kernel version.

This task needs judgement. The steps give the inputs and the checks, not each decision.

## Rules

- **Use the answers that the owner already gave.** The owner can give answers in the prompt, in files, in earlier conversation, or in any other place. Do not ask again for an answer that you have. Show the owner each answer that you found, with its source.
- **Do not suggest answers.** When you ask the question of an open clause, give its factors, but no answer and no preference.
- **Do not record what you can find again by looking**, for example which tools are installed. The clause `records/derivable-facts` gives the reason.
- **Stop and ask when you need a decision.** If you cannot continue without a decision from the owner, stop, and ask for it.

## Inputs

- **Base:** the kernel charter at the version in the `kernel` field of the fab charter. If the fab has no charter, the base is empty.
- **New:** the kernel charter at the version to sync with. Get it as [Get the kernel](KERNEL.md#get-the-kernel) says.
- **Current:** the charter of the fab. If the fab has no charter, it is empty.

The change from base to new is what the kernel changed. The change from base to current is what the owner changed.

## Steps

1. **Combine the changes.** Apply the kernel changes to the current charter, and keep the owner's changes. Where the kernel and the owner changed the same clause, write a combined version, and keep the owner's version and the kernel's version to show at review. If the kernel deleted a clause that the owner changed, keep it until the owner decides.
2. **Answer the open clauses.** In charter order, for each open clause that has no answer, and each answered open clause whose `Question` or `Factors` changed:
   1. If the owner already gave an answer, use it.
   2. Otherwise, ask the question, and give the factors. If a factor is about the environment, look at the environment, and tell the owner what you find.
   3. Write the answer as the `Value`, and the owner's reason as the `Reason`.
   4. If the owner wants to answer later, leave the clause without a `Value`.
3. **Make the files that the trust clauses need.** For each agent harness that the fab uses, make sure that it loads the instructions of `trust/charter-first`. Make sure that the fab has a trust record, and that its rules give the paths in `trust/protected-paths` the level `protected`. Do not set up the protection mechanism.
4. **Validate.**
   1. Make sure that the charter follows [`CLAUSES.md`](CLAUSES.md), and that the files from step 3 exist.
   2. Start a second agent, and ask it to check the result against the goal of this task, with the three inputs. Do not give it your conclusions. Show its findings to the owner. If the environment cannot start a second agent, tell the owner, so that the owner checks with more care. Your own check is not a replacement: an agent does not find its own mistakes reliably.
5. **Review with the owner.** Show the owner:
   - each change to the charter, with its reason
   - each clause where you combined changes, with the owner's version and the kernel's version
   - each answer that you found in an earlier source, with that source
   - each open clause that has no answer
   - each answer that makes an indicator of a clause false, with that indicator
   - each change to the files from step 3

   The owner accepts or rejects each change, and can change, delete, or add clauses. Before the owner changes a clause, show its reason. The owner can keep an answer that conflicts with an indicator.
6. **Commit, with the owner's approval.** Set the `kernel` field to the new version, also if the owner rejected changes. Record the owner's approval with the commit. Use the version control identity that the environment has. Do not make one up. If the environment has none, ask the owner.
