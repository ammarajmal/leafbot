# LeafBot — Software Requirements Specification

| | |
|---|---|
| Version | 0.1 (draft) |
| Date | 2026-11-27 |
| Status | Draft: rows are proposed until reviewed; changes after approval are recorded in §9 |

## 1. Purpose and scope

LeafBot is a low-cost robot system that **autonomously removes a selected leaf from a potted plant**. It finds the
plant's organs in camera images, selects one target leaf, computes the grasp point on that leaf's petiole, keeps track
of the same target while the gripper approaches and hides it, grasps the petiole, twists, pulls it out and drops it in a
box. No person gives input between the start command and the end of the run.

In scope (version 1):
- one SO-101 arm, three cameras, one potted plant with artificial leaves whose petioles are inserted into the soil;
- classical control: perception → 3D grasp point → inverse kinematics → scripted motion with a safety guard;
- three segmentation approaches compared on the same held-out data;
- logging of every trial for evaluation.

Out of scope (version 1): removing real (living) leaves; learned policies (planned for version 2); several plants;
moving the plant; any proprietary third-party data.

## 2. Definitions

| Term | Meaning |
|---|---|
| Target | The one artificial leaf selected for removal in a trial |
| Petiole | The stalk joining the leaf blade to the stem or soil; the grasp is made on it |
| Petiole base | The point where the petiole enters the soil |
| Grasp point | Point on the petiole, a fixed height above the petiole base, where the jaws close |
| Base frame | Coordinate frame fixed to the robot's base; all 3D positions are given in it (metres) |
| Trial | One attempt to remove one target, from the start command to the outcome |
| Identity loss | No camera can confirm that the tracked object is still the target |
| Held-out | Data or poses not used to fit the model or calibration being evaluated |

## 3. System context

| Item | Description |
|---|---|
| Arm | SO-101 (5 joints + gripper, Feetech STS3215 servos), controlled from the PC over USB |
| Main camera | Intel RealSense L515, RGB-D, fixed, viewing the plant from above at an angle |
| Wrist camera | RGB camera on the gripper, moves with the arm |
| Side camera | Logitech C922, RGB, fixed, viewing the plant from the side |
| Computer | Ubuntu PC with an NVIDIA RTX 4070 (12 GB) |
| Plant setup | Real potted plant + artificial leaves with petioles inserted into the soil; a drop box beside the pot |
| Operator | Starts a run with one command; keeps the power switch within reach; does not intervene during the run |

## 4. Functional requirements

