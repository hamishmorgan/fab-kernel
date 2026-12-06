# Independent review

## Value

Each change passes its other gates, such as tests and lint, and then gets a review, before it merges and before the owner approves it. The reviewer is an agent or a person that did not make the change. The reviewer gets the change, its goal, and its inputs, but not the conclusions of the agent or person that made the change, and not the findings of earlier reviews. If a review has findings, the maker of the change fixes each one or records why not, and the review repeats, up to three reviews in total. Each finding of the last review that is not fixed is recorded with the change, with its reason.

## Reason

An agent does not find its own mistakes reliably, and its report about its own work is not sufficient evidence. A reviewer that gets the conclusions of the maker, or earlier findings, tends to agree with them. Other gates find the mistakes that code can find, at less cost, so they run first. Each review costs time and money. Three reviews let the reviewer check the fixes of the first findings twice, and stop a loop of reviews that does not end. The findings that remain tell the owner where to look.

## Indicators

- Each change has a record of its review findings, from a reviewer that did not make the change.
- Each finding is fixed, or is recorded with the change, with the reason why it is not fixed.
