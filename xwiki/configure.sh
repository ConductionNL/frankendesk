#!/bin/bash
# SPDX-FileCopyrightText: 2026 Conduction B.V.
# SPDX-License-Identifier: EUPL-1.2
#
# Runs before the image's own entrypoint. It sets the superadmin password, lets
# the distribution wizard install the standard flavor without asking, and points
# the OpenID Connect authenticator at Keycloak. The authenticator is an
# extension: on the first start a background step waits for the wiki, creates
# the pages the Launchpad boards link to, installs the extension and stops the
# container. Docker starts it again with the extension.
set -eu

webinf=/usr/local/tomcat/webapps/xwiki/WEB-INF
[ -d "$webinf" ] || webinf=/usr/local/tomcat/webapps/ROOT/WEB-INF
marker=/usr/local/xwiki/data/.frankendesk-oidc-installed
keycloak_url="${KEYCLOAK_URL:-http://localhost:8702}/realms/frankendesk/protocol/openid-connect"
keycloak_internal=http://keycloak:8080/realms/frankendesk/protocol/openid-connect

set_value() {
    if grep -q -E "^#? ?$2 ?=" "$1"; then
        sed -i -E "s~^#? ?$2 ?=.*~$2=$3~" "$1"
    else
        echo "$2=$3" >> "$1"
    fi
}

cfg="$webinf/xwiki.cfg"
properties="$webinf/xwiki.properties"
set_value "$cfg" xwiki.superadminpassword "${XWIKI_SUPERADMIN_PASSWORD:-admin}"
set_value "$properties" distribution.job.interactive false
set_value "$properties" distribution.defaultUI "org.xwiki.platform:xwiki-platform-distribution-flavor-mainwiki/${XWIKI_VERSION}"

if [ -f "$marker" ]; then
    set_value "$cfg" xwiki.authentication.authclass org.xwiki.contrib.oidc.auth.OIDCAuthServiceImpl
    set_value "$properties" oidc.endpoint.authorization "$keycloak_url/auth"
    set_value "$properties" oidc.endpoint.logout "$keycloak_url/logout"
    set_value "$properties" oidc.endpoint.token "$keycloak_internal/token"
    set_value "$properties" oidc.endpoint.userinfo "$keycloak_internal/userinfo"
    set_value "$properties" oidc.clientid xwiki
    set_value "$properties" oidc.secret frankendesk-xwiki-secret
    set_value "$properties" oidc.scope openid,profile,email
    set_value "$properties" oidc.user.nameFormater '${oidc.user.preferredUsername._clean}'
else
    (
        rest=http://localhost:8080/xwiki/rest
        until curl -fs -o /dev/null -u "superadmin:${XWIKI_SUPERADMIN_PASSWORD:-admin}" "$rest/wikis/xwiki/spaces/Main/pages/WebHome"; do
            sleep 10
        done
        grep -v '^#' /frankendesk/pages.tsv | while IFS="$(printf '\t')" read -r path title text; do
            spaces=$(printf '%s' "$path" | sed 's#/#/spaces/#g')
            curl -fs -o /dev/null -u "superadmin:${XWIKI_SUPERADMIN_PASSWORD:-admin}" -X PUT \
                --data-urlencode "title=$title" --data-urlencode "content=$text" \
                "$rest/wikis/xwiki/spaces/$spaces/pages/WebHome" \
                || echo "Could not create the XWiki page $path" >&2
        done
        curl -fs -o /dev/null -u "superadmin:${XWIKI_SUPERADMIN_PASSWORD:-admin}" -X PUT \
            -H 'Content-Type: application/xml' --data-binary @/frankendesk/install-oidc.xml \
            "$rest/jobs?jobType=install&async=false"
        touch "$marker"
        kill -TERM 1
    ) &
fi

exec /usr/local/bin/docker-entrypoint.sh xwiki
