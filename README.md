# magrush: movement room
Import `project.godot` in Godot 4.3 or newer, then press F5.

| Action | Keyboard / mouse | Gamepad |
|---|---|---|
| Move | A/D or arrows | Left stick |
| Jump | Space / W | A |
| Pull (swing, drag crate) | Left click / E | Right trigger |
| Push (launch, shove crate) | Right click / Q | Left trigger |
| Restart room | R | Start |

Also: F (Xbox X / PS Square) uses the spare core; right stick aims.

## Chapter 1 (grey box)
1. Crate step, pit swing, launch to the high ledge for the yellow spare core.
2. Take the core to the broken drone (Bolt), or press F beside it to keep it.
3. Outrun the red compactor.

## Maintenance
- Feel: constants at the top of `scripts/player.gd`; crate values in `scripts/scrap.gd`.
- Level, story choice, rush and controls: `scripts/room.gd`.

## Chapter 2 (Foundry)
Loads after Chapter 1. To test it directly, open `chapter2.tscn` and press F6.
Stop on the lift for the fast route, or drag the shelf crate onto the yellow plate
to free the units, then climb ahead of the molten metal.
Files: `scripts/chapter2.gd` (level), `story.gd` (choices), `backdrop.gd` (scenery).

## Menu and controls
F5 opens the title menu (Continue, New game, Controls, Fullscreen, Quit). Remap
keys and gamepad buttons under Controls. Esc / Start pauses. Checkpoint is R or
Back / Share. New: menu.gd, intro.gd (story text), pause.gd, settings.gd, art.gd.

## Sound and Chapter 3
Sounds are generated in `scripts/sfx.gd` (edit the _make table). Volume is in the menu.
Chapter 3 (`chapter3.tscn`): ride the tram, then outrun the train. Drag the crate to
the yellow switch before the train passes the carriage to save the units.

## Replacing sounds
Put .ogg files in `audio/`, named jump, land, launch, fail, chime, hum or rumble.
