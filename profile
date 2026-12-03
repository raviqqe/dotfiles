#!/bin/sh

export BLOCKSIZE=K
export EDITOR=nvim
export LC_ALL=en_US.UTF-8
export MANWIDTH=tty
export PAGER=less

export PATH=$HOME/.local/bin:$PATH

# Homebrew

if [ $(uname) = Linux ]; then
  base=/home/linuxbrew/.linuxbrew
else
  base=/opt/homebrew
fi

for directory in \
  bin \
  sbin \
  opt/llvm/bin \
  opt/ruby/bin \
  opt/rustup/bin; do
  export PATH=$base/$directory:$PATH
done

# Languages

## Go

export GOPATH=$HOME/.go
export GO111MODULE=on
export PATH=$GOPATH/bin:$PATH

## Haskell

export PATH=$HOME/.cabal/bin:$PATH

## OCaml

export PATH=$HOME/.opam/default/bin:$PATH

## Rust

export PATH=$HOME/.cargo/bin:$PATH
export OPENSSL_STATIC=1 # for openssl-sys

## Node.js

export NODE_OPTIONS=--max-old-space-size=4096
export PNPM_HOME=$HOME/.local/share/pnpm
export PATH=$PNPM_HOME/bin:$PATH

## Scheme

export PATH=/opt/homebrew/opt/gambit-scheme/bin:$PATH

# Tools

## git

unset SSH_ASKPASS

## ghq

export GHQ_ROOT=$HOME/src

## android

export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/platform-tools

## cucumber

export CUCUMBER_PUBLISH_ENABLED=

## fzf

export FZF_DEFAULT_OPTS='--exit-0 --select-1'

## skim

export SKIM_DEFAULT_OPTIONS='--ansi --exit-0 --select-1'

## ssh

for socket in \
  "$HOME/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock" \
  "$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"; do
  if [ -S "$socket" ]; then
    export SSH_AUTH_SOCK="$socket"
    break
  fi
done

# Custom profiles

export CACHED_PROFILE=$HOME/.cache/profile

local_profile=$HOME/.local/etc/profile

for file in $CACHED_PROFILE $local_profile; do
  if [ -r $file ]; then
    . $file
  fi
done
