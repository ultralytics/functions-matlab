# AGENTS.md

Shared MATLAB utility library with no entry point of its own; `agm2015`, `nudar`, `miniTimeCube`, `msvm`, `magellan`, `kinect`, and `ntc` load it with `addpath(genpath(...))`.

## Core Principles (CRITICAL)

**Less is more. The simplest solution is the best solution.** The action hierarchy for every change: **Delete > Replace > Add**.

1. **Solve at the owner**: Put behavior in the code path that owns or observes it. For fixes, never guard a symptom with a staleness check, initialization flag, skip-first-call branch, or `try/except` around broken logic; relocate the trigger and delete the wrong path. For features, extend the existing owner rather than creating a parallel abstraction.
2. **Search and reuse first**: Search the whole repository before creating a feature, component, helper, workflow, or utility. Reuse or adapt what exists, consolidate in-scope duplication in the shared owner, and delete duplicate paths. Three similar lines beat a helper nobody else calls.
3. **Delete and modify existing code before creating new code**: Bugfixes are net-negative by default unless deletion and relocation are demonstrably impossible. A new file must first prove it cannot fit cleanly in an existing owner.
4. **Keep scope minimal**: Implement only the simplest complete solution. Avoid impossible-state handling, speculative flags, compatibility shims, policy scaffolding, and unrelated cleanup. Tests are out of scope by default — rely on existing coverage and focused validation; only an uncovered, high-risk regression path justifies minimal new test code.
5. **Ship zero-regression, production-ready changes**: Understand what you remove instead of retaining broken code as insurance. Remove unused imports, functions, types, files, and comments; run relevant cleanup checks; and thoroughly debug and validate the changed owner. Do not break existing features or workflows unless the PR intentionally removes them with evidence.

**Review gate:** for every addition, the reviewer decides whether deleting or changing existing code would have fixed the problem instead — if it would, that is a blocking finding. A missing or thin PR description is never itself a finding.

NEVER push to `main`. NEVER force push. Always start work in a new git worktree (`git worktree add`) on a feature branch and open a PR — never edit the primary checkout directly, it may hold in-flight work.

## PR Workflow

After opening a PR:

1. Wait for the automated PR review and auto-format commit from Ultralytics Actions (`format.yml`), then pull and address every finding.
2. Review the full diff in-session against the Core Principles, performance, and the review gate above, then batch the fixes into one commit and push. After each round of bot or human commits, pull and resume the same reviewer on `<last-reviewed-sha>..HEAD` plus anything that delta could have invalidated. Repeat until the local head matches the live head.
3. Hand off or merge only on a clean final pass: one cold full-diff review returning LGTM with no findings, on a head that is still live at merge time.
4. Never fight other commits: Ultralytics Actions pushes auto-format and header commits, and multiple users may work on the same PR. `git pull --rebase` before pushing; never reset or revert commits you did not author.
5. After the PR merges, clean up: remove local worktrees and branches for it, then `git checkout main && git pull`.

## Commands

```matlab
addpath(genpath('/path/to/functions-matlab'))
fcnrange([0 0 0], [3 4 0]) % quick smoke test, returns 5
```

- There is no build or test suite and CI never runs MATLAB: `format.yml` runs Prettier (Markdown/YAML), codespell, and lychee link checks with `python: false`, and `cla.yml` checks CLA signatures. Verify MATLAB changes by running the affected entry point in MATLAB R2018a or newer.

## Pitfalls

- Every function here is public API for the downstream repos, which call it by name: keep names, argument order, and outputs backward compatible.
- `C/*.cpp` are MEX sources with committed macOS Intel binaries (`*.mexmaci64`) built by `C/fcnmexall.m`; a `.cpp` change needs its binary rebuilt, and other platforms must compile with `mex` themselves.
- `thirdparty/` is vendored upstream code (export_fig, matlab2gsheets, etc.); keep edits there to typo fixes. <!-- codespell:ignore thirdparty -->
- `msvm` ships its own, different `fcn2vintercept`, `fcnNvintercept`, and `fcnrotateB2W`, and `nudar` its own `fcnPREM` (used by `agm2015`); MATLAB resolves by path order (`addpath` prepends, so the folder added last wins), so changing these here can silently change those repos.
