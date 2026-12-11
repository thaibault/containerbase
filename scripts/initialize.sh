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
# shellcheck disable=SC1091
source prepare-initializer "$@" && \

set -e

source decrypt "$@"

# NOTE: All existing decrypted locations have to be owned by the runtime user
# ("decrypt" provides the given locations as array).
if ! [[ "$(declare -p DECRYPTED_PATHS_ARRAY 2>/dev/null)" =~ 'declare -a' ]]
then
    # shellcheck disable=SC2206
    declare -a DECRYPTED_PATHS_ARRAY=(${DECRYPTED_PATHS:-})
fi
declare -a runtime_user_paths=()
for path in "${DECRYPTED_PATHS_ARRAY[@]}"; do
    if [ -d "$path" ]; then
        runtime_user_paths+=("${path}:all:follow")
    fi
done
source configure-runtime-user "${runtime_user_paths[@]}"

source execute-command "$(eval "$COMMAND $*")"
# region vim modline
# vim: set tabstop=4 shiftwidth=4 expandtab:
# vim: foldmethod=marker foldmarker=region,endregion:
# endregion
