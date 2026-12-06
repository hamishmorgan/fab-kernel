# Independent review

## Value

Each change passes its gates, and then gets a review, before it merges and before the owner reviews it. The reviewer is an agent or a person that did not make the change. The reviewer gets the change, its goal, and its inputs, but not the conclusions of the agent that made it. That agent fixes the findings, and the review repeats, up to a limit. The charter can set the limit. Without one, the limit is three reviews. Each finding that remains goes with the change.

## Reason

An agent does not find its own mistakes reliably, and its report about its own work is not sufficient evidence. A reviewer that gets the conclusions of the agent that made the change tends to agree with them. Gates find the mistakes that code can find, at less cost, so they run first. A limit stops a review that does not converge, and the findings that remain tell the owner where to look. Each review costs time and money, and the limit also bounds that cost.

## Indicators

- Each change has a record of its review findings, from a reviewer that did not make the change.
- Each finding is fixed, or goes with the change.
