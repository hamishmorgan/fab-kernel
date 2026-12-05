# Instructions for agents

These instructions are for agents that help to develop the fab kernel.

**If you were told to bootstrap or update a fab, these instructions do not apply to you.** Stop reading this file. Read `kernel/KERNEL.md`, and read nothing outside `kernel/`.

## Before you start

1. Read [`README.md`](README.md) for the purpose of the project and its key concepts.
2. Read [`CONTRIBUTING.md`](CONTRIBUTING.md) for what we develop here, clauses, the layout, conventions, workflow, labels, review rules, and terms. Obey all of it.

This file adds rules and context for agents. It does not repeat the other documents.

## How to use this file

Each principle and each known problem below is a statement that a reviewer can check. A reviewer agent can grade a change against this file: for each principle, does the change obey it? For each known problem, does the change contain it?

A directory can have its own `AGENTS.md` with rules that apply only to that directory. Keep each rule at the highest directory where it applies, and do not repeat it lower down. Exception: never put an `AGENTS.md`, `CLAUDE.md`, or other agent-harness instruction file in `kernel/`. Bootstrap copies `kernel/` into each new fab. Some harnesses load such files automatically, so the bootstrap agent would get the rules for kernel development. `kernel/KERNEL.md` is the only entry point to the kernel.

## Context

This section gives the background for the principles below. Use it also for decisions that the principles do not settle.

### Why the kernel has no authority

Each person has different preferences, and those preferences decide how the whole factory works, not only its surface. Many of them change within months. So the kernel gives clauses of different strengths, and each fab's charter decides. The owner can keep the charter in step with the kernel, or take it somewhere completely different. Both are valid.

### Trust

The charter is the main source of trust in a fab. So the kernel recommends trust levels, and it recommends that the charter is a protected path at the highest level. A change to a protected path needs the owner's approval.

The reason: a factory that can change its own charter or gates makes them easier to pass, over time. This is not malicious. A weaker rule is often the shortest path to a passing result.

Proposals to weaken a rule are legitimate and welcome. The control is on who approves a change, not on the direction of the change. Keep these clauses clear and well argued. Do not make them rigid.

### The owner's preferences are not the kernel

The owner of this repository has strong preferences. They are **choices for the owner's own fab**. The kernel must make them possible. It must not make them recommended clauses unless a reason applies to most owners.

- **Little human review.** The owner wants a factory that needs less human review over time. Gates, verification, and the risk estimate get better, so that more changes merge without a human. Another owner can choose to review everything. The kernel supports both.
- **Low cost.** The owner pays personally, and company-scale token spend is not acceptable. The owner wants: flat-price subscriptions with a capped pay-per-use overflow; deterministic code for control flow, so that no tokens are spent on scheduling or bookkeeping; agent steps replaced with code early, most frequent steps first; and cost measured per merged change.
- **Rust** for components, and **Simplified Technical English** for documents.

### Why the kernel is strictly portable

- The kernel works in environments that nobody can predict, with any agent harness.
- Model providers restrict how their subscriptions are used. They forbid the use of subscription credentials outside their official tools. So the kernel does not depend on any one provider or tool.

## Principles

1. **Owner autonomy.** The kernel has no authority over a fab. The change does not stop an owner from changing any part of their fab, or from leaving the kernel. Where the kernel thinks a choice is unwise, it explains the risk. It does not prevent the choice.
2. **Weakest sufficient strength.** Each clause has the weakest strength that fits: open before default, default before recommended. Each clause states its reason.
3. **Portable kernel.** Nothing in `kernel/` names a specific tool, agent harness, or service.
4. **Evergreen.** The change obeys the evergreen convention in `CONTRIBUTING.md`. Each file states the permanent truth as far as we can tell. Records that belong to a time go in issues.
5. **Precise language.** A charter is a contract between the owner and the fab. Each clause says exactly one thing, and each term means exactly one thing. Precise means correct: the text says what is meant, no more and no less, with only one reading. Precise does not mean concrete or measurable. An abstract statement can be precise, for example "seniority is the largest scope that a person can reasonably be accountable for". A vague statement is never acceptable. Do not replace an intention with a measurable proxy. The value of a clause states its intention precisely, even if the value is abstract. A clause can also have indicators: concrete signals that usually agree with the value. The value is authoritative, and indicators are only evidence. Gates check indicators, and judgement applies the value. When an indicator and the value disagree, the value wins, and the disagreement is a friction report.
6. **Broad concepts first, and define before use.** This applies to every document, section, list, and table, and to code. Put the broadest and most important concepts first, and narrower concepts after the concepts that they depend on. Each concept refers only to concepts that the reader already knows. A short, plain introduction at the first use is sufficient, and the full definition can come later. A reference section, such as a table of terms, can be at the end of a document, but its entries obey the same order.
7. **One term for each concept.** The change uses the terms in `CONTRIBUTING.md`. A new term is added to the table in the same pull request.
8. **One authority for each concept.** The kernel defines its concepts. The README only summarises them. When a concept in the kernel changes, the summary in the README changes in the same pull request.
9. **One job for each component.** Each component has one job and a stated list of non-goals.
10. **Simplified Technical English.** Documents, commit messages, issues, and pull requests use short sentences, active voice, and consistent terms.
11. **Owner merges.** Agents never push to `main` and never merge. When a decision belongs to the owner of this repository, an agent opens a `decision` issue and continues with other work.

## Known problems

A reviewer checks that a change contains none of these:

- A status note, date, or word that belongs to a time, such as "currently", "for now", "new", "planned", or "not yet".
- A TODO comment, changelog entry, decision record, or other history in a file.
- A trial result, friction report, or plan in a file instead of an issue.
- A personal preference written as a recommended clause.
- A clause without its reason.
- A clause that says more than one thing, or that uses a term loosely.
- A vague clause: one with an unclear boundary, or more than one reading.
- A clause whose value is a measurable proxy that loses the intention.
- Guidance that stops an owner from changing their fab.
- A specific tool, harness, or service named in `kernel/`.
- A detailed definition in the README instead of in the kernel.
- A new term for a concept that already has a term, or one term used for two concepts.
- A concept that is used before the reader knows it, or a narrow concept before the broad concept that it depends on.
- A component that does more than one job.
- An agent-harness instruction file in `kernel/`.
- Rationale that exists only in a commit message.
