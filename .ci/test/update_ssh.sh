#!/bin/sh

set -e

root=$(cd "$(dirname "$0")/../.." && pwd)
command=$root/local/bin/update-ssh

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

key_file() (
  run_home git config --type path user.signingKey
)

signer() (
  echo "$(run_home git config user.email) namespaces=\"git\" $(cut -d ' ' -f 1,2 "$(key_file).pub")"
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

# SSH

write_ssh_config() (
  update_ssh

  assert_equal "$(cat "$home/.ssh/local")" "Host github.com
  IdentityFile ~/.ssh/$(basename "$(key_file)")
  IdentitiesOnly yes"
  assert_equal "$(find "$home/.ssh/local" -perm 600)" "$home/.ssh/local"
)

keep_ssh_config() (
  echo 'Host example.com' >"$home/.ssh/local"
  update_ssh

  assert_equal "$(cat "$home/.ssh/local")" "Host example.com"
)

# Signers

add_signer() (
  update_ssh

  assert_equal "$(cat "$home/.ssh/signers")" "$(signer)"
)

keep_other_signer() (
  ssh-keygen -q -t ed25519 -N '' -f "$home/key"
  signers="other@example.com namespaces=\"git\" $(cut -d ' ' -f 1,2 "$home/key.pub")"
  echo "$signers" >"$home/.ssh/signers"
  update_ssh

  assert_equal "$(cat "$home/.ssh/signers")" "$signers
$(signer)"
)

fail_without_email() (
  git config --file "$home/.config/git/config" --unset user.email

  assert_fails update_ssh
  assert_fails test -s "$home/.ssh/signers"
)

# Git

set_signing_key() (
  update_ssh

  file=$(key_file)

  assert_equal "$(dirname "$file")" "$home/.ssh"
  assert_file "$file"
  assert_file "$file.pub"
)

keep_git_config() (
  echo '[user]
signingKey = ~/.ssh/id_rsa' >"$home/.config/git/local"
  update_ssh

  assert_equal "$(cat "$home/.config/git/local")" "[user]
signingKey = ~/.ssh/id_rsa"
)

sign_commit() (
  update_ssh
  run_home git init -q "$home/repository"
  run_home git -C "$home/repository" commit -q --allow-empty -m Test

  assert_equal "$(run_home git -C "$home/repository" log -1 --format=%G?)" G
)

# Updates

run_twice() (
  update_ssh
  files=$(checksums)
  update_ssh

  assert_equal "$(checksums)" "$files"
)

for name in $(sed -n '1,/^run() ($/d; s/^\([^ ]*\)() ($/\1/p' "$0"); do
  run "$name"
done
