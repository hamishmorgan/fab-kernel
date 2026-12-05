# Trials

A trial tests one version of the kernel: an agent bootstraps a trial fab from it, with fixed answers, and the result becomes a `trial` issue.

Run a trial with `tools/trial/run.sh [kernel ref]`. The ref must be on GitHub, because the agent gets the kernel from there. Use `--no-issue` to see the report without an issue. The comments in `run.sh` describe the environment variables.

The agent runs without permission prompts, as the current user. Run trials only on a machine where that is acceptable.

| File | Content |
| --- | --- |
| [`run.sh`](run.sh) | Runs one trial, checks the trial fab, and writes the report. |
| [`answers.md`](answers.md) | The fixed answers of the owner for each trial. |
