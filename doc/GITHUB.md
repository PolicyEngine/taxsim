# GitHub cheat sheet for this repository

A short guide to the everyday steps. You need `git` and, for the optional
`gh` commands, the GitHub CLI (`brew install gh`, then `gh auth login`).

## The idea in one paragraph

`main` is the version everyone trusts. You never edit `main` directly.
For each change you make a **branch** (a private copy), edit and test it there,
**push** it to GitHub, and open a **pull request** (PR). The PR shows the
change, runs the build and tests on Linux, macOS and Windows, and lets someone
look at it. When it is good, it is **merged** into `main`.

## One-time setup

```bash
git clone https://github.com/PolicyEngine/taxsim.git
cd taxsim
git config user.name  "Daniel Feenberg"
git config user.email "you@nber.org"
```

## Every change, step by step

```bash
# 1. Start from an up-to-date main
git switch main
git pull

# 2. Make a branch with a short name that says what it is
git switch -c fix-ny-2026-rates

# 3. Edit the files in src/  (for example src/33ny.for)
#    A new subroutine or function also needs a row in tools/units.tsv:
#    its name, a tab and the file it is in. CI fails without it.

# 4. Build and test
tools/build.sh            # makes build/taxsim
python3 tests/run.py      # compares every test case with tests/expected

# 5. See what you changed
git status                # which files changed
git diff                  # the exact lines

# 6. Save the change (a "commit") with a message that says why
git add src/33ny.for
git commit -m "NY: 2026 tax rates from the 2026 IT-2105-I"

# 7. Send the branch to GitHub
git push -u origin fix-ny-2026-rates

# 8. Open a pull request (or use the link that git push prints)
gh pr create --fill
```

After step 8, GitHub builds and tests the branch. A green check means it
passed. If you push more commits to the same branch, the PR updates itself.

## When tests/run.py reports a change

`tests/run.py` fails when any output value differs from `tests/expected`, and
it lists every changed value. If every change is intended:

```bash
python3 tests/run.py --update
git add tests/expected
git commit -m "Update expected output for the NY 2026 rates"
```

If a change is not intended, it is a bug: fix the source first.

## Working in one taxsim.f

### Export a known version

Run these commands from the repository root. Replace `origin/main` with a tag
or commit if needed. The archive takes the source from that commit even if
you have local edits.

```bash
git fetch origin
base=$(git rev-parse --verify 'origin/main^{commit}')
mkdir -p build
work=$(mktemp -d build/exchange.XXXXXX)
git archive "$base" src | tar -x -C "$work"
export LC_ALL=C
cat "$work"/src/*.for > "$work/taxsim.f"
printf '%s\n' "$base" > "$work/commit.txt"
(cd "$work" && shasum -a 256 taxsim.f > taxsim.f.sha256)
echo "$work"
```

Keep the printed directory. Send `taxsim.f`, `commit.txt` and `taxsim.f.sha256`
together. Keep the original export and save the edited file as `returned.f`
in that directory.

### Check the return before replacing src/

Start with a clean working tree. In a new shell, set `work` to the directory
printed above. Check the original export and branch from the saved commit.
Stop if any command fails.

```bash
export LC_ALL=C
(cd "$work" && shasum -a 256 -c taxsim.f.sha256) &&
  git switch -c import-taxsim "$(cat "$work/commit.txt")" &&
  python3 tools/split.py "$work/returned.f" "$work/candidate" &&
  cat "$work"/candidate/*.for > "$work/rejoined.f" &&
  cmp "$work/returned.f" "$work/rejoined.f" &&
  python3 tools/split.py "$work/rejoined.f" "$work/second" &&
  diff -qr "$work/candidate" "$work/second"
```

For an intentional addition, removal or rename, update `tools/units.tsv`
by hand. Each row has a unit name, a tab and a
`.for` filename. Resolve duplicate definitions in the returned file.
Retry from the first split with fresh directory names. If `cmp` fails,
check whether the return changed the order of the units.

Review `diff -ru src "$work/candidate"` for the intended edits and any stray
debugging `write` statements. Once both checks pass and you accept the diff,
keep a backup as you replace the tree.

```bash
mv src "$work/before" && mv "$work/candidate" src
git status --short
python3 tests/test_split.py && tools/build.sh && python3 tests/run.py
```

Continue at step 5 above. Include any map changes in the same commit.

## Useful commands

| Task | Command |
|---|---|
| Which branch am I on? | `git branch --show-current` |
| Throw away my edits to one file | `git restore src/33ny.for` |
| Get the latest main into my branch | `git switch main && git pull && git switch - && git merge main` |
| See recent history | `git log --oneline -10` |
| See who changed a line | `git blame src/33ny.for` |
| List open pull requests | `gh pr list` |
| Look at someone's pull request | `gh pr checkout 12` then build and test |
| Merge a pull request (when it is green and reviewed) | `gh pr merge 12 --merge` |

## Good habits

1. **One topic per branch and per PR.** "NY 2026 rates" is one PR. "NY rates
   and the AL deduction" is two.
2. **Small commits with clear messages.** Say what changed and why, and cite the
   form or statute: "AL: 2021 deduction is the greater of Parts I and II
   (2021 Form 40 booklet p.31)".
3. **Build and run the tests before you push.**
4. **Pull before you start** (`git switch main && git pull`), so you work on
   the latest version.
5. **Never commit build output or debug files.** `build/` and `fort.8` are
   ignored on purpose.
6. **Do not force-push to `main`.** On your own branch it is fine if you know
   why.
7. **Keep `main` green.** Merge only when the checks pass.

## If something goes wrong

| Problem | What to do |
|---|---|
| "Your branch is behind" | `git pull` |
| A merge conflict | Open the file, keep the right lines between the `<<<<<<<` and `>>>>>>>` markers, delete the markers, then `git add file` and `git commit` |
| I committed to main by mistake | `git switch -c my-fix` (keeps the commit on a new branch), then `git switch main && git reset --hard origin/main` |
| I want to undo my last commit but keep the edits | `git reset --soft HEAD~1` |
| CI failed | Click "Details" next to the red X on the PR to see the log |

## Without the command line

For a small edit you can use the website: open the file on GitHub, click the
pencil icon, edit, and choose "Create a new branch for this commit and start a
pull request". GitHub then builds and tests it like any other PR.
