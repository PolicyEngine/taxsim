# Reviewing pull requests: cheat sheet

How to look at a proposed change, ask about it, approve it and merge it.
Commands use the GitHub CLI (`gh`); every step can also be done on the website.

## Where to start

The pinned issue **#49 (Tracker)** lists every open pull request (PR) by topic,
the questions that need your decision, and the suggested merge order.

```bash
gh pr list                      # all open pull requests
gh pr list --search "NY"        # only those that mention NY
gh issue view 49 --web          # open the tracker in the browser
```

## Read a pull request

On the website, a PR has three tabs:

| Tab | What it shows |
|---|---|
| **Conversation** | What the change does, why (the form or statute it follows), test and census results, and all comments |
| **Files changed** | The exact lines: red is removed, green is added |
| **Checks** | The automatic build and tests on Linux, macOS and Windows: a green check means they passed |

```bash
gh pr view 2 --web              # open PR #2 in the browser
gh pr diff 2                    # the changed lines in the terminal
gh pr checks 2                  # did the build and tests pass?
```

## Try it on your machine

```bash
gh pr checkout 2                # switch to the PR's branch
tools/build.sh                  # compile
python3 tests/run.py            # run all test cases
build/taxsim < my_cases.csv     # run your own records
git switch main                 # go back when you are done
```

Each PR adds a small test case in `tests/cases/` that shows the change.

## Ask a question or comment

- **On one line:** in *Files changed*, hover over the line, click the blue **+**,
  type the comment, and click **Add single comment**.
- **On the whole PR:** type in the box at the bottom of *Conversation* and click
  **Comment**.
- From the terminal: `gh pr comment 2 --body "Why 25,000 and not 25,750?"`

We get a notification and answer in the same place.

## Approve or ask for changes

In *Files changed*, click **Review changes** (top right) and choose:

| Choice | Meaning |
|---|---|
| **Approve** | The change is right and can be merged |
| **Request changes** | Something must change first: say what in the box |
| **Comment** | A question or remark, without a decision |

From the terminal:

```bash
gh pr review 2 --approve
gh pr review 2 --request-changes --body "The 2023 value should be ..."
gh pr review 2 --comment --body "Looks right; one question below."
```

## Merge

Merge when the PR is approved and its checks are green:

- Website: **Merge pull request**, then **Confirm merge**.
- Terminal: `gh pr merge 2 --merge`

The branch is deleted automatically. Then update your copy:

```bash
git switch main
git pull
```

**Suggested order:** the 2021–2025 fixes (#1–#25), then the follow-up fixes
(#50–#74), then the 2026 PR (#46) last. If GitHub says a PR "has conflicts",
leave it and tell us: we update the branch.

## If you disagree with a fix

Say so on the PR, ideally with the form line or statute you read. You can also
close it with a comment (**Close pull request**). Nothing reaches `main`
without a merge, so a PR is always safe to discuss.

## Your own changes

See `doc/GITHUB.md`: new branch, change `src/`, build, test, push, and open a PR.
Then we review it the same way.
