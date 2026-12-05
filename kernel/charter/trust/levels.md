---
strength: recommended
---

# Trust levels

## Value

Each path in each project of the fab has a trust level. The charter defines the trust levels, and the approval that each one requires. The highest level is `protected`, for the paths in the clause `trust/protected-paths`. The lowest level is `standard`, and the clause `trust/merges-without-owner` decides which of its changes need the owner's approval. The owner can add levels between them, with new clauses. A higher trust level requires more approval. A change to paths at different trust levels needs the approval of the highest level.

Each project has one trust record, at its root. The trust record is a list of rules. Each rule gives a path pattern and a trust level. If more than one rule matches a path, the highest trust level applies. A path that no rule matches has the lowest trust level. Code can read the trust record. It gives only the names of trust levels, not the approval that each one requires: that is in the charter. If the protection mechanism has a configuration that names paths, that configuration is the trust record.

## Reason

Changes carry different risks. If all changes need the same approval, the owner either reviews many low-risk changes, or gives the most important paths too little protection.

A trust record that code can read lets gates check each change. With the highest level for overlaps, the order of the rules does not matter, and a new rule cannot make a path less protected. A second list of paths, next to the configuration of the protection mechanism, becomes different from it, and nothing tells the owner.

## Indicators

- Each project has a trust record at its root.
- Each merged change has the approval that the highest trust level of its paths requires.
