# Review

The review that the decision [`independent-review`](../../kernel/charter/independent-review.md) describes, as code. The CI workflow runs it for each push to a pull request, after the checks.

[`review.sh`](review.sh) starts one reviewer for each lens in [`lenses/`](lenses/), in parallel. One reviewer does not check every aspect at once, so each reviewer gets one lens. A reviewer gets the diff, the goal, and the repository, and only tools that read files. The review is clean when no reviewer has a finding.

The goal is the `## Goal` section of the pull request description. The reviewer does not get the rest of the description, because it contains the conclusions of the maker. If you do not agree with a finding, write your reason in the change, for example in a comment or in the file that the finding is about, and push. A new review reads it.

After five reviews with findings, the workflow adds the label `blocked`, and the maintainer decides.

To review a change before you push, check out its head, and run:

```sh
tools/review/review.sh origin/main HEAD goal.md
```
