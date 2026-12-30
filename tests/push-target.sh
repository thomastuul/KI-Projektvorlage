#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=tests/helpers.sh
source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

export GIT_CONFIG_GLOBAL="$project/git-config" GIT_CONFIG_NOSYSTEM=1
export GIT_ALLOW_PROTOCOL=ssh:file
unset GITHUB_ACTIONS
cp "$root/scripts/install-push-hook.sh" scripts/
git config --global core.hooksPath "$project/hooks"

git init -q --bare template.git
git init -q --bare own-project.git
git init -q -b master
git -c user.name=Test -c user.email=test@example.invalid -c commit.gpgsign=false commit --allow-empty -qm Start

# Eine GitHub-Adresse verwenden, aber den SSH-Transport lokal enden lassen.
export TEMPLATE_TEST_REMOTE="$project/template.git"
export GIT_SSH_VARIANT=ssh GIT_SSH_COMMAND="$project/local-ssh"
cat > "$GIT_SSH_COMMAND" <<'SSH'
#!/usr/bin/env bash
set -euo pipefail
[[ ${!#} == 'git-receive-pack '* ]]
printf '%s\n' "${!#}" > "$TEMPLATE_TEST_REMOTE/transport"
exec git-receive-pack "$TEMPLATE_TEST_REMOTE"
SSH
chmod +x "$GIT_SSH_COMMAND"

template_url=git@github.com:thomastuul/KI-Projektvorlage.git
git remote add origin "$project/own-project.git"
git remote set-url --add --push origin "$project/own-project.git"
git remote set-url --add --push origin "$template_url"

assert_rejected() {
  local message=$1
  shift
  local output
  if output=$("$@" 2>&1) || [[ $output != *"$message"* ]]; then
    printf 'Sperre fehlt bei %s\n%s\n' "$*" "$output" >&2
    exit 1
  fi
}

assert_blocked() {
  assert_rejected 'Push-Ziel ist die KI-Projektvorlage.' "$@"
}

# Abgeschnittene Quellen und eine unterbrochene Kopie nie aktivieren.
cp scripts/pre-push original-hook
for lines in 1 2 3; do
  sed -n "1,${lines}p" original-hook > scripts/pre-push
  assert_rejected 'Push-Schutz unvollständig.' bash scripts/install-push-hook.sh
  [[ ! -e hooks/pre-push ]]
done
mv original-hook scripts/pre-push
mkdir partial
cat > partial/cat <<'SH'
#!/bin/sh
sed -n '1,2p' "$1"
exit 1
SH
chmod +x partial/cat
PATH="$project/partial:$PATH" expect 1 bash scripts/install-push-hook.sh
[[ ! -e hooks/pre-push && -z $(compgen -G 'hooks/pre-push.tmp.*') ]]
ln -s missing hooks/pre-push
assert_rejected 'Vorhandenen pre-push-Hook erhalten' bash scripts/install-push-hook.sh
[[ -L hooks/pre-push && ! -e hooks/missing ]]
mv hooks/pre-push hooks/saved-link
bash scripts/install-push-hook.sh
cmp scripts/pre-push hooks/pre-push
[[ -x hooks/pre-push ]]
printf '\n# Lokaler Zusatz\n' >> hooks/pre-push
assert_rejected 'Vorhandenen pre-push-Hook erhalten' bash scripts/install-push-hook.sh
grep -q 'Lokaler Zusatz' hooks/pre-push

assert_blocked ./scripts/doctor.sh
assert_blocked ./scripts/check.sh
assert_blocked env GITHUB_ACTIONS=true ./scripts/check.sh
assert_blocked git push "$template_url" HEAD:refs/heads/abgelehnt

mkdir locales
if command -v localedef >/dev/null &&
   localedef -i tr_TR -f UTF-8 "$project/locales/tr_TR.UTF-8" 2>/dev/null; then
  turkish=(env "LOCPATH=$project/locales" LC_ALL=tr_TR.UTF-8)
  # shellcheck disable=SC2016 # Die Expansion gehört zum Bash-Prozess mit türkischem Locale.
  [[ $("${turkish[@]}" bash -c 'printf "%s" "${1,,}"' _ I) == ı ]]
  assert_blocked "${turkish[@]}" ./scripts/doctor.sh
  assert_blocked "${turkish[@]}" ./scripts/check.sh
  assert_blocked "${turkish[@]}" git push "$template_url" HEAD:refs/heads/abgelehnt
  echo "Vorlagen-Push unter türkischem Locale blockiert."
else
  echo "Türkisches Locale: Testfall übersprungen (Locale-Daten fehlen)."
fi

git remote add pflege "$template_url"
assert_blocked git push pflege HEAD:refs/heads/abgelehnt
git config url."$template_url".pushInsteadOf short:vorlage
assert_blocked git push short:vorlage HEAD:refs/heads/abgelehnt
[[ -z $(git --git-dir=template.git for-each-ref) ]]

assert_blocked hooks/pre-push origin 'https://github.com/ThomasTuul/CodexVorlage.git/'
assert_blocked hooks/pre-push origin 'ssh://git@ssh.github.com:443/thomastuul/KI-Projektvorlage.git'
assert_blocked hooks/pre-push origin 'git@github-pflege:thomastuul/KI-Projektvorlage.git'
hooks/pre-push origin 'https://github.com/thomastuul/anderes-projekt.git'

git remote remove pflege
git config --unset-all remote.origin.pushurl
touch .local-only

# Die HTTPS-Adresse bleibt für Git und den Hook erhalten. Nur der lokale
# Testhelfer spricht mit git-receive-pack, HTTP und HTTPS bleiben gesperrt.
mkdir transport
cat > transport/git-remote-fixture <<'HELPER'
#!/usr/bin/env bash
set -euo pipefail
while IFS= read -r line; do
  case "$line" in
    capabilities) printf 'connect\n\n' ;;
    'connect git-receive-pack')
      printf '\n'
      exec git-receive-pack "$TEMPLATE_TEST_REMOTE" ;;
    *) exit 1 ;;
  esac
