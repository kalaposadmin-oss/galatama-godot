# GALATAMA Asset Pack — Batch 1: Fishing Equipment

**Status:** Procedural asset batch implemented; headless and Web export checks passed; rendered visual/device acceptance pending.  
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

## Verification status — Batch 1 inspection checkpoint (2027-01-01)

- Baseline source: `049b81fd6ac000b7e80f33bc695d6eaad8c012d9` on `codex/architecture-refactor`.
- Godot 4.8.stable.official: headless import, parser and showcase runtime passed without reported errors.
- `godot --headless --path . --script res://tests/check_tackle_showcase.gd`: 18 configurations, zero failures. Verifies nonempty mesh sets, finite transforms/bounds, selection, zoom, orbit and current camera; it does not establish visual quality.
- Main menu and training scene headless startup passed. Gameplay scripts, project settings, gameplay scene and production workflow unchanged.
- Isolated single-thread Web release export passed. The preview copy uses the showcase as main scene, touch-to-mouse emulation for buttons, and no gameplay fullscreen/PWA overlay; the repository project settings are unchanged.
- Local browser opened the exported HTML and displayed Godot’s explicit missing WebGL2 error; rendering and physical HP performance require a WebGL2-capable browser or native graphics runtime. Headless checks are not equivalent to rendered QA or final visual acceptance.

## Inspection improvements

- Shared rod guide centers and line path; corrected torus plane/radius, aligned reel spool and connected stem, bail and handle; net handle connects to rim.
- Smooth close-up hook curve, tapered point, connected barb, continuous helical knot, corrected float/sinker connections and contrasting material finishes.
- Single interactive showcase with ten categories, eighteen configurations, automatic camera fit, orbit, zoom and reset. No dependency on fishing simulation.

## Integration safety

Do not connect this showcase to `training.gd` or change `fishing_sim.gd`, gameplay tuning, casting, bite detection, hooking, fight, drag, line wear, landing, audio or haptics in this asset batch. Integration begins only after visual approval and a separate regression-tested integration batch.

## Remaining acceptance checks

1. Inspect actual WebGL2 rendering of all 18 configurations and physical mobile performance.
2. Obtain visual approval before integrating any assets into gameplay.
