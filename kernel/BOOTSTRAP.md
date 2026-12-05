# Bootstrap

This procedure builds a new fab. At the end, the fab has a charter that the owner approved.

The agent that does this procedure acts for the owner, with the owner present. The trust clauses of the charter apply to the agents that the fab runs after bootstrap, not to this agent.

Before you start, do the steps in [Requirements](KERNEL.md#requirements) and [Get the kernel](KERNEL.md#get-the-kernel).

## Rules

- **Use the answers that the owner already gave.** The owner can give answers in the prompt, in files, in earlier conversation, or in any other place. Do not ask again for an answer that you have. Step 4 shows the owner each answer that you found, with its source.
- **Do not suggest answers.** When you ask the question of an open clause, give its factors, but no answer and no preference.
- **Do not record what you can find again by looking**, for example which tools are installed. Such a record becomes wrong when the environment changes. Look when you need the fact.
- **Stop and ask when you need a decision.** If you cannot continue without a decision from the owner, stop, and ask for it.

## Steps

1. **Create the fab.** Find out where the owner wants the fab. Create a directory there, under version control.
2. **Copy the charter.** Copy the `charter/` directory of the kernel into the fab. In each clause, add `source` with the kernel version. In the `README.md` of the charter, add `kernel` with the kernel version. [`CLAUSES.md`](CLAUSES.md) defines both fields.
3. **Answer the open clauses.** Do the open clauses in charter order. For each one:
   1. If the owner already gave an answer, use it.
   2. Otherwise, ask the question, and give the factors. If a factor is about the environment, look at the environment, and tell the owner what you find.
   3. Write the answer as the `Value`, and the owner's reason as the `Reason`.
   4. If the owner wants to answer later, leave the clause without a `Value`.
4. **Review the charter with the owner.** Show the owner:
   - each recommended clause and each default clause, with its value and its reason
   - each answer that you found in an earlier source, with that source
   - each open clause that has no value

   The owner can change, delete, or add clauses. Before the owner changes a recommended clause, show its reason.
5. **Verify the charter.** Make sure that the charter follows [`CLAUSES.md`](CLAUSES.md): each clause from the kernel has `source`, the `README.md` of the charter has `kernel`, and each open clause has a `Value` or the owner chose to answer later. Correct each problem before the commit.
6. **Commit the charter, with the owner's approval.** This is the first change to the fab. Record the owner's approval with it. Use the version control identity that the environment has. Do not make one up. If the environment has none, ask the owner.