done
HELPER
chmod +x transport/git-remote-fixture
export PATH="$project/transport:$PATH" GIT_ALLOW_PROTOCOL=ssh:file:fixture
git config remote.origin.vcs fixture
for prefix in 'https://github.com/thomastuul/.' 'https://github.com/other/../thomastuul' \
              'https://github%2Ecom/thomastuul' 'https://git%2Fuser@%47itHub.com:443/../thomastuul' \
              'https:///github.com/thomastuul' 'http:///github.com/thomastuul' \
              'https:///git%2Fuser@github%2Ecom:443/other/../thomastuul'; do
  git remote set-url origin "$prefix/KI-Projektvorlage.git"
  assert_blocked ./scripts/doctor.sh
  assert_blocked ./scripts/check.sh
  assert_blocked env GITHUB_ACTIONS=true ./scripts/check.sh
  assert_blocked git push origin HEAD:refs/heads/abgelehnt
done
git remote set-url origin 'https:///github.com/thomastuul/anderes-projekt.git'
./scripts/doctor.sh >/dev/null
./scripts/check.sh >/dev/null
TEMPLATE_TEST_REMOTE="$project/own-project.git" git push -q origin HEAD:refs/heads/drei-schraegstriche
[[ $(git --git-dir=own-project.git rev-parse refs/heads/drei-schraegstriche) == "$(git rev-parse HEAD)" ]]
git remote set-url origin 'https://github.com/thomastuul/../other/KI-Projektvorlage.git'
TEMPLATE_TEST_REMOTE="$project/own-project.git" git push -q origin HEAD:refs/heads/web
[[ $(git --git-dir=own-project.git rev-parse refs/heads/web) == "$(git rev-parse HEAD)" ]]
git config --unset remote.origin.vcs
hooks/pre-push origin 'https://github.com.example.invalid/thomastuul/KI-Projektvorlage.git'

# Die Doppelpunkte im IPv6-Literal gehören zum Host.
ipv6='git@[2001:db8::1]'
for prefix in "ssh://$ipv6/" "$ipv6:/" "$ipv6:" '[2001:db8::1]:'; do
  git remote set-url origin "${prefix}thomastuul/KI-Projektvorlage.git"
  assert_blocked ./scripts/doctor.sh
  assert_blocked ./scripts/check.sh
  assert_blocked git push origin HEAD:refs/heads/abgelehnt
