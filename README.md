# Brotato-4.8

Use the standard Godot 4.8 stable editor. On a fresh checkout, run `bash tools/import_bootstrap.sh` with `godot` on PATH (Git Bash on Windows). This imports the cursor and grouped textures before the editor loads the autoload scenes that reference them. Repeat after clearing `.godot/`.

Open `project.godot` and press F5 to start the game. For headless verification, run `godot --headless --import`, then `godot --headless --script res://tools/check_resources.gd`.

GitHub Actions checks imports, resources, scripts and virtual overrides. It runs the Chinese UI under Xvfb with an isolated save directory, selects the first available character, starting equipment and difficulty, then plays a shortened first wave and closes the game from the shop. The `smoke-screenshots` artifact records each screen for layout review. The smoke run writes a save, so use a disposable profile for manual runs.

Download the Windows x64 artifact from a successful `v*` tag run and keep `Brotato.exe` and `Brotato.pck` together.
