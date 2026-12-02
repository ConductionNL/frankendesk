# SPDX-FileCopyrightText: 2026 Conduction B.V.
# SPDX-License-Identifier: EUPL-1.2
#
# Nextcloud for La Frankendesk: thematiq with the frankendesk token set, launchpad,
# openregister with dossiq and pipelinq, the Euro-Office connector and OpenID Connect login, installed and seeded at build time so the demo starts in
# seconds. Run snapshot/build.sh first: it installs the demo once from the
# `apps` stage and writes the result to snapshot/out.
#
#   docker build --target db -t ghcr.io/conductionnl/frankendesk-db .
#   docker build -t ghcr.io/conductionnl/frankendesk .

ARG NEXTCLOUD_VERSION=34.0.6-apache

FROM --platform=$BUILDPLATFORM node:22.23.5-bookworm-slim AS node
FROM --platform=$BUILDPLATFORM composer:2.11.3 AS composer

# Puts thematiq and launchpad in place. Each is pinned to a release;
# THEMATIQ_REF / LAUNCHPAD_REF build a commit or branch from source instead. What it makes is the same on every
# CPU, so it runs once, on the platform of the builder.
FROM --platform=$BUILDPLATFORM nextcloud:${NEXTCLOUD_VERSION} AS build

ARG THEMATIQ_VERSION=1.2.55-unstable.20261201071538
# thematiq development, for the frankendesk Inter text face, widget titles, organisation caption, login shield, Today column, list views, person chip and brand bar
# (thematiq#2465, #2473, #2475, #2479, #2481, #2485, #2502, #2505, #2506, #2508, #2524, #2529, #2532, #2534, #2535, #2536, #2566, #2572, #2614, #2616, #2620, #2622, #2623)
# before thematiq releases it. Empty builds the THEMATIQ_VERSION release again.
ARG THEMATIQ_REF=d847cfa56060c2610cc6f0ad6c2ec4b960124a04
ARG LAUNCHPAD_VERSION=1.1.29-unstable.20261130172551
# launchpad development, for the announcements in the reader's language and the Today board layout and the team lead page (launchpad#2943, #2945, #2980) before
# launchpad releases them. Empty builds the LAUNCHPAD_VERSION release again.
ARG LAUNCHPAD_REF=87e421be25b327c7b6d847327a139d60946e802f

