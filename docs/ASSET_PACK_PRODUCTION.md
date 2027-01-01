# GALATAMA Asset Pack — Batch 1: Fishing Equipment

**Status:** First cohesive procedural asset batch implemented; visual/runtime acceptance still pending Godot Editor and browser/device inspection.  
**Engine:** Godot 4.8, GL Compatibility  
**Asset pipeline:** Native GDScript, Godot primitive/procedural meshes and StandardMaterial3D. No Blender or external DCC model files.

## Master style

Use the existing GALATAMA demo as the only art-direction reference:
- Natural dark-green environment palette.
- Dark carbon/green rod finish, dark EVA grip, gunmetal hardware and restrained warm-metal accents.
- Warm key light, muted green fill and filmic tonemapping.
- Keep the existing demo environment and gameplay unchanged.

## Batch 1 deliverables

### Main tackle set
- Rod blank with progressive taper, EVA rear grip, foregrip, butt cap, reel seat, locking collars, guide feet and graduated guide rings.
- Spinning reel with body/frame, stem, spool core and lips, line wraps, bail wire, rotor arms, drag cap, crank and grip.
- Main line path and separate leader section.
- Float, split-shot style weight, hook, replaceable dough/pellet bait.
- Landing net with rim, handle and woven/conical bag geometry.

### Close-up interchangeable components
Implemented in `scripts/assets/fishing_tackle_detail_factory.gd`:
- Three hook silhouettes: standard, wide-gap and stronger/heavier profile. Each exposes eye, shank, bend, point and barb geometry.
- Hook-eye line-knot inspection model with visible wraps and tag end.
- Barrel swivel and snap clip.
- Split-shot, olive and pear sinker silhouettes.
- Slim waggler, pear float and sensitive slim-float silhouettes with antenna/stem colour sections.
- Replaceable dough and pellet bait cluster.

These are game-ready procedural geometry prototypes, not scanned or manufacturer-accurate product replicas. Real-world size/strength compatibility must be set from the tutorial's chosen tackle specification before gameplay use.

## Files

- `scripts/assets/fishing_tackle_factory.gd` — reusable main rod/reel/rig/net factory.
- `scripts/assets/fishing_tackle_detail_factory.gd` — reusable close-up hooks, knot, swivel, snap, sinkers, float variants and bait.
- `scripts/assets/fishing_tackle_showcase.gd` — isolated showcase scene setup and lighting.
- `scenes/assets/fishing_tackle_showcase.tscn` — isolated showcase scene.
- `docs/BATCH_DEVELOPMENT_STANDARD.md` — batch lifecycle and acceptance gates.
- `AGENTS.md` — persistent Codex project constraints.

## Review in Godot

Open `res://scenes/assets/fishing_tackle_showcase.tscn` in Godot 4.8 and run the scene (F6). The showcase is isolated; it does not replace or modify the training gameplay scene.

Inspect:
1. Overall rod/reel silhouette and reel-seat proportions.
2. Guide ring alignment and visible line route.
3. Hook eye, bend, barb and point at close-up scale.
4. Knot wraps and tag end readability.
5. Differences among sinker and float variants.
6. Net mesh appearance and mobile frame rate.

## Verification status

- Source files committed to the feature branch and fetched back from GitHub.
- Godot import, parser, runtime, rendered visual, Web export and physical HP checks must be recorded only after they are actually run.
- This batch's latest close-up detail additions have not yet been run through Godot 4.8 in an editor/runtime in this work session. Do not mark them as passed until verified.
- A headless parse check alone is not a substitute for browser rendering or physical-device review.

## Integration safety

Do not connect this showcase to `training.gd` or change `fishing_sim.gd`, gameplay tuning, casting, bite detection, hooking, fight, drag, line wear, landing, audio or haptics in this asset batch. Integration begins only after visual approval and a separate regression-tested integration batch.

## Next work within Batch 1

1. Run Godot 4.8 import/parser and open the showcase.
2. Fix geometry, orientation, scale and material issues observed in the actual renderer.
3. Refine the knot and line threading through guide rings.
4. Check close-up readability and mobile performance.
5. Publish one milestone Development Preview after the full batch passes its available checks.
