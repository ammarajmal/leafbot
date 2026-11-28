# Concepts

Notes on every concept used in this project, written to be re-read. Each section: **what it is**, **why it matters
here**, and **check yourself** questions. Later sections (camera model, calibration, segmentation, kinematics …) are
added as the project reaches them.

---

## 1. Python projects and packages

**Module:** one `.py` file. **Package:** a folder of modules with an `__init__.py`, importable as `import leafbot`.
**Distribution:** a package bundled for installation (a *wheel*, `.whl`), which is what `pip`/`uv` install.

**src layout** — the code lives in `src/leafbot/`, not `leafbot/` at the top level. Python always adds the current
folder to its import path; with a top-level `leafbot/`, tests would import the folder directly, even if the package
installs wrongly. With `src/`, tests can only import the *installed* package, so packaging mistakes show up at once.

**Virtual environment (`.venv/`)** — a private folder with its own Python and packages for one project, so projects
cannot break each other's dependencies. It is never committed (it is machine-specific and large); it is rebuilt from the
lock file.

**Entry point** — `[project.scripts] leafbot = "leafbot:main"` makes a `leafbot` terminal command that calls the
function `main` in the `leafbot` package.

Check yourself: Why does the src layout catch a missing file in the package? Why is `.venv/` in `.gitignore`?

---

## 2. `pyproject.toml` and TOML

