# Art and UI Pipeline

## Visual direction

- Landscape visual novel for Android.
- Original Indian school and cricket settings with clean hand-drawn anime linework, controlled cel shading, expressive faces, consistent proportions, and restrained highlights.
- Deep navy surfaces, warm restrained gold accents, readable light typography, and balanced negative space.
- Low-cost 2D presentation. Prefer authored composition, layered artwork, and short fades over heavy shaders or continuous effects.

## Dialogue beat and presentation data

`EpisodeOneOpening.get_beats()` returns `DialogueBeat` resources. Each resource keeps a `story` dictionary separate from a `visual` dictionary. Story content contains stable `speaker_id`, displayed `speaker`, and `text`. Choice and gameplay events are also story events; their scene staging stays in `visual`. Visual instructions do not author or alter story text.

The visual dictionary supports:

- `background`: `{path, transition, duration}`. Current transitions are `cut`, `crossfade`, and `dip_to_black`.
- `characters`: independent character updates. Each item has `id`, optional `art_key`, `expression`, `pose`, `closeup`, normalized `position` and `size`, `z_index`, visibility, and an optional entrance/update transition and duration.
- `exits`: character IDs to animate out with `exit_fade`, `exit_left`, or `exit_right`.
- `hide`: character IDs to remove immediately.
- `ambience`: a lightweight scene effect such as the slow bird silhouettes used for outdoor scenes.

Character definitions are `CharacterDefinition` resources. `art` can map combined `<pose>__<expression>` keys and explicit authored moment keys; `closeups`, `poses`, `expressions`, and `default_art` provide fallbacks. This supports authored pose/expression combinations as complete images without assuming unimplemented sprite-part compositing. Every character remains independently instantiated, so an update for one ID does not clear or reset the others. A dramatic moment can point to a unique full illustration via `art_key`; expression switching is not the only available art variation.

`CharacterStage` positions use normalized coordinates within the stage. `position` is the sprite's bottom-center anchor and `size` is a width/height fraction of the viewport. Background composition must leave the dialogue panel and planned sprite zones readable; do not place important environmental details behind the panel.

Keep authored story text in episode data resources. Keep display, transitions, settings, and save handling in presentation/controller code. New episodes should use separate data resources rather than extending a single controller script.

## Existing assets and art gaps

- `assets/backgrounds/opening_school_ground.png` is used for the title screen. `school_ground_dialogue_dusk.png`, `school_corridor_dusk.png`, `classroom_dusk.png`, and `home_interior_evening.png` are separate 16:9 locations.
- Original transparent art currently exists for the protagonist, Rohan, and Kabir. The protagonist has a full-body design, two close-ups, and a defensive batting pose. Rohan and Kabir currently each have one authored full-body image; expression keys for them fall back to that image.
- Episode 1 uses the school-ground, corridor, classroom, and home images. A distinct neighbourhood-ground composition and a road/street-at-sunset image are still needed. The two cricket innings currently reuse the same ground image because they take place at the same lane ground.
- Sister, Father, Friend, and Classmate have dialogue but no character artwork yet. Their empty sprite slots are not rendered as portrait containers. Art for these characters must be designed and reviewed before adding sprite definitions.
- The dialogue panel now sizes from line-count estimates with horizontal speaker labels and compact top controls. The outdoor background has restrained camera drift and moving bird silhouettes; no grass-layer animation is claimed because the current backgrounds are flattened images.
- Add new backgrounds when location, time, or meaningful composition changes. Reuse the same scene image between dialogue beats when the scene remains stable.

Candidate free asset sources, their reviewed terms, and fit decisions are tracked in [FREE_ASSET_SOURCES.md](FREE_ASSET_SOURCES.md). No third-party candidate artwork is currently integrated.

## Protagonist continuity

The protagonist has one fixed design. Keep his face, hair, uniform, accessories, proportions, and palette consistent across expressions and poses. New artwork should be authored as a new expression or action for this same character, never as a selectable appearance preset.

## Mobile presentation

Keep the 16:9 landscape composition and canvas-item scaling. Keep character textures and backgrounds appropriately sized, avoid full-screen blur/particles, and use short authored fades or cuts. Review at smaller landscape viewport sizes and ensure dialogue remains readable with Android safe areas.
