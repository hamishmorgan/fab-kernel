---
strength: recommended
---

# Facts that can be found again

## Value

The fab does not record a fact that an agent can find again by looking, for example which tools are installed, or the state of a project. An agent looks when it needs the fact. A decision is not such a fact: the fab records its decisions, for example in its charter.

## Reason

A record of a fact that can be found again becomes wrong when the fact changes, and nothing tells the reader. To look again costs little, and the result is correct.

## Indicators

- The fab contains no record of a fact about its environment, such as which tools or versions are installed. A version that the fab chose and pinned is a decision, not such a fact.
