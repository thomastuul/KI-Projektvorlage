#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=tests/helpers.sh
source "$(dirname "${BASH_SOURCE[0]}")/helpers.sh"

export GIT_CONFIG_GLOBAL="$project/git-config" GIT_CONFIG_NOSYSTEM=1
mkdir hooks
install -m 755 scripts/pre-push hooks/pre-push
git config --global core.hooksPath "$project/hooks"

git init -q --bare template.git
git init -q --bare own-project.git
git init -q -b master
git -c user.name=Test -c user.email=test@example.invalid -c commit.gpgsign=false commit --allow-empty -qm Start

# Eine GitHub-Adresse verwenden, aber den SSH-Transport lokal enden lassen.
export TEMPLATE_TEST_REMOTE="$project/template.git"
export GIT_SSH_VARIANT=ssh GIT_SSH="$project/local-ssh"
cat > "$GIT_SSH" <<'SSH'
#!/usr/bin/env bash
set -euo pipefail
[[ ${!#} == 'git-receive-pack '* ]]
exec git-receive-pack "$TEMPLATE_TEST_REMOTE"
SSH
chmod +x "$GIT_SSH"

template_url=git@github.com:thomastuul/KI-Projektvorlage.git
git remote add origin "$project/own-project.git"
git remote set-url --add --push origin "$project/own-project.git"
git remote set-url --add --push origin "$template_url"

assert_blocked() {
  local output
  if output=$("$@" 2>&1) || [[ $output != *'Push-Ziel ist die KI-Projektvorlage.'* ]]; then
    printf 'Sperre fehlt bei %s\n%s\n' "$*" "$output" >&2
    exit 1
  fi
}

assert_blocked ./scripts/doctor.sh
assert_blocked ./scripts/check.sh
assert_blocked git push "$template_url" HEAD:refs/heads/abgelehnt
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
git push -q origin HEAD:refs/heads/eigenes-projekt
[[ $(git --git-dir=own-project.git rev-parse refs/heads/eigenes-projekt) == "$(git rev-parse HEAD)" ]]

# Die Freigabe gehört nur dem registrierten Pfad, auch bei einer Kopie von .git.
git config --local ki-vorlage.pflegearbeitskopie "$(pwd -P)"
git remote set-url origin "$template_url"
scripts/pre-push --check-remotes
git push -q origin HEAD:refs/heads/vorlagenpflege
[[ $(git --git-dir=template.git rev-parse refs/heads/vorlagenpflege) == "$(git rev-parse HEAD)" ]]
mkdir kopie
cp -a .git kopie/
assert_blocked git -C kopie push origin HEAD:refs/heads/abgelehnt
[[ -z $(git --git-dir=template.git for-each-ref refs/heads/abgelehnt) ]]

echo "Push-Schutz für Projektkopie, eigenes Projekt und Pflege-Arbeitskopie geprüft."
