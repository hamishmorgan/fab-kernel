# Checks

The checks for each change to this repository. Run all of them with `tools/check/all.sh`. CI runs the same script. If a tool is missing, the script gets it from the nix development shell in `flake.nix`.

Each check is an indicator. If a check blocks a change that it should not block, report it in a `friction` issue.

| File | Content |
| --- | --- |
| [`all.sh`](all.sh) | Runs all the checks. It also runs markdown lint, the link check, shellcheck, and gitleaks over the full git history. |
| [`kernel-structure.sh`](kernel-structure.sh) | Checks that `kernel/` contains only markdown files, and no agent instruction files. |
| [`evergreen.sh`](evergreen.sh) | Checks for words that mark status or time. It ignores text in double quotes or backticks. |
| [`charter.sh`](charter.sh) | Checks a charter against the format in `kernel/DECISIONS.md`. |
| [`test-charter.sh`](test-charter.sh) | Tests `charter.sh`. |
| [`testdata/`](testdata/README.md) | Data for the tests. |
