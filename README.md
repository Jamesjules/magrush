# magrush

A *Limbo*-inspired 2D magnetic puzzle-platformer starter built in **Godot 4.8**, blending rusted steampunk/scrapyard ruins with a clean sci-fi lab aesthetic.

## Controls
- **Move:** `A`/`D` or `Left`/`Right`
- **Jump:** `Space` or `W`
- **Magnet Pull (Attract):** `Left Click` or `E`
- **Magnet Push (Repel):** `Right Click` or `Q`
- **Fullscreen:** `Alt + Enter`

## Project Structure
- `project.godot` — Input Map, main scene, and dark silhouette background.
- `scripts/player.gd` — Movement, coyote time, magnet target locking, pull/push forces, and tether beam.
- `scripts/magnetic_crate.gd` — Marks `RigidBody2D` bodies as `magnetic` with tunable damping.
- `scenes/player.tscn` — Pre-wired `CharacterBody2D` + `MagnetField` + `BeamLine` + `Camera2D`.
- `scenes/magnetic_crate.tscn` — Pre-wired copper/scrap `RigidBody2D`.
- `scenes/test_room.tscn` — Starter arena with floor, walls, player, and 3 magnetic crates.

## Run in Godot 4.8
1. Extract the repo folder (`magrush/`).
2. Open `Godot_v4.8-stable_win64.exe` -> **Import** -> select `magrush/project.godot`.
3. Press **F5** to play `scenes/test_room.tscn`.

## Upload to GitHub (`magrush`)
1. Create a new repository on GitHub named **`magrush`** (leave "Add a README" unchecked so it stays clean).
2. Open a terminal inside the extracted `magrush/` folder and run:
   ```bash
   git init
   git branch -M main
   git add .
   git commit -m "Initial Godot 4.8 magrush starter"
   git remote add origin https://github.com/<YOUR-USERNAME>/magrush.git
   git push -u origin main
   ```
