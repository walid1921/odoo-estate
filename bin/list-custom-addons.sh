#!/usr/bin/env bash

addons=""
for dir in addons/custom/*/; do
    [ -f "${dir}__manifest__.py" ] || continue
    dir=${dir%/}
    addons="${addons},${dir##*/}"
done

addons="${addons#,}"
[ -z "$addons" ] && addons="base"

echo "$addons"
