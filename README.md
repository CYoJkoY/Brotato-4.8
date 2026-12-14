# Brotato-4.8

Use the standard Godot 4.8 stable editor. On a fresh checkout, run `bash tools/import_bootstrap.sh` with `godot` on PATH (Git Bash on Windows). This imports the cursor and grouped textures before the editor loads the autoload scenes that reference them. Repeat after clearing `.godot/`.

Open `project.godot` and press F5 to start the game. For headless verification, run `godot --headless --import`, then `godot --headless --script res://tools/check_resources.gd`.

GitHub Actions verifies the import, resources and title screen and exports Windows x64. Download the artifact from a successful `v*` tag run and keep `Brotato.exe` and `Brotato.pck` together.
