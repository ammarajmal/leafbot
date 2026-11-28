# Process log

Every step taken to build LeafBot: the commands, what each one does, and what to check afterwards. Add a new section
for each step. The aim is that someone (including future me) can repeat the project from this page alone.

Format for each step: **Goal**, **Commands** (with purpose), **Result** (what I saw), **Learned**.

---

## Step 1 — Create the project and the GitHub repository (Day 1)

**Goal:** an empty but correct Python project under version control, published on GitHub, with a project board.

**Commands**

| Command | Purpose |
|---|---|
| `cd /mnt/space/adev/projects/active` | Go to the folder that holds my projects. |
| `mkdir leafbot && cd leafbot` | Create the project folder and enter it. `&&` runs the second command only if the first succeeded. |
| `git init -b main` | Start a git repository with `main` as the default branch. Git records every change so it can be reviewed or undone. |
| `uv init --package --python 3.12 .` | Create a Python *package* project here: `pyproject.toml`, `src/leafbot/__init__.py`, `README.md`, `.python-version`. (It made no root `.gitignore` because the folder was already a git repository; see Step 2.) `--package` makes it installable (src layout); `--python 3.12` pins the Python version. |
| `uv add --dev pytest ruff` | Add the test runner (pytest) and the linter/formatter (ruff) as **development** dependencies: needed to develop, not to run. Creates `.venv/` and `uv.lock`. |
| `mkdir -p docs/devlog docs/learning tests` | Folders for the daily log, learning notes and tests. `-p` creates parents and does not fail if they exist. |
| `uv run pytest` | Run the tests inside the project's environment. With no tests yet it reports "no tests ran": this proves the tooling works. |
| `git add -A` | Stage all new and changed files for the next commit. `.venv/` stayed out only because uv puts a `.gitignore` containing `*` inside `.venv/` itself. |
| `git commit -m "chore: initial project skeleton"` | Record a snapshot with a message. `chore:` is a Conventional Commits type for setup work. |
| `gh repo create leafbot --public --source . --push` | Create the repository on GitHub, set it as the `origin` remote, and push. **Publishing is visible to everyone.** |
| `gh auth refresh -s project` | Give the GitHub CLI the extra permission ("scope") needed for GitHub Projects. Needed once. |
| `gh project create --owner @me --title "LeafBot"` | Create the project board (Kanban) that will hold the issues. |
| *(browser)* Project → New view → Board | Columns: Todo, In progress, In review, Done. |

**Checks**

```bash
tree -L 3 -I .venv        # project layout (hidden files not shown; ls -a shows them)
git log --oneline         # the commit exists
git remote -v             # origin points to GitHub
gh repo view --web        # opens the repository in the browser
```

**Result:** repository https://github.com/ammarajmal/leafbot (public), first commit `2529a71`, board "LeafBot" created.

```
.
├── docs/{devlog,learning}
├── pyproject.toml
├── README.md
├── src/leafbot/__init__.py
├── tests/
└── uv.lock            (+ hidden: .git/, .venv/, .pytest_cache/, .python-version)
```

**Learned**
- `pyproject.toml` states what the project *needs*; `uv.lock` records exactly what was *installed*. Both are committed.
- The src layout (`src/leafbot/`) means tests import the installed package, not files that happen to be in the folder.
- Git's author email goes into every commit and is public on a public repository. To keep it private, use GitHub's
  noreply address: `git config user.email "<id>+<user>@users.noreply.github.com"` (shown under GitHub → Settings →
  Emails), and use the same address in `pyproject.toml`.

---

## Step 2 — Requirements (SRS) (Day 1)

**Goal:** a requirements document where every requirement has an ID, a priority, a measurable criterion and a
verification method, and is traced to the gate that verifies it.

**Commands**

| Command | Purpose |
|---|---|
| *(editor)* write `docs/SRS.md` | The requirements (see CONCEPTS.md §5). |
| `printf '.venv/\n__pycache__/\n.pytest_cache/\n.ruff_cache/\nruns/\ndata/\n*.pt\n' > .gitignore` | A root `.gitignore`: keep environments, caches, recordings (`runs/`, `data/`) and model weights (`*.pt`) out of git (NFR-14). |
| `git switch -c docs/srs` | Create and switch to a branch, so the change can be reviewed in a pull request before it reaches `main`. |
| `git add .gitignore docs/SRS.md README.md docs/learning/` | Stage only the files meant for this commit (never stage blindly). |
| `git commit -m "docs: requirements v0.1, readme, learning notes"` | Record the snapshot. |
| `git push -u origin docs/srs` | Upload the branch; `-u` remembers `origin` as its upstream, so later `git push` needs no arguments. |
| `gh pr create --fill` | Open a pull request from the branch into `main`; `--fill` takes the title and body from the commit. |
| `gh pr merge --squash --delete-branch` | After review: merge it as a single commit and delete the branch. |
| `git switch main && git pull` | Return to `main` and fetch the merged result. |

**Result:** *(fill in: PR number, what changed after review)*

**Learned:** *(fill in, in your own words)*

---

## Step 3 — Milestones and issues (Day 1) — *next*

**Goal:** turn the plan into trackable work: one milestone per increment (M0–M6), one issue per task, each citing the
requirement IDs it serves, all on the board.

Commands will be added when the step is done (`gh api` for milestones, `gh issue create`, `gh project item-add`).
