#!/usr/bin/env bash
# -*- coding: utf-8 -*-
# region header
# Copyright Torben Sickert (info["~at~"]tsickert.com) 16.12.2012

# License
# -------

# This library written by Torben Sickert stands under a creative commons naming
# 4.0 international license.
# See https://creativecommons.org/licenses/by/4.0/deed.de
# endregion
# shellcheck source=SCRIPTDIR/get-bashlink.sh
source get-bashlink

if [[ "$*" != '' ]] && [[ "$*" != UNKNOWN ]]; then
    if (( HOST_USER_ID == 0 )); then
        bl.logging.info "Run command \"$*\" as root user."

        # NOTE: A shell (as pid 1) runs traps only after its foreground
        # command has finished. So the command runs in background and stop
        # signals are forwarded to it (and its processes) to let it stop
        # gracefully.
        # NOTE: Job control runs the command in its own process group.
        set -m
        eval "$*" &
        declare -i command_process_id=$!
        set +m
        for signal in INT QUIT TERM; do
            # shellcheck disable=SC2064
            trap \
                "kill -$signal -- -$command_process_id 2>/dev/null" \
                "$signal"
        done
        declare -i result=0
        while kill -0 "$command_process_id" 2>/dev/null; do
            wait "$command_process_id"
            result=$?
        done
        exit $result
    fi

    bl.logging.info \
        "Run command \"$*\" as user \"${MAIN_USER_NAME}\" in group" \
        "\"${MAIN_USER_GROUP_NAME}\"."

    exec su --group "$MAIN_USER_GROUP_NAME" "$MAIN_USER_NAME" -c "$*"
fi
# region vim modline
# vim: set tabstop=4 shiftwidth=4 expandtab:
# vim: foldmethod=marker foldmarker=region,endregion:
# endregion
