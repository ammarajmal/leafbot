# LeafBot

An autonomous robot that removes a selected leaf from a potted plant: it segments the plant's organs, selects one
target leaf, tracks it through gripper occlusion across three cameras, grasps it at the petiole, pulls it out and drops
it in a box, with no human input during the run.

It is built on low-cost hardware (an SO-101 arm, an Intel RealSense L515 and two RGB cameras) and documented step by
step as a learning project.

> **Status: Day 1 of 7, in development.** Nothing below is implemented yet unless the status table says so.
> Capabilities are labelled *proposed → implemented → tested → validated (on the rig) → demonstrated*.

<p align="center"><img src="docs/figures/so101_home_rig.jpg" width="620" alt="SO-101 arm, potted plant and cameras on the home rig"></p>
<p align="center"><sub>The LeafBot rig: SO-101 arm, a potted plant, an Intel RealSense L515 and two RGB cameras.</sub></p>

<table>
<tr>
<td width="55%"><img src="docs/figures/pilot_three_view_tracking.jpg" alt="Pilot run: target leaf tracked in three camera views"></td>
<td width="45%"><img src="docs/figures/so101_simulation.jpg" alt="Simulation of the SO-101 rig with four camera views"></td>
</tr>
<tr>
<td align="center"><sub>Pilot run on this rig (Nov 2026): the selected leaf tracked across the L515 and two RGB views</sub></td>
<td align="center"><sub>Simulation of the same rig with four camera views</sub></td>
</tr>
</table>

<sub>These images come from pilot experiments on this rig during my NORMAN internship; LeafBot rebuilds the full system step by step (see Status).</sub>

## What it does (planned pipeline)

```
cameras ─► segmentation ─► target selection ─► 3D grasp point ─► inverse kinematics ─► safety guard ─► arm
   │                                                                                                 │
   └──────────────── tracking + identity check during the approach ◄─────────────────────────────────┘
                                         │
                              success check ─► trial log (SQLite)
```

## Status

| Component | Requirement | Status |
|---|---|---|
| Project setup, CI | NFR-12 | in progress |
| Camera capture (L515, wrist, side) | FR-1 | proposed |
| Arm interface, forward kinematics | FR-2, FR-3 | proposed |
| Camera calibration | FR-4 | proposed |
| Segmentation (zero-shot, fine-tuned, from scratch) | FR-5, FR-16 | proposed |
| Grasp point | FR-7 | proposed |
| Inverse kinematics, safety guard, removal motion | FR-8, FR-9, NFR-1 | proposed |
| Autonomous executive, tracking, trial log | FR-10 to FR-14 | proposed |
| ROS 2 interface | FR-15 | proposed |

## Hardware

| Part | Role |
|---|---|
| SO-101 arm (5 joints + gripper) | manipulator |
| Intel RealSense L515 | main RGB-D camera, fixed |
| Wrist camera (RGB) | close view near the grasp |
| Logitech C922 | side view of the petioles |
| PC, Ubuntu, NVIDIA RTX 4070 | perception and control |

## Install (hardware-free tests)

Requires [uv](https://docs.astral.sh/uv/) and Python 3.12.

```bash
git clone https://github.com/ammarajmal/leafbot.git
cd leafbot
uv sync            # creates .venv with the exact versions from uv.lock
uv run pytest      # runs the tests; no hardware needed
```

## Documentation

| Document | Content |
|---|---|
| [docs/SRS.md](docs/SRS.md) | Requirements (functional, non-functional), verification and traceability |
| [docs/learning/PROCESS_LOG.md](docs/learning/PROCESS_LOG.md) | Every step taken, with the commands and why |
| [docs/learning/CONCEPTS.md](docs/learning/CONCEPTS.md) | Concepts used: Python packaging, uv, requirements, development models |
| docs/devlog/ | Daily log: what was built, the measured result, what failed |

## Development process

V-model with daily increments: each increment has a measurable gate (see SRS §8) that must pass before the next
starts. Work is tracked on a GitHub Project board; every change goes through a pull request with automated checks.

## Limitations (version 1)

Artificial leaves only; one plant; classical (not learned) control; results from one home rig.

## Licence

To be chosen before the first release.
