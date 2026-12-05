# Git hooks

The git hooks of this repository. The nix development shell in `flake.nix` sets `core.hooksPath` to this directory. Without the shell, run `git config core.hooksPath .githooks` once.

| File | Content |
| --- | --- |
| [`pre-commit`](pre-commit) | Stops a commit that adds a secret. |
