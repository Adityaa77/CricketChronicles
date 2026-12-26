# The Cricket Chronicles

An original Indian cricket visual novel built with Godot 4.8 Standard and GDScript.

## Project layout

- `scenes/main.tscn` is the lightweight application entry scene.
- `scripts/main.gd` owns navigation, save/settings state, and connects the reusable scene presenter.
- `scripts/data/dialogue_beat.gd` separates story text from per-beat visual instructions.
- `scripts/visuals/` contains reusable background and character staging plus character art definitions.
- `scripts/episode_one_opening.gd` holds Episode 1 dialogue, choices, gameplay events, and outcome-dependent follow-up lines as story data.
- `scripts/gameplay/` contains deterministic cricket resolution and score state; `scenes/batting_minigame.tscn` is the small 2D batting interaction.
- `assets/characters/` contains the fixed protagonist and opening classmates, with original transparent sprites.
- `assets/backgrounds/` contains separate title, school-ground, corridor, classroom, and home illustrations. A neighbourhood-ground alternate composition and sunset street image are still missing.
- `docs/` records the story foundation and art/UI pipeline.

Each dialogue beat has separate `story` and `visual` data. Visual instructions can independently update multiple characters, select expression/pose/close-up art, set normalized positions and scale, animate entrances and exits, and switch backgrounds. New speakers without reviewed artwork do not get empty portrait containers or fabricated placeholder sprites.

## Current presentation foundation

- Landscape 1280×720 canvas with the Compatibility renderer for mobile.
- Deep navy surfaces, restrained gold borders and accents, and readable high contrast text.
- Full-screen illustrated backgrounds with lightweight crossfades.
- Fixed protagonist design with neutral full-body, worried and surprised close-ups, and a defensive batting pose.
- Independent Rohan and Kabir sprites for the opening scene.
- Name entry, dialogue history, auto advance, skip, menu, and saved theme/text speed/auto preferences.
- JSON continue data for the current opening scene and choice flags.
- Reusable presentation architecture for independent character instances, explicit art keys, and cut/crossfade/dip-to-black background transitions.
- Episode 1 story events include meaningful choices, two short innings, deterministic shot/timing/field resolution, legal-ball/extra/wicket tracking, and outcome-specific dialogue.

## Run

Open `project.godot` in Godot 4.8 Standard, allow the asset import to finish, and press F5. The project has not been engine-validated in the current environment because a Godot executable is unavailable here.

## Art status

Original sprites are present for the protagonist, Rohan and Kabir, plus separate school-ground, corridor, classroom, and home backgrounds. The protagonist has one fixed visual design; there are no appearance customization controls. Sister, Father, Friend, Classmate, and additional bully artwork still need consistent reviewed sprites. Candidate free sources and licence checks are in [docs/FREE_ASSET_SOURCES.md](docs/FREE_ASSET_SOURCES.md); no external pack has been integrated.