**TOML** (Tom's Obvious Minimal Language) is a configuration format: `key = value`, `[tables]` for sections, `[[arrays
of tables]]`, strings in quotes, lists in `[ ]`. It is easier to read than JSON and stricter than YAML.

**`pyproject.toml`** is the standard single file describing a Python project (PEP 518, 621):

| Table | Meaning |
|---|---|
| `[project]` | name, version, description, `requires-python`, runtime `dependencies` |
| `[project.scripts]` | terminal commands (entry points) |
| `[build-system]` | which tool builds the wheel (`uv_build` here; others: hatchling, setuptools) |
| `[dependency-groups]` | development-only dependencies, e.g. `dev = ["pytest", "ruff"]` (PEP 735) |
| `[tool.<name>]` | settings for tools, e.g. `[tool.ruff]`, `[tool.pytest.ini_options]` |

**Version specifiers:** `>=9.2.0` (at least), `<0.12.0` (below), `~=1.4` (compatible: ≥1.4, <2.0), `==1.4.2` (exact).

Check yourself: Which table would you edit to add NumPy as a runtime dependency? Where do ruff's settings go?

---

## 3. uv, and the lock file

**uv** is a fast Python project manager (Astral, written in Rust). One tool replaces `pip`, `venv`, `pip-tools`,
`pyenv` and parts of `poetry`.

| Command | Does |
|---|---|
| `uv init --package` | create a project (pyproject, src layout) |
| `uv add numpy` / `uv add --dev pytest` | add a runtime / development dependency, update the lock, install |
| `uv remove numpy` | remove it |
| `uv sync` | make `.venv` exactly match `uv.lock` (adds and removes packages) |
| `uv run <cmd>` | run a command inside the project environment (syncs first if needed) |
| `uv lock` | recompute the lock file without installing |
| `uv python install 3.12` | install a Python version |

**Lock file (`uv.lock`)** — records the *exact* version and hash of every package, including dependencies of
dependencies (the full *dependency tree*). `pyproject.toml` says "pytest ≥ 9.2"; the lock says "pytest 9.2.0 with
this hash". Committing it makes every machine and CI run identical code: **reproducibility**. You never edit it by hand.

**Why not conda?** conda is good for non-Python binaries (CUDA, ROS). uv is faster and standards-based for pure Python
projects. This project uses uv for its own code; system pieces (ROS 2, camera drivers) come from the system.

Check yourself: A colleague's tests pass and yours fail with the same code. Which file do you compare first?

---

## 4. Git, GitHub and project management

| Concept | Meaning |
|---|---|
| Commit | a snapshot of the files with a message; identified by a hash (`2529a71`) |
| Branch | a movable line of commits; work happens on a branch, not on `main` |
| Remote (`origin`) | the copy on GitHub |
| Pull request (PR) | a request to merge a branch into `main`; the place for review and automatic checks |
| CI (continuous integration) | automated checks (tests, lint) run by GitHub Actions on every PR |
| CD (continuous delivery) | automated release packaging; here: tagged releases with notes |
| Issue | one unit of work, with a description and acceptance criterion |
| Milestone | a group of issues with a due date: here one per increment (M0–M6) |
| Project board | Kanban view of issues: Todo → In progress → In review → Done |

**Conventional Commits:** `type(scope): subject`, e.g. `feat(calib): add Kabsch solver [FR-4]`. Types: `feat` (new
capability), `fix`, `docs`, `test`, `refactor`, `chore` (setup), `ci`. Citing the requirement ID links code to the SRS.

**Semantic versioning:** `MAJOR.MINOR.PATCH`. Increase MAJOR for incompatible changes, MINOR for new features, PATCH
for fixes. The first release here is `v0.1.0`; 0.x means "not stable yet".

**Kanban rule:** limit work in progress. One issue "In progress" at a time; finish (merged, verified) before starting
the next.

Check yourself: Why work on a branch and merge through a PR when you are the only developer?

---

## 5. Requirements engineering and the SRS

**SRS (Software Requirements Specification)** — the document that says *what* the system must do and *how well*, not
*how*. It is the contract that design, code and tests are checked against (IEEE 830 / ISO/IEC/IEEE 29148).

**Requirements process:** elicitation (gather needs: the questions asked before planning) → analysis (resolve
conflicts, check feasibility) → specification (write the rows) → validation (are these the right requirements?) →
management (change log, traceability).

**Functional requirement (FR)** — a behaviour or function: "The system computes the grasp point in the base frame."
**Non-functional requirement (NFR)** — a quality or constraint on that behaviour: accuracy, speed, safety, reliability,
maintainability, usability, privacy. "Grasp point error ≤ 10 mm (median)."

**A good requirement is:** necessary, unambiguous, *measurable* (a number or a yes/no test), feasible, traceable (has an
ID), and free of design ("use SAM 2" is a design decision, not a requirement).

**MoSCoW prioritisation:** **M**ust (the product fails without it), **S**hould (important, not vital), **C**ould
(nice to have), **W**on't (agreed as out of scope for this version — writing it down prevents scope creep).

**Verification methods:** Test (automated), Measurement (on the rig), Inspection (reading code or documents),
Demonstration (show it working).

**Verification vs validation:** *Verification* — did we build the system right (does it meet the SRS)? *Validation* —
did we build the right system (does it solve the real need)?

**Traceability matrix** — a table linking each requirement to the design element and test that cover it (SRS §8).
It answers "which test proves FR-7?" and "what breaks if FR-7 changes?".

Check yourself: Is "the robot should be fast" a requirement? Rewrite it so it can be verified.

---

## 6. Software development life-cycle (SDLC) models

| Model | How it works | Strength | Weakness |
|---|---|---|---|
| **Waterfall** | Requirements → design → implementation → testing → deployment, each phase once, in order | Simple, clear documents | Testing comes last: errors in requirements are found when they are most expensive |
| **V-model** | Waterfall bent into a V: each specification level on the left is paired with a test level on the right (requirements ↔ acceptance test, architecture ↔ integration test, module design ↔ unit test) | Tests are planned with the requirements; strong traceability; standard in safety-critical and automotive work (ISO 26262) | Rigid if run once for the whole project |
| **Incremental** | The system is built in slices; each slice goes through the full cycle and adds working capability | Something works early; risk is spread | Needs a sound architecture up front |
| **Spiral** | Repeated cycles of plan → risk analysis → build → evaluate | Explicit risk handling | Heavy for small projects |
| **Agile / Scrum** | Short sprints (1–4 weeks), backlog, daily stand-up, review and retrospective | Adapts to change; frequent feedback | Less up-front documentation; harder for hardware and safety |
| **Kanban** | Continuous flow on a board with work-in-progress limits | Lightweight, visual | No built-in planning rhythm |

```
 Requirements (SRS) ─────────────────────────────── Acceptance test (20 trials)
      Architecture (SAD) ───────────────────── System / integration test
            Module design ──────────────── Unit tests
                      Implementation (code)
```

**Why this project uses a V-model with daily increments:**
1. **It is a robot that moves near a plant:** safety and accuracy requirements must be verified, not assumed. The
   V-model forces a test for every requirement, planned before the code.
2. **Hardware dependencies are sequential:** calibration needs working cameras; grasping needs calibration. Each
   increment's output is the next increment's input, which is the V's left-to-right order.
3. **Increments limit the risk of a one-week schedule:** each day ends with a measured gate (SRS §8). If a gate fails,
   the problem is found on that day, not on Day 7 as in a pure waterfall.
4. **It is what industry expects** for robotics and safety-related software, so it is worth learning on a real project.

Kanban (the GitHub board) is used inside each increment to manage the daily tasks.

Check yourself: In the V-model, which test checks the architecture? Why does a gate per increment reduce the risk
compared with one V for the whole week?
