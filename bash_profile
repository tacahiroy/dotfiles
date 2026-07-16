#!/bin/bash
# vim: filetype=bash noexpandtab tabstop=4 softtabstop=4 shiftwidth=4
#
# Tacahiroy's bash_profile
#
# Copyright © 2022-2026 Takahiro YOSHIHARA <tacahiroy@gmail.com>
#
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.
# shellcheck disable=SC1090,SC1091

umask 0022

set-path() {
	local dir="${1:-}"
	local priotiry="${2:-}"

	if [ ! -d "${dir}" ]; then
		return
	fi

	if echo "$PATH" | tr ':' '\n' | grep "${dir}" >/dev/null 2>&1; then
		return
	fi

	if [ -n "${priotiry}" ]; then
		PATH=${dir}:$PATH
	else
		PATH=$PATH:${dir}
	fi
}

has-command() {
	command -v "${1:-}" >/dev/null 2>&1
}

case "$(uname -r)" in
MSYS*) PLATFORM=msys ;;
*microsoft* | *Microsoft*) PLATFORM=wsl ;;
*Darwin*) PLATFORM=macos ;;
*) PLATFORM=linux ;;
esac
export PLATFORM

export LANG=en_US.UTF-8
export SHELL=/bin/bash
export GIT_ROOT=$HOME/dev/src
GOPATH=$(dirname "${GIT_ROOT}")
export GOPATH
export EDITOR=vim
export PAGER=less
export LESS='-R'
# export BAT_THEME=OneHalfLight
export BAT_THEME='Catppuccin Latte'

set-path "$HOME/bin" 1
set-path "$HOME/.local/bin" 1
set-path "$HOME/.cargo/bin"
set-path "$GOPATH/bin"
set-path "/usr/local/bin"
set-path "$HOME/.yarn/bin"
set-path "$HOME/.npm-global/bin" 1
set-path "$HOME/opt/vim/bin" 1
set-path "$HOME/.krew/bin" 1
set-path "$HOME/.local/share/npm/bin" 1

export PATH

if has-command mise; then
	eval "$(mise activate bash)"
fi

if [ "${PLATFORM}" = wsl ] && [ ! -d /wslg ]; then
	DISPLAY=:0
	export DISPLAY
	export BROWSER='/mnt/c/Windows/System32/rundll32.exe url.dll,FileProtocolHandler'
fi

# if running bash
if [ -n "$BASH_VERSION" ]; then
	# include .bashrc if it exists
	if [ -f "$HOME/.bashrc" ]; then
		# shellcheck source=~/.bashrc
		. "$HOME/.bashrc"
	fi
fi

if [ -f "$HOME/.bash_aliases" ]; then
	# shellcheck source=/dev/null
	. "$HOME/.bash_aliases"
fi

r=$(command -v fzy)
if [ -n "${r}" ]; then
	FILTER_CMD="${r}"
	# sk
	# FILTER_OPTIONS='--height 50% --reverse'
	# fzy
	FILTER_OPTIONS='--lines 20'
	export FILTER_CMD FILTER_OPTIONS
fi

fd=$(command -v fd 2>/dev/null)
if [ -n "${fd}" ]; then
	FIND="${fd}"
	FINDO=
	export FIND FINDO
fi

export SHELLCHECK_OPTS="-e SC2016 -e SC1090"

if has-command aws; then
	complete -C aws_completer aws
fi

if has-command terraform; then
	complete -C "$(command -v terraform)" terraform
	# Enable plugin cache dir for Terraform
	export TF_PLUGIN_CACHE_DIR="$HOME/.terraform.d/plugin-cache"
fi

if has-command tofu; then
	complete -C "$(command -v tofu)" tofu
	# Enable plugin cache dir for tofu
	export TF_PLUGIN_CACHE_DIR="$HOME/.terraform.d/plugin-cache"
fi

if has-command kubectl; then
	# shellcheck source=/dev/null
	. <(kubectl completion bash)
	alias k=kubectl
	alias kk='kubectl krew'
	complete -o default -F __start_kubectl k
fi

if has-command todo.sh; then
	# shellcheck source=/dev/null
	. ~/opt/todotxt/share/bash-completion/todo.sh
	alias t=todo.sh
	complete -o default -F _todo t
fi

if has-command zoxide; then
	# https://github.com/ajeetdsouza/zoxide
	eval "$(zoxide init --cmd z bash)"
fi

if has-command oh-my-posh; then
	if [ -z "${HERDR_ENV:-}" ]; then
		OMP_CONFIG="$HOME/.config/oh-my-posh/themes/cert-mod.omp.yaml"
	else
		OMP_CONFIG="$HOME/.config/oh-my-posh/themes/cinnamon.omp.yaml"
	fi

	eval "$(oh-my-posh init bash -c "${OMP_CONFIG}")"
fi

if [ -f "/usr/share/bash-completion/completions/git" ]; then
	. "/usr/share/bash-completion/completions/git"
fi

if has-command entire; then
	# Entire CLI shell completion
	eval "$(entire completion bash)"
fi

if [ -n "${FILTER_CMD}" ]; then
	# shellcheck source=/dev/null
	[ -f "$HOME/.bash/selectors.sh" ] && . "$HOME/.bash/selectors.sh"
fi

# https://github.com/max-sixty/worktrunk
if has-command wt; then
	eval "$(command wt config shell init bash)"
fi

if has-command direnv; then
	eval "$(direnv hook bash)"
fi
