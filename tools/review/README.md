# Review

The review that the decision [`independent-review`](../../kernel/charter/independent-review.md) describes, as code.

[`review.sh`](review.sh) starts one reviewer for each lens in [`lenses/`](lenses/), in parallel, because one reviewer does not check every aspect at once. A reviewer gets the diff, the goal, and the repository, and only tools that read files. The review is clean when no reviewer has a finding.

The workflow [`review.yml`](../../.github/workflows/review.yml) runs the review for each push to a pull request, after the workflow `Checks` passes. It posts the findings as a comment, and sets the commit status `Review`. GitHub runs the workflow, the review code, and the lenses from `main`, so a pull request cannot change them for its own review. The reviewer reads the rules, such as the checklist in `AGENTS.md`, from the change. A change to this directory takes effect after it merges.

The goal is the `## Goal` section of the pull request description. The reviewer does not get the rest of the description, because it contains the conclusions of the maker.

After five reviews with findings, the workflow adds the label `blocked`, and the maintainer decides.

The workflow needs the repository secret `CLAUDE_CODE_OAUTH_TOKEN`, from `claude setup-token`. Pull requests from forks get no review, because GitHub does not give the workflow the pull request of a branch of a fork. The maintainer reviews them.

To review a change before you push, check out its head, and run:

```sh
tools/review/review.sh origin/main HEAD goal.md
```
