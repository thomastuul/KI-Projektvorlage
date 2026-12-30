#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=tests/helpers.sh
source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

export GIT_CONFIG_GLOBAL="$project/git-config" GIT_CONFIG_NOSYSTEM=1
export GIT_ALLOW_PROTOCOL=ssh:file
unset GITHUB_ACTIONS
mkdir hooks
install -m 755 scripts/pre-push hooks/pre-push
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

sed -i '/^  check_target /i\    # Vor dem Push prüfen.\n
  s/^  check_target /    check_target   /' hooks/pre-push
printf '\n# Kommentar einer kompatiblen Fassung\n' >> hooks/pre-push
./scripts/doctor.sh >/dev/null
./scripts/check.sh >/dev/null
assert_blocked git push "$template_url" HEAD:refs/heads/abgelehnt
git push -q origin HEAD:refs/heads/kompatibler-hook
[[ $(git --git-dir=own-project.git rev-parse refs/heads/kompatibler-hook) == "$(git rev-parse HEAD)" ]]

hook_missing='Im wirksamen pre-push-Hook fehlt ein kompatibler Push-Schutz.'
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
sed -i '2s/: 1$/: 2/' hooks/pre-push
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
cat > vorhandener-hook.log
HOOK
./scripts/doctor.sh >/dev/null
./scripts/check.sh >/dev/null
assert_blocked git push "$template_url" HEAD:refs/heads/abgelehnt
[[ ! -e vorhandener-hook.log ]]

# Die Projektprüfung muss auch bei einem stillen Abbruch mit Code 0 fehlschlagen.
cp scripts/pre-push original-hook
sed -e '/^trap /d' -e '/^if \[\[ \$# == 2 \]\]; then$/,$d' original-hook > scripts/pre-push
expect 0 bash scripts/pre-push --check-setup
assert_rejected 'Push-Schutz unvollständig.' ./scripts/doctor.sh
assert_rejected 'Push-Schutz unvollständig.' ./scripts/check.sh
sed '/^if \[\[ \$# == 2 \]\]; then$/,$d' original-hook > scripts/pre-push
bash -n scripts/pre-push
git remote set-url origin "$template_url"
assert_rejected 'Push-Schutz unvollständig.' ./scripts/doctor.sh
assert_rejected 'Push-Schutz unvollständig.' ./scripts/check.sh
assert_rejected 'Push-Schutz unvollständig.' git push origin HEAD:refs/heads/abgelehnt
[[ ! -e vorhandener-hook.log ]]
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
