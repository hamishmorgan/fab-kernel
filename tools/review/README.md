# Review

The review that the decision [`independent-review`](../../kernel/charter/independent-review.md) describes, as code.

[`review.sh`](review.sh) starts one reviewer for each lens in [`lenses/`](lenses/), in parallel. A lens is one aspect of a change to check, such as the length of the text. One reviewer does not check every aspect at once. A reviewer gets the diff, the goal, and the repository, and only tools that read files. The reviewer marks each finding that blocks: a defect, not an improvement. The review is clean when each reviewer finishes and no finding blocks. Each push gets a new review, also a push that only fixes findings that do not block. The review does not fix findings, merge, or decide a blocked pull request.

The workflow [`review.yml`](../../.github/workflows/review.yml) runs the review for each push to a pull request, after the workflow `Checks` passes. It posts the findings as a comment, collapses its earlier review comments as outdated, and sets the commit status `Review`. GitHub runs the workflow, the review code, and the lenses from `main`, and the reviewer reads the rules, `CONTRIBUTING.md` and each `AGENTS.md`, also in a subdirectory, from `main`. So a pull request cannot change them for its own review. Other files that the rules refer to, such as `kernel/KERNEL.md`, come from the change.

The goal is the `## Goal` section of the pull request description. The reviewer does not get the rest of the description, because it contains the conclusions of the maker.

After five reviews with blocking findings, the workflow adds the label `blocked`, and the maintainer decides.

The workflow needs the secret `CLAUDE_CODE_OAUTH_TOKEN`, from `claude setup-token`, in the environment `review`. That environment allows only `main`, so a workflow on a branch cannot read the token. Pull requests from forks get no review, because GitHub does not give the workflow the pull request of a branch of a fork. The maintainer reviews them.

To review a change before you push, check out its head, and run:

```sh
tools/review/review.sh origin/main HEAD goal.md
```
