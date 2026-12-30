#!/usr/bin/env bash
# shellcheck source=tests/helpers.sh
source "$(dirname "$0")/helpers.sh"

export GIT_CONFIG_GLOBAL="$project/git-config" GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=file
unset GITHUB_ACTIONS
cp "$root/scripts/install-push-hook.sh" scripts/
touch .local-only
expect 0 ./scripts/doctor.sh
expect 0 ./scripts/check.sh

git config --global core.hooksPath "$project/hooks"
git init -q --bare own.git
git init -q -b master
git -c user.name=Test -c user.email=test@example.invalid commit --allow-empty -qm Start
hook=hooks/pre-push
guard=hooks/ki-push-guard-v5.sh
installer=(bash scripts/install-push-hook.sh)

# E01/E02: Immer beide Aufrufer prüfen, auch bei funktionierendem eigenem Ziel.
reject_setup() {
  local command output
  for command in ./scripts/doctor.sh ./scripts/check.sh; do
    if output=$("$command" 2>&1) || [[ $output != *"$1"* ]]; then
      printf 'Unerwartete Diagnose von %s\n%s\n' "$command" "$output" >&2
      exit 1
    fi
  done
}

# C06/E02: Auch ohne Remote sind direkte Pushes möglich.
reject_setup "$project/$hook | installiert fehlt | erwartet 5 | Integrität fehlerhaft"
GITHUB_ACTIONS=true ./scripts/check.sh >/dev/null
git remote add origin "$project/own.git"
reject_setup 'installiert fehlt | erwartet 5'
GITHUB_ACTIONS=true ./scripts/check.sh >/dev/null

# C02–C04/C09: Kandidaten nie zur Begutachtung ausführen.
for file in pre-push push-guard.sh; do
  for lines in 1 2 3; do
    sed -n "1,${lines}p" "$root/scripts/$file" > "scripts/$file"
    expect 1 "${installer[@]}"
    [[ ! -e $hook ]]
  done
  printf '#!/bin/bash\ntouch ausgeführt\nexit 0\n' > "scripts/$file"
  expect 1 "${installer[@]}"
  reject_setup 'Push-Schutz unvollständig.'
  [[ ! -e ausgeführt && ! -e $hook ]]
  cp "$root/scripts/$file" "scripts/$file"
done
# Die syntaktisch gültige Auslassung aus Version 4 (damals Zeile 44).
sed -i '/^      http|https) url=/d' scripts/push-guard.sh
bash -n scripts/push-guard.sh
expect 1 "${installer[@]}"
reject_setup 'Push-Schutz unvollständig.'
cp "$root/scripts/push-guard.sh" scripts/
sed -i 's/^push_hook_sha=.*/push_hook_sha=/' scripts/push-setup.sh
expect 1 "${installer[@]}"
reject_setup 'Push-Schutz unvollständig.'
cp "$root/scripts/push-setup.sh" scripts/

# C07/C08: Defekte Links, abgebrochene Kopie und Fehler vor dem Aktivieren.
mkdir hooks partial
ln -s missing "$hook"
expect 1 "${installer[@]}"
[[ -L $hook && ! -e hooks/missing ]]
mv "$hook" hooks/saved-link
cat > partial/cat <<'SH'
#!/bin/sh
sed -n '1,2p' "$1"
SH
chmod +x partial/cat
PATH="$project/partial:$PATH" expect 1 "${installer[@]}"
[[ ! -e $hook && ! -e $guard ]]
ln_path=$(command -v ln)
cat > partial/ln <<'SH'
#!/bin/sh
case "$4" in
  */pre-push) exit 1 ;;
