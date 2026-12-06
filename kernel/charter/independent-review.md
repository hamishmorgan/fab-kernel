# Independent review

## Value

Each change passes its other gates (checks that a change must pass, such as tests), and then gets a review, before it merges and before the owner approves it. The reviewer is an agent or a person that did not make the change. The reviewer gets the change, its goal, and its inputs, but not the conclusions of the agent or person that made the change, other than reasons in the change itself, and not the findings of earlier reviews.

Code, not the maker of the change, starts each review and records its findings. A change merges only after a review of its final version has no findings, or after the owner accepts it. If the maker does not agree with a finding, it writes its reason in the change, where the next reviewer reads it. After five reviews with findings, the change goes to the owner as blocked, with the findings of the last review. Until the fab has this code, the maker starts the reviews, and says so with the change.

## Reason

An agent does not find its own mistakes reliably, and its report about its own work is not sufficient evidence. A reviewer that gets the conclusions of the maker, or earlier findings, tends to agree with them. Other gates find the mistakes that code can find, at less cost, so they run first.

A maker that controls its own reviews stops them early, because each review costs it time and finds fault with its work. Trials show this: agents gave reasons not to repeat a review, or did not start one. Code does not stop early, and a record that the maker does not write is evidence. A reason in the change lets a new reviewer judge a disagreement without the earlier findings.

Each review costs time and money. Five is a limit on cost, not a measured value: it lets reviewers check the fixes more than once, and it stops a loop that does not end. The findings of the last review tell the owner where to look.
