set -euo pipefail
cd "$(dirname "$0")/.."
test -f project.godot
staging=$(mktemp -d)
trap 'rm -rf -- "$staging"' EXIT
printf 'config_version=5\n' > "$staging/project.godot"
{
  printf '%s\n' ui/custom_cursor.png visual_effects/displacement_noise.png
  git grep -l '^importer="texture_atlas"' -- '*.png.import' | sed 's/\.import$//'
  git grep -h '^atlas_file=' -- '*.png.import' | sed -E 's|^atlas_file="res://([^"]+)".*|\1|'
} | sort -u | while IFS= read -r image; do
  mkdir -p "$staging/$(dirname "$image")"
  cp -- "$image" "$image.import" "$staging/$(dirname "$image")/"
done
godot --headless --path "$staging" --import 2>&1 | tee "$staging/import.log"
if grep -E 'ERROR:|SCRIPT ERROR|Segmentation fault' "$staging/import.log"; then
  exit 1
fi
mkdir -p .godot/imported
cp -R "$staging/.godot/imported/." .godot/imported/
