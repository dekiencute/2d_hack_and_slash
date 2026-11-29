# Stylebreaker · Endless Descent V1

Open `project.godot` in Godot 4.7, select `v1/descent.tscn`, and use **Run Current Scene (F6)**. From the repository root, the equivalent command is `godot --path . res://v1/descent.tscn`. The project launch with F5 still opens the V0 arena.

| Action | Keyboard | Controller |
|---|---|---|
| Move | A / D | Left stick |
| Double jump | Space | A |
| Invulnerable dash | Shift | B |
| Ground / air combo | J | X |
| Launcher / air heavy | K | Y |
| Obliteration Technique (OT) | L | RB |
| Riposte after clearing floor 3 | I | LB |
| Dive Slash after clearing floor 6 | S + K in the air | Down + Y in the air |
| Pause / retry | Esc / R | Start / Back |

Health carries through the descent. Fast hits build Rupture and the launcher builds it faster. A teal enemy is open to execution for 3.2 combat seconds. Execution within range restores 14 HP on impact, grants invulnerability until the technique ends, and leaves nearby enemies active. The shot stays fixed, briefly highlights the impact, and clears before invulnerability expires.

Enemies enter from both sides. A fast pursuer, slower heavy attacker, and long-reach attacker share placeholder art and have different colors and telegraphs. The three flat arena variants share the same floor geometry. Later floors combine larger groups, faster attack cycles, and more simultaneous attackers. Blood marks persist during the run, with the most recent 96 marks kept on the floor.

Death returns the player to floor 1 on retry. The highest cleared floor is stored in `user://descent_v1.cfg` and unlocks moves across runs. Health and other player stats begin at the same values on each run.

## Validation

After importing the project, run the regression, pixel art, and release controls suites described in the root README. Run `godot --headless --path . --script tests/descent_validation.gd` with a fresh disposable Windows `APPDATA` directory so the milestone test exercises a clean profile.