Priority uses MoSCoW (Must / Should / Could / Won't for this version). Verification: **T** = automated test,
**M** = measurement on the rig, **I** = inspection, **D** = demonstration.

| ID | Priority | Requirement | Verification |
|---|---|---|---|
| FR-1 | Must | The system captures time-stamped frames from all three cameras: RGB and aligned depth from the L515, RGB from the wrist and side cameras. | T, D |
| FR-2 | Must | The system reads the arm's joint angles and commands joint positions and the gripper. | T, D |
| FR-3 | Must | The system computes the gripper pose in the base frame from the joint angles (forward kinematics). | T, M |
| FR-4 | Must | The system estimates and stores the pose of each camera relative to the robot (fixed cameras: camera→base; wrist camera: camera→gripper), with its held-out error. | T, M |
| FR-5 | Must | The system segments each artificial leaf, its petiole, and each real leaf in the main-camera image. | M |
| FR-6 | Must | The system selects exactly one target among the artificial leaves using a fixed, documented rule, and never selects a real leaf. | T, M |
| FR-7 | Must | The system computes the target's grasp point and approach direction in the base frame. | M |
| FR-8 | Must | The system plans joint motions to reach the grasp point (inverse kinematics) and rejects unreachable targets. | T |
| FR-9 | Must | The system executes the removal sequence: approach, close, twist, pull, move to the drop box, open. | D |
| FR-10 | Must | The system decides after each trial whether the removal succeeded, using at least two independent signals (e.g. gripper load and the main-camera view after removal). | M |
| FR-11 | Should | During the approach, the system tracks the target in the camera images and reports in each frame which cameras confirm it, or that it is hidden or lost. | M |
| FR-12 | Must | When the target's identity is lost, or perception is missing or ambiguous, the system holds or retracts and does not grasp. | T, D |
| FR-13 | Must | The system records every trial: inputs, decisions, outcome, failure stage, timings, software version and calibration used. | T, I |
| FR-14 | Must | One command runs a full session that removes targets one after another until none is left or a stop condition occurs. | D |
| FR-15 | Should | The system provides the same functions through ROS 2 interfaces (topics, a service for detection, an action for removal, transforms). | T, D |
| FR-16 | Should | The segmentation component can be switched between at least three implementations (zero-shot, fine-tuned, trained from scratch) without changing other components. | T |
| FR-17 | Could | The system estimates the target's 3D position by triangulation from the main and side cameras. | M |
| FR-18 | Won't (v1) | A learned policy (e.g. ACT) performs the removal. | — |

## 5. Non-functional requirements

| ID | Category | Priority | Requirement | Verification |
|---|---|---|---|---|
| NFR-1 | Safety | Must | No arm command reaches the motors without passing the safety guard: joint limits, workspace box, speed limit, and a keep-out zone around the main stem. The guard rejects 100 % of injected invalid commands. | T |
| NFR-2 | Safety | Must | Autonomous motion runs only with the operator present and the power switch within reach; speeds stay capped until the I4 gate is passed. | I |
| NFR-3 | Accuracy | Must | Main-camera depth on a flat board at 0.30–0.45 m: plane-fit residual ≤ 3 mm (standard deviation). | M |
| NFR-4 | Accuracy | Must | Forward kinematics vs. ruler measurement: ≤ 10 mm at 5 poses. | M |
| NFR-5 | Accuracy | Must | Calibration of each fixed camera: leave-one-out error ≤ 8 mm over ≥ 15 distinct poses; a decoy (shuffled correspondences) gives an error at least 5× larger. Wrist camera: ≤ 8 mm. | M |
| NFR-6 | Accuracy | Must | Segmentation on ≥ 30 held-out images: leaf IoU ≥ 0.6; petiole-base error ≤ 15 px (median); 0 targets reported on images without artificial leaves. | M |
| NFR-7 | Accuracy | Must | Grasp point vs. measured petiole base (10 petioles): median 3D error ≤ 10 mm, maximum ≤ 20 mm. | M |
| NFR-8 | Performance | Must | Removal success ≥ 14 of 20 autonomous attempts (4 rounds × 5 leaves, new positions each round), reported with a 95 % Wilson confidence interval. | D, M |
| NFR-9 | Selectivity | Must | 0 real leaves damaged or removed and 0 grasps of a non-selected leaf over the acceptance test. | D |
| NFR-10 | Performance | Should | Median time per removed leaf ≤ 90 s. | M |
| NFR-11 | Reproducibility | Must | Every result can be traced to a software version (git commit), calibration version and model version; results are regenerated by a documented command. | I |
| NFR-12 | Maintainability | Must | Core logic runs and is tested without hardware or ROS; automated tests and lint run on every pull request (CI) and must pass before merging. | T, I |
| NFR-13 | Maintainability | Must | Components communicate through typed data contracts with SI units; the camera, arm and segmentation implementations are replaceable. | I |
| NFR-14 | Data | Must | Raw recordings, labelled data and model weights are kept out of git; their location and checksums are recorded. | I |
| NFR-15 | Privacy / legal | Must | The public repository contains only data recorded on this rig; images show no people. | I |
| NFR-16 | Usability | Should | A new user can install the software and run the hardware-free tests with the commands in the README. | D |

## 6. Assumptions and constraints

- Artificial leaves have petioles at least 3 mm thick and stand roughly upright in the soil.
- The force needed to pull a petiole out is within what the gripper and servos can apply (measured on Day 1).
- The plant and the cameras do not move during a session; any camera move requires recalibration.
- The SO-101 has 5 joints, so the gripper cannot reach every orientation: the grasp is specified by position and
  approach direction only.
- The L515 is a discontinued product: its driver version is pinned.

## 7. Risks

| Risk | Effect | Mitigation |
|---|---|---|
| Thin petioles return few depth pixels | Wrong 3D grasp point | Intersect the camera ray with the fitted soil plane |
| Arm positioning error of 5–10 mm | Missed grasp | Gripper closes across the petiole; one re-perception attempt |
| Pull force too high | Leaf not removed | Measure early; shallower insertion; twist before pulling |
| Not enough labelled images | Poor segmentation | Labelling with model assistance; zero-shot baseline |
| Schedule (one week) | Missing features | Gates per increment; "Should/Could" items move to version 2 |

## 8. Traceability to verification (V-model)

| Increment / gate | Requirements verified |
|---|---|
| I0 Rig bring-up | FR-1, FR-2, FR-3, NFR-3, NFR-4, NFR-12 |
| I1 Calibration | FR-4, NFR-5 |
| I2 Segmentation | FR-5, FR-6, FR-16, NFR-6 |
| I3 Grasp point | FR-7, NFR-7 |
| I4 Motion and safety | FR-8, FR-9, FR-10, NFR-1, NFR-2 |
| I5 Autonomy | FR-11, FR-12, FR-13, FR-14, FR-15 |
| I6 Acceptance | NFR-8, NFR-9, NFR-10, NFR-11, NFR-14, NFR-15, NFR-16 |

## 9. Change log

| Version | Date | Change |
|---|---|---|
| 0.1 | 2026-11-27 | First draft |
