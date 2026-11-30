#!/bin/bash
# SPDX-FileCopyrightText: 2026 Conduction B.V.
# SPDX-License-Identifier: EUPL-1.2
#
# Runs before the image's own entrypoint. On the first start of a container it
# sets the superadmin password and lets the distribution wizard install the
# standard flavor without asking, so the wiki is usable without clicking through.
set -eu

webinf=/usr/local/tomcat/webapps/ROOT/WEB-INF
set_value() {
    if grep -q -E "^#? ?$2 ?=" "$1"; then
        sed -i -E "s~^#? ?$2 ?=.*~$2=$3~" "$1"
    else
        echo "$2=$3" >> "$1"
    fi
}

if [ -d "$webinf" ]; then
    set_value "$webinf/xwiki.cfg" xwiki.superadminpassword "${XWIKI_SUPERADMIN_PASSWORD:-admin}"
    set_value "$webinf/xwiki.properties" distribution.job.interactive false
    set_value "$webinf/xwiki.properties" distribution.defaultUI "org.xwiki.platform:xwiki-platform-distribution-flavor-mainwiki/${XWIKI_VERSION}"
fi

exec /usr/local/bin/docker-entrypoint.sh xwiki
