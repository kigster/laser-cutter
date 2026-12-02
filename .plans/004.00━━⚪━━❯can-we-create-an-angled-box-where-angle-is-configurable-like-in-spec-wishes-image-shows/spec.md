---
created: 2026-11-25
starts: research
---

# Can We Create an Angled Box Where Angle Is Configurable Like in Spec Wishes Image Shows

## What we are trying to achieve

Add an option that tilts the box's walls to a configurable angle, instead of the straight, right-angled box the gem draws today. The target look is the picture in `spec/wishes/wish-tilted-box.png`, which is the only record of the idea in the repo. The exact meaning of "angle" (wall slope, top tilt, or both) is not stated in the repo.


## Why it matters

The README's Feature Wish List does not mention angled or tilted boxes. The closest entries are "Support more shapes than just box, such as prisms" and "Extensibility with various layout strategies", and the README says the gem should be extensible. The repo does not say why this matters to its users. 

This is the first attempt at doing something other than just a box.


## What already exists

- `spec/wishes/wish-tilted-box.png`: the wish image, staged in git (`A`). Look at it first.
- `lib/laser/cutter/box.rb`: `Box` builds the six faces as `Geometry::Rect`s in a fixed cross (`position_faces!`), with alignment set by the `conf` table. Every face is axis-aligned, so this is the main place a tilt would touch. The file is flagged "badly needs refactoring and tests".
- `lib/laser/cutter/notching/edge.rb`, `notching/path_generator.rb`: notches assume each side is a straight line. Tilted sides would need the notch geometry generalized.
- `lib/laser/cutter/aggregator.rb`: merges collinear lines by axis and offset (groups by axis, so it assumes axis-aligned lines). Relevant if tilted edges are not axis-aligned.
- `lib/laser/cutter/configuration.rb`, `options.rb`, `types.rb`: where a new option would go. A new `generate` option needs an attribute in `Options`.
- `lib/laser/cutter/renderer/base.rb`, `spec/support/outline.rb`: matched "angle/rotat" hits; not checked whether they relate to this.
- `.plans/001.00-dry-cli-migration`, `002.00-lid-options`, `003.00-ruby-api`: earlier plans, not read here. `002.00` (lid) is the nearest precedent for changing panel geometry.
- `.plans/decisions.md` and `docs/decisions/stack.md`: exist, not read here.


## What research needs to settle

- What "angle" means in the wish image: which walls tilt, and whether the top and bottom stay parallel.
- Whether the angle is a single value or per-wall, and its allowed range.
- How the notch alignment (`valign`/`halign`) and the symmetric-notch rule work on a non-rectangular face.
- Whether the tilted panels can still be cut as flat sheets and snap together.
- Whether the Aggregator's axis-based sweep needs to change for non-axis-aligned edges.
- Whether the Ruby API (`Options`) and SVG output need changes to match.

