#!/usr/bin/env bash
# shellcheck source=tests/helpers.sh
source "$(dirname "$0")/helpers.sh"
cd "$root"
ruby scripts/docs-check.rb
# Beide Demos müssen nur mit ihren eigenen Dateien fortsetzbar sein.
source scripts/validation.sh
for demo in docs/examples/fotografie docs/examples/fotografie/en; do
  (
    cd "$demo"
    document_ready docs/PROJECT_PLAN.md
    handoff_ready
    project_links_ready
    # shellcheck disable=SC2016 # Die Backticks markieren einen Markdown-Block.
    block='/^```text$/,/^```$/p'
    prompt=$(sed -n "$block" docs/UEBERGABE.md)
    [[ -n $prompt && $prompt == "$(sed -n "$block" README.md)" ]]
    for file in AGENTS.md docs/PROJECT_PLAN.md docs/UEBERGABE.md docs/decisions/ADR-0001-pilot.md PILOT.md; do
      [[ -s $file && $prompt == *"$file"* ]]
    done
    # Der Szenenplan darf weder Lücken noch Überschneidungen haben.
    ruby -e '
      scenes = File.read("PILOT.md").scan(/^## (\d+)–(\d+)/)
      ends_at = 0
      scenes.each do |start, stop|
        abort unless start.to_i == ends_at && stop.to_i > ends_at
        ends_at = stop.to_i
      end
      abort unless ends_at == 60
    '
  )
done
# Gegenproben in einer separaten Kopie. Nur die Verweise sollen scheitern,
# nicht die Prüfung der Dateiliste oder der Link auf .agents/skills.
(
  probe="$project/kopie"
  mkdir "$probe"
  while IFS= read -r file; do
    if [[ $file == */* ]]; then mkdir -p "$probe/${file%/*}"; fi
    cp -P "$file" "$probe/$file"
  done < scripts/template-files.txt
  cd "$probe"
  expect 0 project_links_ready
  for name in ergebnispruefung anweisungspruefung; do
    mv "skills/$name/SKILL.md" "skills/$name/verschoben.md"
    expect 1 project_links_ready
    mv "skills/$name/verschoben.md" "skills/$name/SKILL.md"
  done
  expect 0 project_links_ready
)
cd "$project"
cp "$root/scripts/docs-check.rb" scripts/
echo docs/INITIALISIERUNG.md > scripts/template-files.txt
expect 1 ruby scripts/docs-check.rb
echo skills/missing/SKILL.md > scripts/template-files.txt
expect 1 ruby scripts/docs-check.rb
echo .agents/skills > scripts/template-files.txt
mkdir .agents skills
echo ../skills > .agents/skills
expect 1 ruby scripts/docs-check.rb
echo README.md > scripts/template-files.txt
echo '[Link](missing.md)' > README.md
expect 1 ruby scripts/docs-check.rb
echo '[Vorschau]: missing.png' > README.md
expect 1 ruby scripts/docs-check.rb
echo '[Ziel](#weg)' > README.md
expect 1 ruby scripts/docs-check.rb
printf '%s\n' '## 1. Nächster Schritt?' '[Ziel](#1-nächster-schritt)' '```text' '[Link](nur-beispiel.md)' '```' > README.md
expect 0 ruby scripts/docs-check.rb
mkdir -p skills/demo
echo skills/demo/SKILL.md > scripts/template-files.txt
printf '%s\n' --- 'name: falscher-name' 'description: Beispiel' --- > skills/demo/SKILL.md
expect 1 ruby scripts/docs-check.rb
git init -q
git add AGENTS.md
echo AGENTS.md > scripts/template-files.txt
expect 0 ruby scripts/docs-check.rb
git add README.md
expect 1 ruby scripts/docs-check.rb
