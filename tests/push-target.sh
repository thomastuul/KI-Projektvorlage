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
if [[ ${!#} == 'git-upload-pack '* ]]; then
  exec git-upload-pack "$TEMPLATE_TEST_REMOTE"
fi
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
  local message=$1 before
  before=$(git --git-dir=template.git for-each-ref)
  shift
  local output
  if output=$("$@" 2>&1) || [[ $output != *"$message"* ]]; then
    printf 'Sperre fehlt bei %s\n%s\n' "$*" "$output" >&2
    exit 1
  fi
  [[ $(git --git-dir=template.git for-each-ref) == "$before" ]]
}

assert_blocked() {
  assert_rejected 'Push-Ziel ist die KI-Projektvorlage.' "$@"
}

bash scripts/install-push-hook.sh
cmp scripts/pre-push hooks/pre-push
cmp scripts/push-guard.sh hooks/ki-push-guard-v5.sh

# A01/A02: Echte Kopie mit unverändertem origin, danach auf eigenes Ziel umstellen.
git clone -q "$template_url" projektkopie
[[ $(git -C projektkopie remote get-url --push origin) == "$template_url" ]]
git -C projektkopie -c user.name=Test -c user.email=test@example.invalid commit --allow-empty -qm Projekt
assert_blocked git -C projektkopie push origin HEAD:refs/heads/projekt
git -C projektkopie remote set-url origin "$project/own-project.git"
git -C projektkopie push -q origin HEAD:refs/heads/projekt
[[ $(git --git-dir=own-project.git rev-parse refs/heads/projekt) == "$(git -C projektkopie rev-parse HEAD)" ]]

# A04: Das erste Ziel kann schon aktualisiert sein. Die Vorlage bleibt leer.
assert_blocked git push origin HEAD:refs/heads/mehrere
[[ $(git --git-dir=own-project.git rev-parse refs/heads/mehrere) == "$(git rev-parse HEAD)" ]]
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

# A06: Unprüfbare Eingaben sind keine Freigabe.
assert_rejected 'Push-Ziel konnte nicht geprüft werden.' hooks/pre-push origin \
  'https://github.com/thomastuul/KI%00-Projektvorlage.git'

# D05/E02: Bei einem bloßen Namen kann Git ein anderes Programm im PATH
# starten. Auch eine intakte Datei im Stammordner belegt dann keinen Schutz.
(
  mkdir suchpfad
  printf '%s\n' '#!/bin/sh' 'touch fremder-hook-gestartet' > suchpfad/pre-push
  chmod +x suchpfad/pre-push
  export PATH="$project/suchpfad:$PATH"
  git config --local core.hooksPath .
  assert_rejected 'core.hooksPath' bash scripts/install-push-hook.sh
  [[ ! -e pre-push && ! -e ki-push-guard-v5.sh ]]

  git config --local core.hooksPath "$project"
  bash scripts/install-push-hook.sh
  ./scripts/doctor.sh >/dev/null
  ./scripts/check.sh >/dev/null
  assert_blocked git push "$template_url" HEAD:refs/heads/abgelehnt
  for path in . ./; do
    git config --local core.hooksPath "$path"
    assert_rejected 'Integrität nicht prüfbar' ./scripts/doctor.sh
    assert_rejected 'Integrität nicht prüfbar' ./scripts/check.sh
    assert_rejected 'core.hooksPath' bash scripts/install-push-hook.sh
  done
  [[ ! -e fremder-hook-gestartet ]]
  cmp scripts/pre-push pre-push
)

# D05: Der von Git durchlaufene Pfad muss erreichbar bleiben.
git config --local core.hooksPath 'tools/../.githooks'
expect 1 bash scripts/install-push-hook.sh
[[ ! -e tools && ! -e .githooks/pre-push ]]
mkdir tools
bash scripts/install-push-hook.sh
./scripts/doctor.sh >/dev/null
./scripts/check.sh >/dev/null
assert_blocked git push "$template_url" HEAD:refs/heads/abgelehnt
mv tools verschoben
for command in ./scripts/doctor.sh ./scripts/check.sh; do
  assert_rejected 'tools/../.githooks/pre-push | installiert fehlt' "$command"
done
git config --local core.hooksPath .githooks
git remote remove origin
./scripts/doctor.sh >/dev/null
./scripts/check.sh >/dev/null
assert_blocked git push "$template_url" HEAD:refs/heads/abgelehnt
git remote add origin "$project/own-project.git"

# D01–D07: Migration eines individuellen Hooks an einem relativen hooksPath.
git config --local core.hooksPath project-hooks
mkdir project-hooks
cat > project-hooks/pre-push <<'HOOK'
#!/bin/sh
# Bisherige Einbindung vor eigenen Befehlen
ki_push=$(bash ./scripts/pre-push --check-push "$@") || exit $?
[ "$ki_push" = PUSH_OK ] || { echo "Push-Schutz unvollständig." >&2; exit 1; }
printf '%s\n' "$@" > arguments
cat > references
exit "${LOCAL_RESULT:-0}"
HOOK
chmod +x project-hooks/pre-push
assert_rejected 'Integrität fehlerhaft' ./scripts/doctor.sh
assert_rejected 'Integrität fehlerhaft' ./scripts/check.sh
GITHUB_ACTIONS=true ./scripts/check.sh >/dev/null
touch .template-state
assert_rejected 'Integrität fehlerhaft' ./scripts/check.sh
mv .template-state marker-erledigt
assert_rejected 'Vorhandenen pre-push-Hook erhalten' bash scripts/install-push-hook.sh
mv project-hooks/pre-push saved-hook
sed '2,4d' saved-hook > project-hooks/pre-push.local
chmod +x project-hooks/pre-push.local
assert_rejected 'mit --with-local' bash scripts/install-push-hook.sh
bash scripts/install-push-hook.sh --with-local
./scripts/doctor.sh >/dev/null
./scripts/check.sh >/dev/null
assert_blocked git push "$template_url" HEAD:refs/heads/abgelehnt
[[ ! -e arguments && ! -e references ]]
git push -q origin HEAD:refs/heads/eigenes-projekt HEAD:refs/heads/zweiter
printf '%s\n' origin "$project/own-project.git" | cmp - arguments
head_id=$(git rev-parse HEAD)
zero=${head_id//?/0}
for ref in eigenes-projekt zweiter; do
  [[ $(git --git-dir=own-project.git rev-parse "refs/heads/$ref") == "$head_id" ]]
  printf 'HEAD %s refs/heads/%s %s\n' "$head_id" "$ref" "$zero"
done > expected
cmp expected references
LOCAL_RESULT=23 expect 23 project-hooks/pre-push origin "$project/own-project.git" </dev/null
LOCAL_RESULT=23 expect 1 git push origin HEAD:refs/heads/zusatzfehler
grep -Fq 'refs/heads/zusatzfehler' references
[[ -z $(git --git-dir=own-project.git for-each-ref refs/heads/zusatzfehler) ]]
git config --local --unset core.hooksPath

# Gemeinsame Hooks laufen auch ohne Projektdateien und laden keinen Projektcode.
git init -q -b master fremd
git -C fremd -c user.name=Test -c user.email=test@example.invalid -c commit.gpgsign=false commit --allow-empty -qm Start
git -C fremd push -q "$project/own-project.git" HEAD:refs/heads/fremd
[[ $(git --git-dir=own-project.git rev-parse refs/heads/fremd) == "$(git -C fremd rev-parse HEAD)" ]]
mkdir fremd/scripts
echo 'touch ausgeführt' > fremd/scripts/push-guard.sh
assert_blocked git -C fremd push "$template_url" HEAD:refs/heads/abgelehnt
[[ ! -e fremd/ausgeführt ]]
[[ -z $(git --git-dir=template.git for-each-ref) ]]

# Die Freigabe gehört nur dem registrierten Worktree und dessen Pfad.
git remote set-url origin "$template_url"
git config --local ki-vorlage.pflegearbeitskopie "$(pwd -P)"
GITHUB_ACTIONS=true ./scripts/check.sh >/dev/null
git push -q origin HEAD:refs/heads/vorlagenpflege
[[ $(git --git-dir=template.git rev-parse refs/heads/vorlagenpflege) == "$(git rev-parse HEAD)" ]]
git config --local --unset ki-vorlage.pflegearbeitskopie
bash scripts/install-push-hook.sh --register-maintenance
git push -q "ssh://git@github.com/$encoded_path" HEAD:refs/heads/kodierte-pflege
[[ $(git --git-dir=template.git rev-parse refs/heads/kodierte-pflege) == "$(git rev-parse HEAD)" ]]
git worktree add -qb nebenarbeit "$project/nebenarbeit"
assert_blocked git -C nebenarbeit push origin HEAD:refs/heads/abgelehnt
(cd nebenarbeit && cp -a "$project/scripts" . && bash scripts/install-push-hook.sh --register-maintenance)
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
