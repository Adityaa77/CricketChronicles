# Art and UI Pipeline — Prototype 0.2

## Approved direction
- Landscape visual novel.
- Semi-realistic anime character art.
- Dark theme: deep navy, charcoal, warm gold accents.
- Light theme: warm ivory, soft neutral surfaces, restrained gold accents.
- Image-driven scenes with character portraits and expressions.

## Dialogue asset model
Every dialogue entry supports:
- `background`: scene background resource path.
- `portrait`: optional speaker portrait resource path.
- `expression`: expression identifier (neutral, happy, angry, worried, surprised, etc.).

Do not generate a new image for every text sentence. Reuse a scene background while changing character portrait/expression as the dialogue requires. Generate a new background when the location, time, or meaningful visual composition changes.

## Current asset
- `assets/backgrounds/opening_school_ground.png`: temporary opening/title and school-ground background.

## Next art tasks
1. Main protagonist neutral portrait and expression set.
2. Rohan and Kabir portrait/expression sets.
3. School ground daytime background.
4. Classroom and family-home backgrounds.
5. Separate title-screen composition after the first UI review.

All generated art must use original character designs and must not reproduce existing game characters or copyrighted game assets.
