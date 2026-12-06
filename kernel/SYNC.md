# Sync

This task syncs the charter of a fab with one kernel version. Bootstrap does it once, to make the first charter. A fab that tracks the kernel does it again for each new kernel version.

The owner is not present. The result of this task is a proposal: one change to the fab that the owner reviews later, and accepts or rejects. The charter is a protected path, so the decisions about trust levels and protected paths apply to this task as to each change.

## Goal

The proposal:

- contains each change from the kernel version, combined with the owner's earlier changes
- changes none of the owner's changes, except where the proposal shows the change
- gives each open decision an answer from a source that the owner gave, or leaves it open
- gives the fab the files that two decisions need: the instructions of `charter-first`, and the trust record of `trust-levels`
- sets the `kernel` field of the charter to the kernel version
- tells the owner what to review

This task needs judgement. The steps give the inputs and the checks, not each choice.

## Rules

- **Use the answers that the owner already gave.** The owner can give answers in the prompt, in files, in earlier conversation, or in any other place. Give the source of each answer in the proposal.
- **Do not suggest answers.** For an open decision without an answer, give its question and its factors, but no answer and no preference.
- **Do not record what you can find again by looking**, for example which tools are installed. The decision `derivable-facts` gives the reason.
- **Do not wait for the owner.** When a choice belongs to the owner, do not make it. Put it in the proposal. Stop only when you cannot make a proposal at all, and say why.

## Inputs

- **Base:** the kernel charter at the version in the `kernel` field of the fab charter. If the fab has no charter, the base is empty.
- **New:** the kernel charter at the version to sync with. Get it as [Get the kernel](KERNEL.md#get-the-kernel) says.
- **Current:** the charter of the fab. If the fab has no charter, it is empty.

The change from base to new is what the kernel changed. The change from base to current is what the owner changed.

## Steps

1. **Combine the changes.** Apply the kernel changes to the current charter, and keep the owner's changes. Where the kernel and the owner changed the same decision, write a combined version, and keep the owner's version and the kernel's version for the proposal. If the kernel deleted a decision that the owner changed, keep the decision, and put the deletion in the proposal.
2. **Answer the open decisions.** In charter order, for each open decision that has no answer, and each answered open decision whose `Question` or `Factors` changed:
   1. If a source that the owner gave has the answer, write it as the `Value`, and the owner's reason as the `Reason`.
   2. Otherwise, leave the decision without a `Value`. If a factor is about the environment, look at the environment, and put what you find in the proposal.
3. **Make the files that `charter-first` and `trust-levels` need.** For each agent harness that the fab uses, make sure that it loads the instructions of `charter-first`. Make sure that the fab has a trust record, and that its rules give the paths in `protected-paths` the level `protected`. Do not set up the protection mechanism.
4. **Check and review.** Make sure that the charter follows [`DECISIONS.md`](DECISIONS.md), and that the files from step 3 exist. Then get the review that the decision `independent-review` describes. Use the decision in the current charter, because the owner has not accepted the charter from step 1. If the current charter is empty, use the charter from step 1. The goal of this task is the goal of the review, and the three inputs are its inputs. If the charter that you use has no such decision, or you cannot get the review, say so in the proposal, so that the owner reviews with more care.
5. **Propose the change.** Make one change to the fab that the owner can review, and accept or reject as a whole. Do not make it part of the accepted history of the fab yourself. Use the version control identity that the environment has. Do not make one up. If the environment has none, stop, and say so. Put the description of the proposal with the change, where the owner reviews it. Do not put it in a file of the fab, because it describes one change, and it is not correct after the owner accepts or rejects that change. The description tells the owner:
   - each change to the charter, with its reason
   - each decision where you combined changes, with the owner's version and the kernel's version
   - each answer that you found, with its source
   - each open decision without an answer, with its question and its factors
   - each answer that makes an indicator of a decision false, with that indicator
   - each change to the files from step 3
   - each review finding that remains, or why no review was done

The owner can change the proposal before accepting it, for example to answer an open decision, or to reject one change. The `kernel` field names the new version also when the owner rejects changes, so that the next sync does not propose them again.
