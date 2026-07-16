# vim: filetype=bash noexpandtab tabstop=4 softtabstop=4 shiftwidth=4

cd-git-root() {
	if git rev-parse >/dev/null 2>&1; then
		cd "$(git root)"
	fi
}
if alias vim >/dev/null 2>&1; then
	unalias vim
fi

if command -v lsd >/dev/null 2>&1; then
	alias ls='lsd -F'
	alias ll='ls -lg'
	alias lg='ll'
else
	alias ll='ls -l'
fi

if command -v rg >/dev/null 2>&1; then
	alias rg='rg --hidden --ignore-file $HOME/.config/rg/rgignore'
	alias rgg='$(mise which rg)'
fi

alias la='ls -a'
alias lla='ll -a'
alias ltr='ll -tr'
alias gi='git'
alias vi='vim'
alias df='df -h'
alias g='git'
alias gi='git'
alias gu='git up'
alias gl='git log'
alias gf='git fetch'
alias b='cd -'
alias cda='cd -P .'
alias cdr='cd-git-root'
alias cart='cat'
if command -v tofu >/dev/null 2>&1; then
	alias tf='tofu'
else
	alias tf='terraform'
fi

alias mi=mise
alias ms=mise
alias mir='mise run'
alias tvs='bat $(tv files)'
alias tvv='vim $(tv files)'

if command -v mise >/dev/null; then
	eval "$(mise complete bash)"
	complete -o default -F _mise mi
fi

if command -v ___git_complete >/dev/null; then
	___git_complete g __git_main
	___git_complete gi __git_main
fi
