# Trials

A trial tests one version of the kernel: an agent bootstraps a trial fab from it, with fixed answers, and the result becomes a `trial` issue.

Run a trial with `tools/trial/run.sh [kernel ref]`. The ref must be on GitHub, because the agent gets the kernel from there. Use `--no-issue` to see the report without an issue. The comments in `run.sh` describe the environment variables.

An update trial tests sync on a fab that already has a charter: `tools/trial/run.sh --from <base ref> [kernel ref]`. An agent bootstraps the fab from the base ref. Then the script acts as the owner: it accepts the proposal, changes one decision that the kernel also changes, and deletes one that the kernel does not change. Then a second agent syncs the fab with the kernel ref, and the report checks that the owner's changes are kept.

## Clean trials

By default, a trial is clean, so that it tests the kernel and not the setup of one person:

- The agent gets an empty agent config: no personal instructions, memory, plugins, settings, hooks, or MCP servers.
- git has no personal config, and the commit identity is "Trial owner".
- A sandbox makes the host read-only, except for the trial directory and a private `/tmp`. It hides the home directories and the runtime directories of users, where keys, tokens and agent sockets are.
- The agent gets no GitHub token.
- The report checks that the agent loaded no personal context.

A clean trial needs an agent token. Make it once with `claude setup-token`. Then add this line to `.env` in the repository root, and make the file private with `chmod 600 .env`. Git ignores `.env`.

```text
FAB_TRIAL_OAUTH_TOKEN=<the token>
```

Clean trials use one fixed model, so that trials can be compared. `FAB_TRIAL_MODEL` chooses another one.

To test the kernel with the setup of the current user instead, use `--as-owner`.

The agent runs without permission prompts, as the current user, with network access. So a trial runs only a commit that is on a branch of this repository, and not a commit from a fork. Run trials only on a machine where that is acceptable.

| File | Content |
| --- | --- |
| [`run.sh`](run.sh) | Runs one trial, checks the trial fab, and writes the report. |
| [`answers.md`](answers.md) | The fixed answers of the owner for each trial. |
