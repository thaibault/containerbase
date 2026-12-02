#!/usr/bin/env bash
# -*- coding: utf-8 -*-
# region header
# [Project page](https://tsickert.com/containerbase)

# Copyright Torben Sickert (info["~at~"]tsickert.com) 16.12.2012

# License
# -------

# This library written by Torben Sickert stands under a creative commons naming
# 4.0 international license.
# See https://creativecommons.org/licenses/by/4.0/deed.de
# endregion
# shellcheck disable=SC1004,SC2016,SC2034,SC2155
shopt -s expand_aliases
alias cb.download=cb_download
cb_download() {
    local -r __documentation__='
        Simply downloads missing modules.

        >>> cb.download --silent https://domain.tld/path/to/file.ext; echo $?
        6
    '
    command curl --fail --insecure --location "$@"
    return $?
}

# NOTE: Within this repository the scripts live in "scripts/" while bashlink
# is installed into the "node_modules" folder above.
if [ -f "$(dirname "${BASH_SOURCE[0]}")/node_modules/bashlink/module.sh" ]; then
    # shellcheck source=SCRIPTDIR/../node_modules/bashlink/module.sh
    source "$(dirname "${BASH_SOURCE[0]}")/node_modules/bashlink/module.sh"
elif [ -f "$(
    dirname "$(readlink -f "${BASH_SOURCE[0]}")"
)/../node_modules/bashlink/module.sh" ]; then
    # shellcheck source=SCRIPTDIR/../node_modules/bashlink/module.sh
    source "$(
        dirname "$(readlink -f "${BASH_SOURCE[0]}")"
    )/../node_modules/bashlink/module.sh"
else
    declare -g CB_BASHLINK_PATH=/usr/lib/bashlink/
    if [ -f "${CB_BASHLINK_PATH}module.sh" ]; then
        # shellcheck source=SCRIPTDIR/../node_modules/bashlink/module.sh
        source "${CB_BASHLINK_PATH}module.sh"
    else
        if ! mkdir --parents "$CB_BASHLINK_PATH"; then
            echo \
                Needed bashlink library could not be stored into \
                "\"${CB_BASHLINK_PATH}\"." \
                    1>&2
            exit 1
        fi
        declare -gr BL_MODULE_RETRIEVE_REMOTE_MODULES=true
        declare -gr BL_MODULE_AVOID_TIDY_UP_PATH=true
        if ! (
            [ -f "${CB_BASHLINK_PATH}module.sh" ] || \
            cb.download \
                https://unpkg.com/bashlink/module.sh \
                    >"${CB_BASHLINK_PATH}module.sh" || \
            cb.download \
                https://cdn.jsdelivr.net/npm/bashlink/module.sh \
                    >"${CB_BASHLINK_PATH}module.sh"
        ); then
            echo Needed bashlink library could not be retrieved. 1>&2
            rm --force --recursive "$CB_BASHLINK_PATH"
            exit 1
        fi
        # shellcheck source=SCRIPTDIR/../node_modules/bashlink/module.sh
        source "${CB_BASHLINK_PATH}module.sh"
    fi
fi

bl.module.import bashlink.logging
bl.logging.set-level info

# region vim modline
# vim: set tabstop=4 shiftwidth=4 expandtab:
# vim: foldmethod=marker foldmarker=region,endregion:
# endregion