esac
exec "$REAL_LN" "$@"
SH
chmod +x partial/ln
mv partial/cat partial/saved-cat
REAL_LN="$ln_path" PATH="$project/partial:$PATH" expect 1 "${installer[@]}"
cmp scripts/push-guard.sh "$guard"
[[ ! -e $hook && -z $(compgen -G 'hooks/.ki-push.*') ]]
printf '# Fremde Datei\n' > "$guard"
expect 1 "${installer[@]}"
grep -Fxq '# Fremde Datei' "$guard"
cp scripts/push-guard.sh "$guard"

# C01/C06/C09: Nur der geprüfte Einstiegspunkt ist gültig.
"${installer[@]}"
cmp scripts/pre-push "$hook"
[[ -x $hook ]]
output=$(./scripts/doctor.sh)
[[ $output == *"$project/$hook | installiert 5 | erwartet 5 | Integrität OK"* ]]
./scripts/check.sh >/dev/null
chmod -x "$hook"
reject_setup 'Integrität fehlerhaft'
git remote remove origin
reject_setup 'installiert 5 | erwartet 5 | Integrität fehlerhaft'
chmod +x "$hook"
for command in ./scripts/doctor.sh ./scripts/check.sh; do
  output=$("$command")
  [[ $output == *"$project/$hook | installiert 5 | erwartet 5 | Integrität OK"* ]]
done
git remote add origin "$project/own.git"
for mutation in '2s/: 5/: 1/' '2s/: 5/: 9/' '1c#!/bin/bash' '/^check_target /d' "\$d" '2q'; do
  sed "$mutation" scripts/pre-push > "$hook"
  reject_setup 'Integrität fehlerhaft'
done
printf '#!/bin/bash\n# KI-Projektvorlage pre-push: 4\ntouch ausgeführt\n' > "$hook"
reject_setup 'installiert 4 | erwartet 5'
expect 1 "${installer[@]}"
[[ ! -e ausgeführt ]]
grep -q 'touch ausgeführt' "$hook"
cp scripts/pre-push "$hook"
printf ' ' >> "$hook"
reject_setup 'Integrität fehlerhaft'
cp scripts/pre-push "$hook"

# C05/C10: Auch ein erlaubtes Ziel darf bei einem technischen Fehler
# nicht aktualisiert werden. Der Zusatzhook darf keine Eingabe erhalten.
printf '#!/bin/sh\ntouch ausgeführt\n' > "$hook.local"
chmod +x "$hook.local"
reject_push() {
  local output
  if output=$(git push origin HEAD:refs/heads/defekt 2>&1) ||
     [[ $output != *'Push-Schutz unvollständig.'* ]]; then
    echo "$output" >&2
    exit 1
  fi
  [[ ! -e ausgeführt && -z $(git --git-dir=own.git for-each-ref) ]]
}

for mutation in '/^      http|https) url=/d' '/^targets_template() {$/,/^}$/d' '1q' "\$d" '2s/G/g/'; do
  sed "$mutation" scripts/push-guard.sh > "$guard"
  reject_setup 'Integrität fehlerhaft'
  reject_push
done
printf 'touch ausgeführt\n' > "$guard"
reject_push
mv "$guard" hooks/saved-guard
reject_setup 'Integrität fehlerhaft'
reject_push
cp scripts/push-guard.sh "$guard"
printf '#!/bin/sh\nexit 127\n' > partial/sha256sum
chmod +x partial/sha256sum
PATH="$project/partial:$PATH" reject_setup 'Integrität fehlerhaft'
PATH="$project/partial:$PATH" reject_push
chmod -x "$hook.local"
reject_setup 'pre-push.local muss'
expect 1 git push origin HEAD:refs/heads/defekt
[[ -z $(git --git-dir=own.git for-each-ref) ]]
chmod +x "$hook.local"
git push -q origin HEAD:refs/heads/funktioniert
[[ -e ausgeführt && $(git --git-dir=own.git rev-parse refs/heads/funktioniert) == "$(git rev-parse HEAD)" ]]
echo "Installation, Integrität, Diagnose und Ausfälle des Push-Schutzes geprüft."
