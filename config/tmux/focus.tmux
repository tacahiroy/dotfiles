#!/bin/bash

##
# A tiny tmux utility to focus on a pane that is running the given command.
#

set -Cueo pipefail

start_command_pat=${1:-}

if [ -z "${start_command_pat}" ]; then
    exit
fi

if lsp=$(tmux lsp -F '#{pane_index} #{pane_start_command} #{pane_active}' | grep "${start_command_pat}"); then
    pane_active="$(echo "${lsp}" | cut -d ' ' -f 3)"
    pane_index="$(echo "${lsp}" | cut -d ' ' -f 1)"
    if [ "${pane_active}" -eq 0 ]; then
        tmux selectp -t "${pane_index}"
    else
        tmux selectp -t :.+
    fi
fi
