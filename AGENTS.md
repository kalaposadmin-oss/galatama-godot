# GALATAMA — Instructions for Codex

## Project invariants
- Engine: Godot 4.8. Keep Godot as the only game engine and asset runtime.
- Do not use Blender or require Blender-generated files.
- Preserve the visual master style and gameplay behavior of the existing GALATAMA demo unless the user explicitly approves a change.
- Treat `scripts/fishing_sim.gd` as the authoritative source for fishing simulation state and rules. UI, tutorial, and visual asset modules must not duplicate or silently override those rules.
- Do not alter `main`, merge, deploy production, or change production hosting without explicit user approval.
- Work only on the user-approved task branch, currently `codex/architecture-refactor`, unless the user specifies otherwise.
- Never claim a visual, physical-device, browser, or export test passed unless it was actually run and observed. Distinguish parser/import/headless checks from rendered browser/device checks.

## Batch Development workflow
1. Inspect the current branch, commit, working tree, project version, and relevant files before editing.
2. Define a complete bounded batch with deliverables and acceptance criteria. Avoid isolated one-object tasks when a cohesive asset or gameplay module can be completed together.
3. Reuse the existing demo's master style and assets. Do not invent a replacement art direction.
4. Implement the full batch in coherent reusable Godot scenes, GDScript, materials, resources, and documentation.
5. Run Godot import/editor checks, parser checks, deterministic/headless tests, and relevant export checks. Report each separately.
6. Fix regressions before proceeding. Do not weaken tests to make a batch pass.
7. Build and publish one Development Preview at the milestone boundary, not after every file or tiny edit.
8. Verify the actual preview URL and, where possible, load and inspect the rendered experience. If browser WebGL or a physical device cannot be tested, state that limitation.
9. Keep all work on the feature branch. Never merge or publish production without approval.
10. Report commit(s), changed files, test evidence, preview URL (only if live and verified), remaining risks, and the next complete batch.

## Asset production rules
- Procedural/native Godot meshes and materials are allowed and preferred for 3D assets.
- GPT-generated images may be used for appropriate textures, UI imagery, or references; they are not a substitute for 3D geometry where the asset must be a manipulable 3D object.
- Important fishing tackle must be recognizable and proportionally plausible at the intended gameplay camera distance and at tutorial close-up.
- Make components reusable and swappable: rod, reel, line/leader, knots, hook, sinker, float, bait, landing net.
- Keep performance in mind: avoid unnecessary nodes, draw calls, materials, SubViewports, and excessive geometry. Use LOD or simplified variants where justified.
- Do not integrate a showcase asset into the gameplay scene until it has been visually approved and regression-tested.

## Delivery format
For every batch, provide:
- Scope and deliverables.
- Files changed and commit SHA.
- Tests run with exact result and environment.
- Visual/browser/device status, explicitly distinguishing untested items.
- Preview URL only after successful publication and verification.
- Known limitations and next batch.