done
git remote set-url origin "$ipv6:thomastuul/anderes-projekt.git"
TEMPLATE_TEST_REMOTE="$project/own-project.git" git push -q origin HEAD:refs/heads/ipv6
[[ $(git --git-dir=own-project.git rev-parse refs/heads/ipv6) == "$(git rev-parse HEAD)" ]]
git remote set-url origin "$project/own-project.git"
[[ -z $(git --git-dir=template.git for-each-ref) ]]

# Git übergibt für beide URL-Schreibweisen denselben Pfad an SSH.
ssh_url=ssh://git@github.com/thomastuul/KI-Projektvorlage.git
assert_blocked git push "$ssh_url" HEAD:refs/heads/abgelehnt
transport=$(<template.git/transport)
encoded_path='%74homastuul%2f%4B%49-Projektvorlage.git'
for encoded in 'thomastuul/KI%2DProjektvorlage.git' "$encoded_path"; do
  git remote set-url origin "ssh://git@github.com/$encoded"
  assert_blocked ./scripts/doctor.sh
  assert_blocked ./scripts/check.sh
  assert_blocked env GITHUB_ACTIONS=true ./scripts/check.sh
  assert_blocked git push origin HEAD:refs/heads/abgelehnt
  [[ $(<template.git/transport) == "$transport" ]]
done
git remote set-url origin "$project/own-project.git"
assert_blocked hooks/pre-push origin 'https://github.com/thomastuul/Codex%56orlage.git'
assert_blocked hooks/pre-push origin 'https://test%2Fname@github.com/thomastuul/KI-Projektvorlage.git'
assert_blocked hooks/pre-push origin 'ssh://git@github.com%2Fthomastuul/KI-Projektvorlage.git'
hooks/pre-push origin 'ssh://git@github.com/thomastuul/KI%252DProjektvorlage.git'
hooks/pre-push origin 'git@github.com:thomastuul/KI%2DProjektvorlage.git'
hooks/pre-push origin 'ssh://git@github.com/thomastuul/anderes%2Dprojekt.git'

sed -i '/^  check_target /i\    # Vor dem Push prüfen.\n
  s/^  check_target /    check_target   /' hooks/pre-push
printf '\n# Kommentar einer kompatiblen Fassung\n' >> hooks/pre-push
./scripts/doctor.sh >/dev/null
./scripts/check.sh >/dev/null
assert_blocked git push "$template_url" HEAD:refs/heads/abgelehnt
git push -q origin HEAD:refs/heads/kompatibler-hook
[[ $(git --git-dir=own-project.git rev-parse refs/heads/kompatibler-hook) == "$(git rev-parse HEAD)" ]]

sed -i '1c#!/bin/bash' hooks/pre-push
./scripts/doctor.sh >/dev/null
./scripts/check.sh >/dev/null
assert_blocked git push "$template_url" HEAD:refs/heads/abgelehnt
git push -q origin HEAD:refs/heads/bin-bash
[[ $(git --git-dir=own-project.git rev-parse refs/heads/bin-bash) == "$(git rev-parse HEAD)" ]]

# Ein abgelehnter Push muss auch ohne errexit mit einem Fehler enden.
sed -i '/^set -euo pipefail$/d' hooks/pre-push
assert_blocked git push "$template_url" HEAD:refs/heads/abgelehnt
[[ -z $(git --git-dir=template.git for-each-ref) ]]

hook_missing='Im wirksamen pre-push-Hook fehlt ein kompatibler Push-Schutz.'
# Ohne das Zurücksetzen des EXIT-Traps scheitert selbst ein erlaubter Push.
sed '$d' scripts/pre-push > hooks/pre-push
bash -n hooks/pre-push
assert_rejected "$hook_missing" ./scripts/doctor.sh
assert_rejected "$hook_missing" ./scripts/check.sh
assert_rejected 'Push-Schutz unvollständig.' git push origin HEAD:refs/heads/ohne-abschluss
[[ -z $(git --git-dir=own-project.git for-each-ref refs/heads/ohne-abschluss) ]]
# Ein Kommentar ersetzt die Anweisung nicht. Leerraum und Kommentare sind erlaubt.
printf '\n# trap - EXIT\n' >> hooks/pre-push
assert_rejected "$hook_missing" ./scripts/doctor.sh
printf '  trap   - EXIT  # Prüfung abgeschlossen\n\n' >> hooks/pre-push
./scripts/doctor.sh >/dev/null
./scripts/check.sh >/dev/null
git push -q origin HEAD:refs/heads/mit-abschluss
[[ $(git --git-dir=own-project.git rev-parse refs/heads/mit-abschluss) == "$(git rev-parse HEAD)" ]]

