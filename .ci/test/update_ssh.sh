#!/bin/sh

set -e

root=$(cd "$(dirname "$0")/../.." && pwd)
command=$root/local/bin/update-ssh

if [ $(uname) = Darwin ]; then
  key_file=id_ecdsa_sk_rk_ssh
  key_type=sk-ecdsa-sha2-nistp256@openssh.com
else
  key_file=id_ed25519
  key_type=ssh-ed25519
fi

fail() (
  printf '%s\n' "$@" >&2
  exit 1
)

assert_equal() (
  if [ "$1" != "$2" ]; then
    fail "Expected \"$2\" but got:" "$1"
  fi
)

assert_file() (
  if [ ! -f "$1" ]; then
    fail "Expected file: $1"
  fi
)

assert_fails() (
  if "$@" >/dev/null 2>&1; then
    fail "Unexpected success: $*"
  fi
)

run_home() (
  if [ $(uname) = Darwin ]; then
    set -- SSH_SK_PROVIDER=/usr/lib/ssh-keychain.dylib "$@"
  fi

  env -i PATH="$PATH" HOME="$home" "$@"
)

update_ssh() (
  run_home "$command" </dev/null
)

key_signer() (
  echo "$(run_home git config user.email) namespaces=\"git\" $(cut -d ' ' -f 1,2 "$home/.ssh/$key_file.pub")"
)

checksums() (
  cksum "$home/.ssh"/* "$home/.config/git/local"
)

run() (
  home=$(mktemp -d)
  trap 'rm -rf "$home"' EXIT

  mkdir -p "$home/.config/git" "$home/.ssh"
  cp "$root/config/git/config" "$home/.config/git/config"

  echo "$1"
  "$1"
)

# Keys

create_key() (
  update_ssh

  assert_file "$home/.ssh/$key_file"
  assert_file "$home/.ssh/$key_file.pub"
  assert_equal "$(cut -d ' ' -f 1 "$home/.ssh/$key_file.pub")" "$key_type"
)

# SSH

write_ssh_config() (
  update_ssh

  assert_equal "$(cat "$home/.ssh/local")" "Host github.com
  IdentityFile ~/.ssh/$key_file
  IdentitiesOnly yes"
)

keep_ssh_config() (
  echo 'Host example.com' >"$home/.ssh/local"
  update_ssh

  assert_equal "$(cat "$home/.ssh/local")" "Host example.com"
)

keep_ssh_config_private() (
  update_ssh

  assert_equal "$(find "$home/.ssh/local" -perm 600)" "$home/.ssh/local"
)

# Signers

add_signer() (
  update_ssh

  assert_equal "$(cat "$home/.ssh/signers")" "$(key_signer)"
)

keep_other_signer() (
  signer='other@example.com namespaces="git" ssh-ed25519 key'
  echo "$signer" >"$home/.ssh/signers"
  update_ssh

  assert_equal "$(cat "$home/.ssh/signers")" "$signer
$(key_signer)"
)

fail_without_email() (
  git config --file "$home/.config/git/config" --unset user.email

  assert_fails update_ssh
  assert_fails test -s "$home/.ssh/signers"
)

# Git

set_signing_key() (
  update_ssh

  assert_equal "$(git config --file "$home/.config/git/local" user.signingKey)" "~/.ssh/$key_file"
  assert_equal "$(cat "$home/.config/git/config")" "$(cat "$root/config/git/config")"
)

keep_git_config() (
  config='[user]
signingKey = ~/.ssh/id_rsa'
  echo "$config" >"$home/.config/git/local"
  update_ssh

  assert_equal "$(cat "$home/.config/git/local")" "$config"
)

sign_commit() (
  update_ssh
  run_home git init -q "$home/repository"
  run_home git -C "$home/repository" commit -q --allow-empty -m Test

  assert_equal "$(run_home git -C "$home/repository" log -1 --format=%G?)" G
)

# Reruns

change_nothing_on_rerun() (
  update_ssh
  checksums=$(checksums)
  update_ssh

  assert_equal "$(checksums)" "$checksums"
)

for name in $(sed -n '1,/^run() ($/d; s/^\([^ ]*\)() ($/\1/p' "$0"); do
  run "$name"
done
