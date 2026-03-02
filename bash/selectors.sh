#!/usr/bin/env bash

F=${FILTER_CMD:-fzy}
FO=${FILTER_OPTIONS:-'--height 50%'}
FIND=${FILTER_FIND:-find}
FINDO=${FINDO:--maxdepth 5 ! -path '*/.git/*' -type f}

SELECTOR_HIST_PROMPT_OPT="--prompt=HIST> "
SELECTOR_DIR_PROMPT_OPT="--prompt=CD> "
SELECTOR_FILE_PROMPT_OPT="--prompt=FILE> "
SELECTOR_MRU_PROMPT_OPT="--prompt=MRU> "
SELECTOR_GIT_REPO_PROMPT_OPT="--prompt=REPO> "
SELECTOR_VIRTUALENV_PROMPT_OPT="--prompt=VIRTUALENV> "

ghq_root() {
    git config ghq.root | head -1
}

select_history() {
    # shellcheck disable=SC2086
    READLINE_LINE=$(fc -nl 1 | sed 's/^[\t ]*//g' | \
        eval "tac" | \
        ${F} ${FO} "${SELECTOR_HIST_PROMPT_OPT}")
    READLINE_POINT=${#READLINE_LINE}
}

select_dir() {
    # shellcheck disable=SC2086
    READLINE_LINE="cd $(find . -mindepth 1 -maxdepth 5 -type d ! -path '*/.git*' 2>&1 | \
        ${F} ${FO} "${SELECTOR_DIR_PROMPT_OPT}")"
    READLINE_POINT=${#READLINE_LINE}
}

select_dir_hist() {
    # shellcheck disable=SC2086
    READLINE_LINE="cd $(_z -s 2>&1 | awk '{ print $2 }' | \
        ${F} ${FO} "${SELECTOR_DIR_PROMPT_OPT}")"
    READLINE_POINT=${#READLINE_LINE}
}

select_file_hist() {
    local cmd=${READLINE_LINE:-${EDITOR:-vim}}

    # shellcheck disable=SC2086
    READLINE_LINE="${cmd} $(${FIND} . "${FINDO}" | \
        ${F} ${FO} "${SELECTOR_FILE_PROMPT_OPT}")"
    READLINE_POINT=${#READLINE_LINE}
}

select_file() {
    local cmd=${READLINE_LINE:-${EDITOR:-vim}}

    # shellcheck disable=SC2086
    if READLINE_LINE="${cmd} $(rg --files --sort path | \
        ${F} ${FO} "${SELECTOR_FILE_PROMPT_OPT}")"; then
        if [ -n "${READLINE_LINE}" ];  then
            READLINE_POINT=${#READLINE_LINE}
        fi
    fi
}

# Search MRU file using ctrlp.vim's MRU file list
select_ctrlpvim_mru() {
    local ctrlp_mrufile=$HOME/.cache/ctrlp/mru/cache.txt
    local _file
    if [ -f "${ctrlp_mrufile}" ]; then
        # shellcheck disable=SC2086
        _file=$(${F} ${FO} "${SELECTOR_MRU_PROMPT_OPT}" <"${ctrlp_mrufile}")
        if [ -n "${_file}" ] && [ -f "${_file}" ]; then
            READLINE_LINE="$EDITOR ${_file}"
            READLINE_POINT=${#READLINE_LINE}
        fi
    fi
}

# Open ssh connection
select_ssh() {
    local _khost
    local _chost
    _khost=$(grep -o '^\S\+' "$HOME/.ssh/known_hosts" | tr -d '[]' | tr ',' '\n' | sort)
    _chost=$(grep '^Host ' "$HOME/.ssh/config" | sed 's/^Host //' | grep -v '\*\|?' | tr ' ' '\n' | sort)

    if [ -z "${_khost}" ] && [ -z "${_chost}" ]; then
        return
    fi

    local _host
    _host=$(printf "%s\n%s" "${_khost}" "${_chost}" | ${F})

    if [ -z "${_host}" ]; then
        return
    fi

    if [ -n "${_host}" ] && [ -n "${TMUX}" ]; then
        eval "tmux neww -n ${_host} 'ssh ${_host}'"
    else
        eval "ssh ${_host}"
    fi
}

select_git_repo() {
    local list_cmd
    if [ -n "${GHQ}" ]; then
        list_cmd="${GHQ} list -p"
    else
        list_cmd="find $(ghq_root) -maxdepth 4 -type d -name .git | xargs dirname"
    fi

    local _repo
    # shellcheck disable=SC2086
    _repo=$( (eval "${list_cmd}") | ${F} ${FO} "${SELECTOR_GIT_REPO_PROMPT_OPT}" )

    if [ -n "${_repo}" ]; then
        cmdline=${READLINE_LINE:-cd}
        READLINE_LINE="${cmdline} ${_repo}"
        READLINE_POINT=${#READLINE_LINE}
    fi
}

select_git_branch() {
    if ! git rev-parse --git-dir >/dev/null 2>&1; then
        echo Not a git repository
        return
    fi

    local _is_all
    local _git_branch_opts

    _is_all="$1"
    if [ "${_is_all}" = yes ]; then
        _git_branch_opts="--all"
    fi

    local _branches _branch _current

    _current="$(git branch --show-current)"
    _branches="$(git branch ${_git_branch_opts} | grep -v "${_current}\$" | sed 's/^\s*remotes\/origin\///; s/^\s*//; s/+//' | sort -u)"
    # shellcheck disable=SC2086
    _branch="$(echo "${_branches}" | ${F} ${FO} --prompt='BRANCH> ')"

    _branch=${_branch//[[:space:]]}

    local cmd wt_dir
    if [ -n "${_branch}" ]; then
        if git worktree list --porcelain | grep -q "^branch[\t ]refs/heads/${_branch}\$"; then
            wt_dir="$(git worktree list --porcelain | grep -B 2 "^branch[\t ]refs/heads/${_branch}\$" | grep worktree | awk '{ print $2 }')"
            cmd="cd ${wt_dir}"
        else
            cmd="git switch ${_branch}"
        fi

        if [ "${#READLINE_LINE}" -eq 0 ]; then
            READLINE_LINE="${cmd}"
        else
            READLINE_LINE="${READLINE_LINE}${_branch}"
        fi
        READLINE_POINT=${#READLINE_LINE}
    fi
}

select_git_worktree() {
    if ! git rev-parse --git-dir >/dev/null 2>&1; then
        echo Not a git repository
        return
    fi

    _worktrees="$(git worktree list)"
    # shellcheck disable=SC2086
    _line="$(echo "${_worktrees}" | "${F}" ${FO} --prompt='WORKTREE> ')"
    _worktree="${_line%%[[:space:]]*}"

    if [ -n "${_worktree}" ]; then
        READLINE_LINE="${READLINE_LINE} ${_worktree}"
        READLINE_POINT=${#READLINE_LINE}
    fi
}

is_git_repo() {
    git rev-parse --git-dir >/dev/null 2>&1
}

select_git_tag() {
    if ! is_git_repo; then
        echo Not a git repository
        return
    fi

    local _tags
    local _tag

    _tags="$(git --no-pager tag -l | sort)"
    # shellcheck disable=SC2086
    _tag="$(echo "${_tags}" | ${F} ${FO} --prompt='TAG> ')"

    if [ -n "${_tag}" ]; then
        if [ "${#READLINE_LINE}" -eq 0 ]; then
            READLINE_LINE="git switch ${_tag}"
        else
            READLINE_LINE="${READLINE_LINE} ${_tag}"
        fi
        READLINE_POINT=${#READLINE_LINE}
    fi
}

select_git_branch_all() {
    select_git_branch yes
}

select_tmux_buffer() {
    local buf
    # shellcheck disable=SC2086
    buf=$(tmux list-buffer -F '#{buffer_name}:#{buffer_sample}' \
            | ${F} ${FO} "--prompt=BUFFER>")

    local tmpfile
    if [ -n "${buf}" ]; then
        tmpfile=$(mktemp)
        echo "${buf}" | cut -d: -f1 | xaro aaa | tmux set-buffer -ws -I@ tmux save-buffer -b @ "${tmpfile}"
        tmux load-buffer -w "${tmpfile}"
        rm -f "${tmpfile}"
    fi
}

if mise ls -g ghq >/dev/null; then
    GHQ='mise x ghq -- ghq'
elif command -v ghq >/dev/null 2>&1; then
    GHQ=$(command -v ghq)
else
    GHQ=
fi


if command -v pet >/dev/null; then
    pet-select() {
    BUFFER=$(pet search --query "$READLINE_LINE")
    READLINE_LINE=$BUFFER
    READLINE_POINT=${#BUFFER}
    }
    bind -x '"\C-g\C-r": pet-select'
fi

copy_command_line() {
    if [ "${#READLINE_LINE}" -gt 0 ]; then
        tmux set-buffer -w "${READLINE_LINE}"
    fi
}

bind -x '"\C-gh"':"\"select_history\""
bind -x '"\C-t"':"\"select_ctrlpvim_mru\""
bind -x '"\C-gd\,"':"\"select_dir\""
bind -x '"\C-gD"':"\"select_dir_hist\""
bind -x '"\C-gf"':"\"select_file\""
bind -x '"\C-gF"':"\"select_file_hist\""
bind -x '"\C-g\C-p"':"\"select_git_repo\""
bind -x '"\C-g\C-b"':"\"select_git_branch\""
bind -x '"\C-g\C-a"':"\"select_git_branch_all\""
bind -x '"\C-g\C-t"':"\"select_git_tag\""
bind -x '"\C-gw"':"\"select_git_worktree\""
bind -x '"\C-gb"':"\"select_tmux_buffer\""
bind -x '"\C-gy"':"\"copy_command_line\""