for lines in 1 2; do
  sed -n "1,${lines}p" scripts/pre-push > hooks/pre-push
  assert_rejected "$hook_missing" ./scripts/doctor.sh
  assert_rejected "$hook_missing" ./scripts/check.sh
done
assert_rejected 'Push-Schutz unvollständig.' git push "$template_url" HEAD:refs/heads/abgelehnt

sed '/^targets_template() {$/,/^}$/d' scripts/pre-push > hooks/pre-push
bash -n hooks/pre-push
assert_rejected "$hook_missing" ./scripts/doctor.sh
assert_rejected "$hook_missing" ./scripts/check.sh
assert_rejected 'Push-Ziel konnte nicht geprüft werden.' git push "$template_url" HEAD:refs/heads/abgelehnt

# Alle Funktionen und die Versionskennung bleiben erhalten, aber der Aufruf fehlt.
sed '/^if \[\[ \$# == 2 \]\]; then$/,$d' scripts/pre-push > hooks/pre-push
bash -n hooks/pre-push
assert_rejected "$hook_missing" ./scripts/doctor.sh
assert_rejected "$hook_missing" ./scripts/check.sh
assert_rejected 'Push-Schutz unvollständig.' git push "$template_url" HEAD:refs/heads/abgelehnt
install -m 755 scripts/pre-push hooks/pre-push

printf '\nif\n' >> hooks/pre-push
assert_rejected "$hook_missing" ./scripts/doctor.sh
install -m 755 scripts/pre-push hooks/pre-push
sed -i '3s/: 4$/: 3/' hooks/pre-push
assert_rejected "$hook_missing" ./scripts/doctor.sh
assert_rejected "$hook_missing" ./scripts/check.sh
install -m 755 scripts/pre-push hooks/pre-push

git config --local core.hooksPath project-hooks
mkdir project-hooks
assert_rejected "$hook_missing" ./scripts/doctor.sh
printf '#!/bin/sh\nexit 0\n' > project-hooks/pre-push
chmod +x project-hooks/pre-push
assert_rejected "$hook_missing" ./scripts/doctor.sh
assert_rejected "$hook_missing" ./scripts/check.sh
GITHUB_ACTIONS=true ./scripts/check.sh >/dev/null
touch .template-state
assert_rejected "$hook_missing" ./scripts/check.sh
mv .template-state marker-erledigt
cat > project-hooks/pre-push <<'HOOK'
#!/bin/sh

# Schutz vor den bisherigen Projektprüfungen einbinden.
bash ./scripts/pre-push "$@" || exit $?
HOOK
assert_rejected "$hook_missing" ./scripts/doctor.sh
assert_rejected "$hook_missing" ./scripts/check.sh

# Exakt die dokumentierte Einbindung testen, auch mit fehlender zweiter Zeile.
sed -i '$d' project-hooks/pre-push
sed -n '/^ki_push=/p' "$root/docs/INITIALISIERUNG.md" >> project-hooks/pre-push
assert_rejected "$hook_missing" ./scripts/doctor.sh
sed -n '/^ki_push=/{n;p;}' "$root/docs/INITIALISIERUNG.md" >> project-hooks/pre-push
cat >> project-hooks/pre-push <<'HOOK'
cat > vorhandener-hook.log
HOOK
./scripts/doctor.sh >/dev/null
./scripts/check.sh >/dev/null
assert_blocked git push "$template_url" HEAD:refs/heads/abgelehnt
[[ ! -e vorhandener-hook.log ]]

cp scripts/pre-push original-hook
sed '/^set -euo pipefail$/d' original-hook > scripts/pre-push
git remote set-url origin "$template_url"
assert_blocked ./scripts/doctor.sh
assert_blocked ./scripts/check.sh
assert_blocked git push origin HEAD:refs/heads/abgelehnt

