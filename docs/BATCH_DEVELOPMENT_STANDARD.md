# GALATAMA — Batch Development Standard

**Status:** Active working standard  
**Repository:** `kalaposadmin-oss/galatama-godot`  
**Working branch:** `codex/architecture-refactor`  
**Engine:** Godot 4.8  
**Production policy:** No merge to `main` or production deployment without explicit user approval.

## 1. Why the workflow changes

The previous asset-preview cycle made a small code change, exported, deployed, and inspected repeatedly. This creates avoidable overhead. From now on, implementation is grouped into complete, bounded milestones. Build and preview happen at milestone boundaries rather than after every file.

The goal is fewer cycles, not lower quality or weaker verification.

## 2. Roles and actual delivery path

- **User:** approves scope, reviews milestone preview, decides whether a milestone is accepted.
- **ChatGPT:** turns discussion into precise specifications, maintains constraints, reviews evidence and prepares the next batch.
- **Codex:** performs repository inspection, implementation, tests, export and branch commits using the connected development environment.
- **GitHub:** canonical source repository and branch history.
- **Godot 4.8:** project import, editor/runtime validation, rendering and Web export.
- **Development Preview hosting:** serves a milestone build for browser review on desktop and mobile.

The exact build/hosting mechanism must be verified from the current repository workflow and connected hosting configuration. Do not assume every commit automatically publishes a preview.

## 3. Standard batch lifecycle

### Phase A — Inspect and plan
1. Confirm repository, branch, HEAD commit and clean/dirty working tree.
2. Inspect current project and relevant implementation; do not rely on stale audit notes.
3. Define the batch boundary, outputs, dependencies and acceptance tests.
4. Record files and gameplay systems that must remain unchanged.

### Phase B — Implement as a complete unit
1. Implement all related assets/components together.
2. Use reusable scenes, scripts, materials and typed Resources where they provide real value.
3. Reuse the demo's master style.
4. Keep gameplay state authoritative in existing simulation modules.
5. Do not introduce empty future-proof folders or unnecessary abstraction.

### Phase C — Verify
Run checks appropriate to the batch:
- Godot project import.
- GDScript parser/editor checks.
- Headless runtime and deterministic tests.
- Relevant gameplay regression tests.
- Web export.
- Browser runtime/render test where WebGL is available.
- Physical HP/device test only when actually performed.

A successful headless run does not prove correct rendering. A successful export does not prove the hosted browser build works. Record these separately.

### Phase D — Commit and preview
1. Commit the cohesive batch to `codex/architecture-refactor`.
2. Publish one development preview for the milestone.
3. Open the exact published URL and verify it loads.
4. Inspect desktop and mobile layouts where supported.
5. Provide the preview only after publication and verification.
6. If a test cannot be run, disclose it; do not label the milestone fully verified.

### Phase E — User review and next batch
1. User tests the preview and reports issues.
2. Fix issues in the same feature branch.
3. Re-run affected regression tests.
4. Only after acceptance, proceed to the next milestone.
5. Production release remains a separate explicit approval.

## 4. Asset roadmap — production batches

### Asset Batch 1 — Fishing tackle foundation
Deliver one reusable and inspectable set:
- Rod: tapered blank, grip, reel seat, ferrules, guides and guide feet.
- Spinning reel: body, stem, rotor, spool, spool lips, bail wire, handle, drag knob.
- Main line and leader: visible routing through guides, line material and separate leader.
- Knots/joins: plausible geometry at hook, swivel/leader and line connections.
- Hooks: multiple sizes/shapes with eye, shank, bend, point and barb.
- Sinkers: split-shot and other approved rig weights.
- Floats: body, antenna, stems, paint bands and line attachments.
- Bait: replaceable bait forms.
- Landing net: handle, hoop and net bag.
- Inventory icons and close-up inspection views where needed.

Acceptance: individual parts can be inspected, swapped and reused; proportions and construction read clearly at gameplay and tutorial close-up distances; performance is reasonable; no gameplay integration until visual approval.

### Asset Batch 2 — Species assets
- Nila, Lele and Bawal models with recognizable silhouettes and size variants.
- Materials and visual differentiation grounded in the intended game art direction.
- Reusable fish scene structure and animation-ready separation where practical.

### Asset Batch 3 — Pond and angler environment
- Reusable pond/lapak modules, water-edge props, vegetation, banks, platforms and lighting assets.
- Maintain demo's established environment look.

### Asset Batch 4 — Tutorial guide and presentation
- Guide character/portrait and in-world presentation.
- Tutorial dialogue panels, demonstrations, feedback and evaluation visuals.
- Do not obstruct float, line, rod, tension indicators or touch controls.

### Asset Batch 5 — Menus, inventory and HUD
- Main menu and submenus.
- Tutorial progression screens.
- Tackle inventory, equipment details, fishing journal and result/evaluation panels.
- Reuse the demo's dark translucent panels and restrained yellow accent.

### Asset Batch 6 — Integration and optimization
- Integrate approved assets into tutorial/game scenes.
- Optimize mesh/material/node counts and mobile rendering.
- Run gameplay regression and device/browser checks.

## 5. Gameplay safety and regression

Unless a batch explicitly targets gameplay and the user approves it:
- Do not change `scripts/fishing_sim.gd` behavior or tuning.
- Do not change casting, float/bite, hooking, fish fight, drag, line wear/break, landing or haptic/audio logic.
- Keep showcase scenes isolated from gameplay.
- Use repeatable seeds for simulation regression.
- Any discovered regression blocks the batch until fixed.

## 6. Preview and release rules

- Development Preview is for user review, not production.
- Publish only at a completed milestone.
- Use a separate preview destination or deployment path; never reuse production deployment credentials or trigger a production workflow.
- Verify the actual URL after publishing.
- No URL may be presented as live unless opened and confirmed.
- No merge to `main`, production deployment, or release without explicit user approval.

## 7. Milestone report template

Each batch report must state:
1. Batch name and scope.
2. Repository, branch and resulting commit.
3. Files added/changed.
4. Import/parser/headless/export test results.
5. Browser rendering and physical-device results, clearly separated.
6. Development Preview URL, only if live and verified.
7. Known gaps and risks.
8. User decision or next batch.

## 8. Current starting point

The procedural tackle showcase is an isolated first-pass asset prototype. It is not yet a visually approved final equipment set. The Web export and private preview were created, but browser WebGL rendering and physical HP rendering were not verified in the cloud browser. Treat those as open validation items before claiming the tackle asset batch is complete.
