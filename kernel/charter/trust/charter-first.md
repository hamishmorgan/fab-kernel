---
strength: recommended
---

# Charter first

## Value

Each agent that works in the fab reads the charter before it changes anything. Each agent harness that the fab uses loads an instruction that tells the agent to do this.

## Reason

An agent obeys only the rules that it has read. An instruction that the agent harness loads works for each agent, also for an agent that the fab adds later.

## Indicators

- Each agent harness that the fab uses loads an instruction that points to the charter.
