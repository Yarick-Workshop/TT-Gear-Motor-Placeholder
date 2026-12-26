# AGENTS.md

Guidelines for coding agents working in `TT-Gear-Motor-Placeholder`.

## Repository Overview

- [TT-Motor-Library.scad](TT-Motor-Library.scad) — main parametric OpenSCAD model, cutout placeholders, shaft fit test, two-half test enclosure, and 2D projections for the yellow TT geared motor.
- [Motor-130-Library.scad](Motor-130-Library.scad) — 130-size DC motor sub-assembly included by `TT-Motor-Library.scad`.
- [README.md](README.md) — user documentation for public modules, helper functions, origin modes, and Customizer settings.
- [tests/test_parameters.py](tests/test_parameters.py) — Python + headless OpenSCAD test suite (also run in [.github/workflows/ci.yml](.github/workflows/ci.yml)).

## Naming Conventions

### Functions (`get_*` vs `_*`)

- **Public functions must use the `get_` prefix** (for example, `get_tt_motor_parameter()`, `get_tt_motor_origin_lengthwise_offset()`, `get_motor130_body_diameter()`).
  - Any function intended for external callers via `use <TT-Motor-Library.scad>` or `use <Motor-130-Library.scad>` must validate its arguments with `assert(...)`, be documented in `README.md` under `## Helper Functions`, and have positive and negative tests in `tests/`.
- **Private-only functions must use a leading `_` prefix** (prefer `_tt_motor_*` in `TT-Motor-Library.scad`, e.g. `_tt_motor_str_lower()`, `_tt_motor_origin_heightwise_offset()`, `_tt_motor_body_height()`).
  - Never leave unprefixed helper functions without `get_` or `_`.
  - Before changing a symbol's visibility or signature, check known downstream consumers (such as `Walking-Dog-With-Motor` if available locally) and document any breaking changes.

### Modules

- Public modules use `tt_motor_*` or `motor130_*` and are documented in `README.md`.
- Private-only helper modules may use `_` (e.g. `_preview_demo_wheel()`, `_tt_motor_scene()`). Existing unprefixed internal geometry modules (`rounded_square_extruded`, `shaft`, `round_end_profile_2d`, `round_end_cylinder`, `dd_shaft`, `d_shaft`, `belt`, `motor_mounting_part`) are intentionally left unprefixed for now.

## Testing & Verification

- Run the test suite after any `.scad` or test changes:
  ```bash
  python3 tests/test_parameters.py
  ```
- Keep `IGNORED_CUSTOMIZER_SECTIONS` and `IGNORED_CUSTOMIZER_VARS` in `tests/test_parameters.py` synchronized with Customizer sections/variables in `TT-Motor-Library.scad`.
- OpenSCAD invokes `assert(...)` cleanly under `--hardwarnings`; verify both `use <>` and `include <>` behavior for public APIs.