# Ohne Abschlussmeldung darf der Projekthook selbst bei Code 0 nicht fortfahren.
sed -n '1p' original-hook > scripts/pre-push
expect 0 bash scripts/pre-push --check-push origin "$template_url"
assert_rejected 'Push-Schutz unvollständig.' ./scripts/doctor.sh
assert_rejected 'Push-Schutz unvollständig.' ./scripts/check.sh
assert_rejected 'Push-Schutz unvollständig.' git push origin HEAD:refs/heads/abgelehnt
sed -n '1,3p' original-hook > scripts/pre-push
assert_rejected 'Push-Schutz unvollständig.' git push origin HEAD:refs/heads/abgelehnt
sed -e '/^trap /d' -e '/^if \[\[ \$# == 2 \]\]; then$/,$d' original-hook > scripts/pre-push
expect 0 bash scripts/pre-push --check-setup
assert_rejected 'Push-Schutz unvollständig.' ./scripts/doctor.sh
assert_rejected 'Push-Schutz unvollständig.' ./scripts/check.sh
assert_rejected 'Push-Schutz unvollständig.' git push origin HEAD:refs/heads/abgelehnt
sed '/^if \[\[ \$# == 2 \]\]; then$/,$d' original-hook > scripts/pre-push
bash -n scripts/pre-push
assert_rejected 'Push-Schutz unvollständig.' ./scripts/doctor.sh
assert_rejected 'Push-Schutz unvollständig.' ./scripts/check.sh
assert_rejected 'Push-Schutz unvollständig.' git push origin HEAD:refs/heads/abgelehnt
[[ ! -e vorhandener-hook.log ]]
[[ -z $(git --git-dir=template.git for-each-ref) ]]
mv original-hook scripts/pre-push
git remote set-url origin "$project/own-project.git"
git push -q origin HEAD:refs/heads/eigenes-projekt
[[ $(git --git-dir=own-project.git rev-parse refs/heads/eigenes-projekt) == "$(git rev-parse HEAD)" ]]
grep -Fq 'refs/heads/eigenes-projekt' vorhandener-hook.log
git config --local --unset core.hooksPath

# Die Freigabe gehört nur dem registrierten Worktree und dessen Pfad.
git remote set-url origin "$template_url"
git config --local ki-vorlage.pflegearbeitskopie "$(pwd -P)"
scripts/pre-push --check-remotes
git push -q origin HEAD:refs/heads/vorlagenpflege
[[ $(git --git-dir=template.git rev-parse refs/heads/vorlagenpflege) == "$(git rev-parse HEAD)" ]]
git config --local --unset ki-vorlage.pflegearbeitskopie
scripts/pre-push --register-maintenance
git push -q "ssh://git@github.com/$encoded_path" HEAD:refs/heads/kodierte-pflege
[[ $(git --git-dir=template.git rev-parse refs/heads/kodierte-pflege) == "$(git rev-parse HEAD)" ]]
git worktree add -qb nebenarbeit "$project/nebenarbeit"
assert_blocked git -C nebenarbeit push origin HEAD:refs/heads/abgelehnt
(cd nebenarbeit && "$project/scripts/pre-push" --register-maintenance)
git -C nebenarbeit push -q origin HEAD:refs/heads/nebenarbeit
git push -q origin HEAD:refs/heads/hauptarbeit
[[ $(git --git-dir=template.git rev-parse refs/heads/nebenarbeit) == "$(git -C nebenarbeit rev-parse HEAD)" ]]
[[ $(git --git-dir=template.git rev-parse refs/heads/hauptarbeit) == "$(git rev-parse HEAD)" ]]

# Ein ZIP-Projekt unter der freigegebenen Vorlage darf deren Git nicht übernehmen.
mkdir zip-projekt
cp -a .local-only README.md AGENTS.md docs scripts prompts zip-projekt/
assert_rejected 'Der Projektordner liegt in einem übergeordneten Git-Repository.' zip-projekt/scripts/doctor.sh
assert_rejected 'Der Projektordner liegt in einem übergeordneten Git-Repository.' zip-projekt/scripts/check.sh
assert_blocked git -C zip-projekt push origin HEAD:refs/heads/abgelehnt

mkdir kopie
cp -a .git kopie/
assert_blocked git -C kopie push origin HEAD:refs/heads/abgelehnt
[[ -z $(git --git-dir=template.git for-each-ref refs/heads/abgelehnt) ]]

echo "Push-Schutz für wirksame Hooks, verschachtelte Kopien und Pflege-Worktrees geprüft."
