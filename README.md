# La Frankendesk

La Frankendesk is a demo workspace you run on your own machine. It is one Nextcloud 34 wearing the design language of France's [La Suite numérique](https://lasuite.numerique.gouv.fr/en), with the parts that Germany's [openDesk](https://www.opendesk.eu/en) and the Dutch [MijnBureau](https://github.com/MinBZK/mijn-bureau) share around it.

Read the story behind it in the blog post [La Frankendesk](https://www.conduction.nl/academy/blog/la-frankendesk/).

You start it with `git clone` and `docker compose up -d`. Nothing installs at start: the images carry an installed and seeded Nextcloud, so it is ready in seconds.

## What is in it

| Part | What it does | Where it comes from |
|---|---|---|
| [Nextcloud](https://nextcloud.com) 34 | Files, calendar, contacts and the workspace itself | openDesk, MijnBureau |
| [Thematiq](https://github.com/ConductionNL/thematiq) | Draws La Suite's design language over every Nextcloud page, with the `lasuite` token set | Conduction |
| [Launchpad](https://github.com/ConductionNL/launchpad) | The landing page. Every user lands on their own dashboard. There is no separate portal. | Conduction |
| [OpenRegister](https://github.com/ConductionNL/openregister) | Registers and objects that carry data and configuration between instances | Conduction |
| [Keycloak](https://www.keycloak.org) | Holds the demo users. Nextcloud logs in through it with OpenID Connect. | La Suite, MijnBureau |
| [Euro-Office](https://github.com/Euro-Office) | Opens and edits documents, spreadsheets and presentations from Files in the browser | Nextcloud and IONOS. openDesk and MijnBureau use Collabora Online in this slot. |

The `lasuite` token set uses La Suite's colours, type and shapes. It carries no government logos.

## Requirements

- [Docker](https://docs.docker.com/get-docker/) with Docker Compose v2.
- About 3.5 GB of free memory and 7 GB of disk. Measured: the images take 5.7 GB. The running demo uses about 3.2 GB, of which Euro-Office takes 2.5 GB.
- A browser on the same machine. The demo runs on `localhost`.

## Start

```bash
git clone https://github.com/ConductionNL/frankendesk.git
cd frankendesk
docker compose up -d --wait
```

`--wait` returns once every container reports `healthy`. Once the images are downloaded, Nextcloud is ready in about 10 seconds. Euro-Office needs longer: about 2.5 minutes on a laptop, so `--wait` returns after that. Then open <http://localhost:8700>.

## Log in

Every demo user has the password `Frankendesk-demo-2026!`.

| User | Who |
|---|---|
| `ines` | Inês Carvalho, digital policy unit. She has the most dashboards and lands on Today. |
| `lukas` | Lukas Novák, team lead of the digital policy unit |
| `aoife` | Aoife Byrne, digital policy unit |
| `matteo` | Matteo Ferrante, digital policy unit |
| `zofia` | Zofia Kowalczyk, sees the management view |
| `sanna` | Sanna Virtanen, communications, edits the intranet |
| `operator` | Workplace administrator |
| `newcomer` | Elif Aydın, a new colleague on her first visit, without a dashboard yet |

The administrator is `admin` with password `admin`.

You can log in two ways. Type the user name and password on the Nextcloud login page, or click **Log in with Keycloak** and sign in there. Both land you in the same account: Keycloak holds the same users, and Nextcloud matches them on the user name.

Keycloak's own administration is at <http://localhost:8702/admin>, user `admin`, password `admin`.

The users, dashboards and files come from Launchpad's demo seed `frankendesk-boards`. They work for the Joint Office for Shared Workplaces, which does not exist.

Use this demo only as a demo. The passwords are public.

## Check that it works

```bash
docker compose ps
```

Every container shows `healthy` or `running`. Open <http://localhost:8700>. The login page is violet and white, in La Suite's style. Log in as `ines` and you land on Launchpad.

Open Files and click a document, for example `Documents/Welcome to Nextcloud Hub.docx` as `admin`. It opens in Euro-Office, inside Nextcloud.

## Settings

Copy `.env.example` to `.env` and change what you need. Without `.env` the defaults apply.

| Setting | Default | Meaning |
|---|---|---|
| `PORT` | `8700` | Port of Nextcloud on your machine |
| `ADMIN_PASSWORD` | `admin` | Password of the administrator |
| `DEMO_PASSWORD` | empty | Another password for the demo users |
| `FRANKENDESK_TAG` | `latest` | Version of the images |
| `OFFICE_PORT` | `8701` | Port of Euro-Office on your machine |
| `OFFICE_URL` | `http://localhost:8701/` | Address your browser loads the editor from |
| `OFFICE_JWT_SECRET` | a demo value | Secret Nextcloud and Euro-Office share. Change it on a server. |
| `KEYCLOAK_PORT` | `8702` | Port of Keycloak on your machine |
| `KEYCLOAK_URL` | `http://localhost:8702` | Address your browser reaches Keycloak on |

These settings apply on the first start. If you change them later, start over.

## Stop and start over

```bash
docker compose stop     # pause, keeps everything
docker compose start    # carry on
docker compose down     # throw the demo away
docker compose up -d    # a clean demo again
```

The demo lives in the containers, not in volumes. `down` removes all data and the next `up` starts clean.

## Run it on a server

Put the demo behind a reverse proxy with HTTPS and set your domain in `.env`:

```bash
TRUSTED_DOMAINS=localhost nextcloud frankendesk.example.org
OVERWRITE_PROTOCOL=https
OVERWRITE_CLI_URL=https://frankendesk.example.org
```

Choose your own `ADMIN_PASSWORD` and `DEMO_PASSWORD` too.

Every copy of the images holds the same installation. So two values are the same everywhere: Nextcloud's `instanceid` and the password Nextcloud uses for its database. The database is only reachable inside the demo's Docker network. The `secret` and the `passwordsalt` are unique: a new container creates its own on the first start.

## Troubleshooting

**Port 8700 is taken.** Set another `PORT` in `.env`.

**`all predefined address pools have been fully subnetted`.** Docker ran out of networks. Remove networks you no longer use with `docker network prune`, or give the demo its own subnet in a `docker-compose.override.yml`:

```yaml
networks:
  default:
    ipam:
      config:
        - subnet: 10.250.79.0/24
```

**A document does not open.** Euro-Office needs up to a minute after the first start. Wait until `docker compose ps` shows `office` as `healthy`. Your browser must reach `OFFICE_URL`.

**Log in with Keycloak fails.** Keycloak needs about a minute after the first start. The Nextcloud client in [`keycloak/frankendesk-realm.json`](keycloak/frankendesk-realm.json) accepts redirects to `http://localhost:8700` only. If you changed `PORT`, change the client's redirect URI in Keycloak too.

**A widget stays empty.** Some dashboard widgets show data from apps that are not in this demo, such as a case system. The weather widget needs internet access.

**Something else.** `docker compose logs nextcloud` shows what Nextcloud did.

## How it works

The demo uses two images of its own. `ghcr.io/conductionnl/frankendesk` is the official Nextcloud image with Thematiq, Launchpad and OpenRegister, installed and seeded. `ghcr.io/conductionnl/frankendesk-db` is PostgreSQL with the matching database. Nothing downloads or installs when the containers start.

[`snapshot/build.sh`](snapshot/build.sh) makes that installation. It starts Nextcloud once against an empty database and runs [`snapshot/seed.sh`](snapshot/seed.sh). That script switches the apps on, sets the `lasuite` token set and loads the demo users and dashboards. The result is an SQL dump and the data directory. Both work on any processor, so one snapshot serves amd64 and arm64.

The app versions are in the [`Dockerfile`](Dockerfile). A change on `main` builds and publishes new images. To build them yourself:

```bash
snapshot/build.sh
docker build --target db -t ghcr.io/conductionnl/frankendesk-db .
docker build -t ghcr.io/conductionnl/frankendesk .
docker compose up -d --pull missing
```

## Not included yet

**OpenConext.** The blog puts OpenConext, the federation hub that SURF builds, in front of Keycloak. This demo does not have it yet. Its development setup ([OpenConext-devconf](https://github.com/OpenConext/OpenConext-devconf)) starts about ten containers: HAProxy with its own TLS certificates, MariaDB, MongoDB, EngineBlock, Manage and OIDC-NG. It needs host names under `dev.openconext.local` in your hosts file. It brokers between OpenID Connect and SAML, so Keycloak would sit behind it as a SAML identity provider. That does not run reliably next to the rest of this demo on a laptop, so for now Nextcloud talks to Keycloak directly.

## Credits

La Frankendesk adds no applications of its own. It borrows from three public programmes:

- [La Suite numérique](https://lasuite.numerique.gouv.fr/en), by DINUM in France, for the design language.
- [openDesk](https://www.opendesk.eu/en), by ZenDiS in Germany, for the choice of components.
- [MijnBureau](https://github.com/MinBZK/mijn-bureau), by the Dutch Ministry of the Interior (BZK), for combining both.

## License

[EUPL-1.2](LICENSE). Made by [Conduction](https://conduction.nl).
