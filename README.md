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