COPY --from=composer /usr/bin/composer /usr/local/bin/composer
COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
COPY --chmod=0755 image/build-app.sh /build-app.sh

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends git unzip patch python3 make g++; \
    rm -rf /var/lib/apt/lists/*; \
    ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm; \
    ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx; \
    npm install -g npm@11

ENV COMPOSER_ALLOW_SUPERUSER=1
# One app at a time: webpack builds side by side do not fit a CI runner.
RUN --mount=type=secret,id=github_token /build-app.sh thematiq "${THEMATIQ_REF:-v$THEMATIQ_VERSION}"
RUN --mount=type=secret,id=github_token /build-app.sh launchpad "${LAUNCHPAD_REF:-v$LAUNCHPAD_VERSION}"
ARG DOSSIQ_VERSION=0.4.77-unstable.20261129094808
# dossiq development, for its menu_overlay setting (dossiq#7681, board Sidebar) and the organisation onboarding
# package with its part of the frankendesk example set (dossiq#7708, board DqCase; dossiq#7710 adds the
# navigation and the My cases view of boards Sidebar and DqCases to it; dossiq#7714 the cases of board DqCases; dossiq#7715
# Stadt Freiburg as requester of its cases, board PqOrganisation) before dossiq
# releases them. Empty builds the DOSSIQ_VERSION release again.
ARG DOSSIQ_REF=ab9b80a7ddad5c186810bf7df484b94c2f989c85
RUN --mount=type=secret,id=github_token /build-app.sh dossiq "${DOSSIQ_REF:-v$DOSSIQ_VERSION}"
ARG OPENREGISTER_VERSION=2.2.0-dev.20261129002949
# openregister main, for the frankendesk example set's cast (openregister#11555; #11564 the case handlers of board DqCases) before openregister
# releases it. Empty builds the OPENREGISTER_VERSION release again.
ARG OPENREGISTER_REF=b6c4dd7f78ad4349a1866fe055a65b7c564ba4e7
RUN --mount=type=secret,id=github_token /build-app.sh openregister "${OPENREGISTER_REF:-v$OPENREGISTER_VERSION}"
ARG PIPELINQ_VERSION=0.5.56-unstable.20261130082334
# pipelinq development, for its part of the frankendesk example set (pipelinq#4510, #4511, #4513, #4517 and #4527, board PqOrganisation)
# before pipelinq releases it. Empty builds the PIPELINQ_VERSION release again.
ARG PIPELINQ_REF=68ddcda584b048a3cdac3b38b4137d17c92e23b9
RUN --mount=type=secret,id=github_token /build-app.sh pipelinq "${PIPELINQ_REF:-v$PIPELINQ_VERSION}"

FROM nextcloud:${NEXTCLOUD_VERSION} AS apps

ARG EUROOFFICE_VERSION=11.0.6
ARG USER_OIDC_VERSION=8.13.0
ARG CALENDAR_VERSION=6.7.0
ARG CONTACTS_VERSION=8.10.0
ARG DECK_VERSION=1.18.7
ARG SPREED_VERSION=24.0.8

COPY --from=build /usr/src/nextcloud/custom_apps/thematiq /usr/src/nextcloud/custom_apps/thematiq
COPY --from=build /usr/src/nextcloud/custom_apps/launchpad /usr/src/nextcloud/custom_apps/launchpad
COPY --from=build /usr/src/nextcloud/custom_apps/dossiq /usr/src/nextcloud/custom_apps/dossiq
COPY --from=build /usr/src/nextcloud/custom_apps/openregister /usr/src/nextcloud/custom_apps/openregister
COPY --from=build /usr/src/nextcloud/custom_apps/pipelinq /usr/src/nextcloud/custom_apps/pipelinq

RUN set -eux; \
    cd /usr/src/nextcloud/custom_apps; \
    curl -fsSL "https://github.com/nextcloud-releases/eurooffice/releases/download/v${EUROOFFICE_VERSION}/eurooffice-v${EUROOFFICE_VERSION}.tar.gz" | tar -xz; \
    curl -fsSL "https://github.com/nextcloud-releases/user_oidc/releases/download/v${USER_OIDC_VERSION}/user_oidc-v${USER_OIDC_VERSION}.tar.gz" | tar -xz; \
    for app in calendar:${CALENDAR_VERSION} contacts:${CONTACTS_VERSION} deck:${DECK_VERSION} spreed:${SPREED_VERSION}; do \
        curl -fsSL "https://github.com/nextcloud-releases/${app%%:*}/releases/download/v${app#*:}/${app%%:*}-v${app#*:}.tar.gz" | tar -xz; \
    done; \
    test -f thematiq/css/tokens/frankendesk.css; \
    test -f launchpad/data/demo-seed/frankendesk-boards.json; \
    test -f openregister/appinfo/info.xml; \
    test -f openregister/lib/Settings/example-sets/frankendesk.json; \
    test -f dossiq/appinfo/info.xml; \
    test -f pipelinq/appinfo/info.xml; \
    test -f eurooffice/appinfo/info.xml; \
    test -f user_oidc/appinfo/info.xml; \
    test -f spreed/appinfo/info.xml; \
    chown -R www-data:www-data /usr/src/nextcloud/custom_apps; \
    chown www-data:www-data /usr/src/nextcloud/config /usr/src/nextcloud/data /usr/src/nextcloud/.htaccess; \
    sed -i 's#/var/www/html#/usr/src/nextcloud#' \
        /etc/apache2/sites-available/000-default.conf /var/spool/cron/crontabs/www-data

COPY image/apache.conf /etc/apache2/conf-enabled/frankendesk.conf
COPY image/frankendesk.config.php /usr/src/nextcloud/config/
COPY --chmod=0755 image/entrypoint.sh /frankendesk-entrypoint.sh

WORKDIR /usr/src/nextcloud
ENTRYPOINT ["/frankendesk-entrypoint.sh"]
CMD ["apache2-foreground"]

LABEL org.opencontainers.image.source="https://github.com/ConductionNL/frankendesk" \
      org.opencontainers.image.licenses="EUPL-1.2"

# The database with the demo restored into a data directory outside the
# image's volume, so a new container starts on it at once. Restoring per
# architecture keeps the data directory native to each platform.
FROM postgres:16-alpine AS db

ENV PGDATA=/var/lib/postgresql/seed

COPY snapshot/out/db.sql /tmp/db.sql
RUN set -eux; \
    install -d -o postgres -g postgres -m 0700 "$PGDATA"; \
    su-exec postgres initdb --username=nextcloud --auth-local=trust --auth-host=scram-sha-256 >/dev/null; \
    echo 'host all all all scram-sha-256' >> "$PGDATA/pg_hba.conf"; \
    su-exec postgres pg_ctl -w -o "-c listen_addresses=''" start; \
    su-exec postgres psql -q -v ON_ERROR_STOP=1 -U nextcloud -d postgres -f /tmp/db.sql >/dev/null; \
    su-exec postgres pg_ctl -w -m fast stop; \
    rm /tmp/db.sql

LABEL org.opencontainers.image.source="https://github.com/ConductionNL/frankendesk" \
      org.opencontainers.image.description="Database of the La Frankendesk demo, with the demo loaded" \
      org.opencontainers.image.licenses="EUPL-1.2"

FROM apps AS nextcloud

COPY --chown=www-data:www-data snapshot/out/config.php /usr/src/nextcloud/config/config.php
COPY --chown=www-data:www-data snapshot/out/data/ /usr/src/nextcloud/data/
COPY --chown=www-data:www-data snapshot/out/.htaccess /usr/src/nextcloud/.htaccess
RUN rm /usr/src/nextcloud/config/CAN_INSTALL

LABEL org.opencontainers.image.description="La Frankendesk: Nextcloud 34 in La Suite's design with thematiq, launchpad, openregister, dossiq, pipelinq and Euro-Office"
