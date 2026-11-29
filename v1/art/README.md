# Crimson Obsidian combat art

The transparent atlas contains 20 authored poses in a 5 × 4 grid. Each 112 × 72-pixel cell has a ground origin at (56, 64) and displays at 2× with nearest-neighbor filtering.

| Row | Poses from left to right |
|---|---|
| 1 | Idle, breath, run extension, run compression, dash |
| 2 | Slash anticipation, contact, follow-through, launcher, air attack |
| 3 | OT gathering, windup, cleave, follow-through, settle |
| 4 | Sentinel idle, run, windup, strike, stagger |

The normal attack contact pose follows the active gameplay hitbox. The OT cleave follows the existing damage boundary at 0.32 seconds. The camera stays fixed, the background darkens behind the actors, and the impact is anchored at the target. The enemy art applies to the first archetype. The other two archetypes still use their current art.

The source was generated with the built-in image generator. Production processing isolates each pose, removes detached artifacts, quantizes transparency, sizes the sprites to the game's pixel grid, and aligns all frames to the same pivot.

## Generation prompt

Production pixel art animation key pose atlas on a truly transparent background. EXACTLY five columns, EXACTLY four rows with evenly spaced isolated sprites, centered in each cell, plentiful transparent margin. No grid lines, no text, no colored background, no scenery, no ground shadows, no speed streaks. All facing right in side view, camera sees full body including sword and boots. Pure crisp real pixel cluster art with no antialiasing, about 44 logical pixels tall for each standing sprite. Original hero Crimson Obsidian: compact slender adult swordsman, obsidian segmented plated armor, vivid crimson half-cape trailing left, small hot amber visor slit, pale steel single broad sword. SAME design and scale in ALL first three rows. Row 1: idle low guard, idle breath, airborne wide running step, low compressed running step, forward lean dash sword held back. Row 2: slash anticipation sword back, slash contact full forward extension, slash follow-through, raised blade launcher, airborne downward slash. Row 3 OT dedicated: very low gathering stance, blade raised high with planted boots, full extended forward cleave contact, sword at ground follow-through, recover to neutral guard. Row 4 ONLY enemy: original brass-and-bone armored Hollow Sentinel with hooked blade, stocky body and ivory helmet with turquoise slit distinguishable from hero, facing right: idle guard, run pose, overhead anticipation, forward strike, kneeling stagger facing right. Strong silhouettes, rich restrained colors, consistent proportions. Each pose in its own cell and NO sprite crosses a cell boundary.
