# La Frankendesk

> **This repository has been replaced by [ConductionNL/workspace-demo](https://github.com/ConductionNL/workspace-demo).** Start La Frankendesk there with `./demo up frankendesk`, next to the other example organisations. This repository stays for reference only and is no longer updated.


La Frankendesk is a demo workspace you run on your own machine. It is one Nextcloud 34 wearing the design language of France's [La Suite numérique](https://lasuite.numerique.gouv.fr/en), with the parts that Germany's [openDesk](https://www.opendesk.eu/en) and the Dutch [MijnBureau](https://github.com/MinBZK/mijn-bureau) share around it.

Read the story behind it in the blog post [La Frankendesk](https://www.conduction.nl/academy/blog/la-frankendesk/).

You start it with `git clone` and `docker compose up -d`. Nothing installs at start: the images carry an installed and seeded Nextcloud, so it is ready in seconds. Chat, wiki, projects and docs are extra profiles you switch on when you want them.

## Why a dashboard inside Nextcloud

This idea is not new. MijnBureau, by the Dutch Ministry of the Interior, puts the parts of openDesk and La Suite together in one workspace. We took our inspiration from it.

openDesk and MijnBureau both put a start page above the separate applications. openDesk has a portal with tiles: a click opens the application in a new tab. MijnBureau goes further with [Bureaublad](https://minbzk.github.io/mijn-bureau-infra/docs/components/bureaublad), a separate application that fetches data from the parts and shows it on one screen.

We chose a dashboard inside Nextcloud itself. Three reasons:

- **Fewer moving parts.** Launchpad is a Nextcloud app. There is no separate portal service with its own database, login and updates.
- **More functionality.** Files, calendar, contacts and the whole Nextcloud App Store come with it. The dashboard does not have to rebuild them.
- **Widgets from the apps themselves.** Every Nextcloud app can offer a widget, and Launchpad puts it on the dashboard. A new app brings its own widget. Nobody builds a connection per app.

## What is in it

| Part | What it does | Where it comes from |
|---|---|---|
| [Nextcloud](https://nextcloud.com) 34 | Files, calendar, contacts and the workspace itself | openDesk, MijnBureau |
| [Thematiq](https://github.com/ConductionNL/thematiq) | Draws La Suite's design language over every Nextcloud page, with the `frankendesk` token set | Conduction |
| [Launchpad](https://github.com/ConductionNL/launchpad) | The landing page. Every user lands on their own dashboard. There is no separate portal. | Conduction |
| [OpenRegister](https://github.com/ConductionNL/openregister) | Registers and objects that carry data and configuration between instances | Conduction |
| [Dossiq](https://github.com/ConductionNL/dossiq) | Case handling: cases, tasks and deadlines, stored in OpenRegister | Conduction |
| [Pipelinq](https://github.com/ConductionNL/pipelinq) | Customer contact: clients, contacts, leads and requests, stored in OpenRegister | Conduction |
| [Keycloak](https://www.keycloak.org) | Holds the demo users. Nextcloud logs in through it with OpenID Connect. | La Suite, MijnBureau |
| [Euro-Office](https://github.com/Euro-Office) | Opens and edits documents, spreadsheets and presentations from Files in the browser | Nextcloud and IONOS. openDesk and MijnBureau use Collabora Online in this slot. |

The `frankendesk` token set uses La Suite's colours, type and shapes, with its own layout and the La Frankendesk logo. It carries no government logos.

Four more parts run when you ask for them, each in its own Compose profile:

| Part | Profile | What it does | Where it comes from |
|---|---|---|---|
| [Element](https://element.io) and [Synapse](https://github.com/element-hq/synapse) | `chat` | Chat over Matrix | openDesk, MijnBureau, La Suite (Tchap) |
| [XWiki](https://www.xwiki.org) | `wiki` | Knowledge and the handbook | openDesk |
| [OpenProject](https://www.openproject.org) | `projects` | Projects, tasks and planning | openDesk, MijnBureau |
| [Docs](https://github.com/suitenumerique/docs) | `docs` | Writing documents together in the browser | La Suite, MijnBureau |

`full` switches all four on.

## Services and ports

| Address | Service | Profile | Login |
|---|---|---|---|
| <http://localhost:8700> | Nextcloud with Launchpad | always | Keycloak, or user name and password |
| <http://localhost:8701> | Euro-Office document server | always | none, Nextcloud opens it |
| <http://localhost:8702> | Keycloak | always | the demo users live here |
| <http://localhost:8703> | OpenProject | `projects` | user name and password, see below |
| <http://localhost:8704/xwiki> | XWiki | `wiki` | Keycloak |
| <http://localhost:8705> | Element | `chat` | Keycloak |
| <http://localhost:8706> | Synapse, the Matrix homeserver | `chat` | through Element |
| <http://localhost:8707> | Docs | `docs` | Keycloak |

The Launchpad tiles link to `/openproject/`, `/xwiki/`, `/element/` and `/docs/` on Nextcloud's own address. Nextcloud sends those on to the ports above. A tile for a profile you did not start leads to a page that does not load.

## Requirements

- [Docker](https://docs.docker.com/get-docker/) with Docker Compose v2.
- A browser on the same machine. The demo runs on `localhost`.
- Internet on the first start of the `wiki` profile. XWiki downloads its standard flavor and the OpenID Connect extension then.
- Free memory and disk for the profiles you start. We measured this on a busy laptop (Docker Desktop on WSL2, 23 GB of memory, other stacks running), starting each profile fresh with `--wait`:

| Profile | Images on disk | Memory in use | Ready after |
|---|---|---|---|
| core | 6.9 GB | 1.9 to 3.5 GB. Euro-Office takes 1.1 to 1.9 GB, Keycloak 0.6 to 0.7 GB, Nextcloud up to 0.8 GB once Dossiq and Pipelinq are open. | 4 to 9 minutes, most of it Keycloak |
| `chat` | 0.6 GB | 0.1 GB | 40 seconds |
| `projects` | 1.2 GB | 0.6 GB | 9 minutes, most of it loading OpenProject's database |
| `wiki` | 1.9 GB | 1.6 GB | 11 minutes, including the install and one restart |
| `docs` | 1.6 GB | 1.1 GB | 34 seconds |

Each line adds to the core. Everything together, `--profile full`, needs about 12 GB of disk and 5 to 7 GB of memory. On a quiet machine the starts are faster.

## Start

```bash
git clone https://github.com/ConductionNL/frankendesk.git
cd frankendesk
docker compose up -d --wait
```

`--wait` returns once every container reports `healthy`. Nextcloud is ready first. Keycloak and Euro-Office take longest, so `--wait` returns after them: 4 to 9 minutes in our measurements. Then open <http://localhost:8700>.

Add a profile to start more:

```bash
docker compose --profile chat up -d --wait       # Element and Synapse
docker compose --profile wiki up -d --wait       # XWiki
docker compose --profile projects up -d --wait   # OpenProject
docker compose --profile docs up -d --wait       # Docs
docker compose --profile full up -d --wait       # all of them
```

Give every later command the same profiles, for example `docker compose --profile full down`.

The first start of XWiki installs the wiki and its login extension and then restarts once. That took 11 minutes in our measurement, so its `--wait` can time out before it is done. Run `docker compose ps xwiki` until it shows `healthy`.

## Log in

Every demo user has the password `Frankendesk-demo-2026!`.

| User | Who |
|---|---|
| `ines` | Inês Carvalho, digital policy unit. She has the most dashboards and lands on Today. |
| `lukas` | Lukas Novák, team lead of the digital policy unit |
| `aoife` | Aoife Byrne, digital policy unit |
| `matteo` | Matteo Ferrante, digital policy unit |
| `zofia` | Zofia Kowalczyk, sees the management view |
| `anneli` | Anneli Koskinen, team lead, lands on My team: the team's workload, lead times and deadlines at risk |
| `sanna` | Sanna Virtanen, communications, edits the intranet |
| `operator` | Workplace administrator |
| `newcomer` | Elif Aydın, a new colleague on her first visit, without a dashboard yet |

The administrator is `admin` with password `admin`.

You can log in two ways. Type the user name and password on the Nextcloud login page, or click **Log in with Keycloak** and sign in there. Both land you in the same account: Keycloak holds the same users, and Nextcloud matches them on the user name.

Keycloak's own administration is at <http://localhost:8702/admin>, user `admin`, password `admin`.

Single sign-on runs through Keycloak:

| Service | How you log in |
|---|---|
| Nextcloud | **Log in with Keycloak**, or user name and password |
| Element | Element sends you to Keycloak straight away. Your Matrix ID is `@ines:frankendesk.example`. |
| XWiki | XWiki sends you to Keycloak. Once you are logged in to Nextcloud through Keycloak, XWiki lets you in without asking again. |
| Docs | Docs sends you to Keycloak. |
| OpenProject | User name and password only. Single sign-on in OpenProject needs an Enterprise token: its Community edition offers OpenID Connect only with the `sso_auth_providers` feature of a paid plan. So the demo gives OpenProject the same users with the same password. The administrator is `admin`, password `admin`. |

The blog puts OpenConext, a federation hub, in front of Keycloak. That belongs to a production federation. This local demo uses Keycloak alone.

The users, dashboards and files come from Launchpad's demo seed `frankendesk-boards`. They work for the Joint Office for Shared Workplaces, which does not exist.

The dashboards speak English and Dutch. Each user sees the language set under **Personal settings**: dashboard names, widget titles and texts follow it, and so do the news items. In Dutch the **Today** dashboard is called **Vandaag** in the list of dashboards too. The category of a news item, such as **Policy**, stays in English.

An admin edits the announcements per language in Launchpad's announcement form: switch to a language, add one or remove one. Where a translation is missing, readers see the text in the primary language.

Dates follow the **Locale** setting, not the language. That covers the date in the greeting and the dates of the news items.

Inês, Lukas, Aoife and Matteo also handle cases in Dossiq and see the customers in Pipelinq. Inês's overdue cases show up under **First things today** on her Today board, which also has tiles for both apps. The cases, clients and leads come from the demo data of those two apps. That data is Dutch and describes a Dutch municipality: building permits, complaints, grants, Dutch businesses. The apps themselves follow your language. Dossiq's navigation follows board Sidebar through its `menu_overlay` setting (snapshot/seed.sh): My cases for the handler's own work, the case types after the cases, organisations before people, no case objects entry.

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

The ports of OpenProject, XWiki, Element, Synapse and Docs (8703 to 8707) are fixed. Keycloak's clients and the Matrix configuration in [`matrix/`](matrix/) name them.

## Stop and start over

```bash
docker compose stop     # pause, keeps everything
docker compose start    # carry on
docker compose down     # throw the demo away
docker compose up -d    # a clean demo again
```

Started with profiles? Give each command the same profiles, or the extra containers keep running:

```bash
docker compose --profile full down
docker compose --profile full up -d --wait
```

The demo lives in the containers, not in volumes. `down` removes all data and the next `up` starts clean. The one exception is Docs: its signing keys sit in the volume `docs-keys`, which `down -v` removes.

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

**A document does not open.** Euro-Office needs a few minutes after the first start. Wait until `docker compose ps` shows `office` as `healthy`. Your browser must reach `OFFICE_URL`.

**Log in with Keycloak fails.** Keycloak needs a few minutes after the first start. The Nextcloud client in [`keycloak/frankendesk-realm.json`](keycloak/frankendesk-realm.json) accepts redirects to `http://localhost:8700` only. If you changed `PORT`, change the client's redirect URI in Keycloak too.

**A widget stays empty.** Some dashboard widgets show data from apps that are not in this demo, such as a case system. The weather widget needs internet access.

**Something else.** `docker compose logs nextcloud` shows what Nextcloud did.

## How it works

The demo uses two images of its own. `ghcr.io/conductionnl/frankendesk` is the official Nextcloud image with Thematiq, Launchpad and OpenRegister, installed and seeded. `ghcr.io/conductionnl/frankendesk-db` is PostgreSQL with the matching database. Nothing downloads or installs when the containers start.

[`snapshot/build.sh`](snapshot/build.sh) makes that installation. It starts Nextcloud once against an empty database and runs [`snapshot/seed.sh`](snapshot/seed.sh). That script switches the apps on, sets the `frankendesk` token set and loads the demo users and dashboards. The result is an SQL dump and the data directory. Both work on any processor, so one snapshot serves amd64 and arm64.

The app versions are in the [`Dockerfile`](Dockerfile). By default every app comes from a release. `LAUNCHPAD_REF` builds Launchpad from the source of one commit instead, the same way its release does, so the demo carries a merged change before Launchpad releases it. Launchpad is pinned that way now, for announcements in the reader's language. Empty `LAUNCHPAD_REF` and the demo uses the `LAUNCHPAD_VERSION` release again. To try another commit or branch in CI, run the `Image` workflow by hand and fill in `launchpad_ref`.

The images are built and published by starting the `Image` workflow by hand (Actions, Run workflow). A push or pull request does not start it: GitHub Actions is reserved for the apps' releases right now. To build them yourself:

```bash
snapshot/build.sh
docker build --target db -t ghcr.io/conductionnl/frankendesk-db .
docker build -t ghcr.io/conductionnl/frankendesk .
docker compose up -d --pull missing
```

### Measured against the boards

When started by hand, after the smoke test, the workflow measures the La Frankendesk boards of the [design-system](https://github.com/ConductionNL/design-system) against the running demo, one component at a time, with `scripts/screens/compdiff`: the top bar, the sidebar, the login page, Inês's Today dashboard, Anneli's team lead page, the Dossiq case list, the apps menu (opened from the apps button), a case (the first row of the case list) and an organisation (the first row of Pipelinq's clients). The boards, routes and users are in [`.github/compdiff/frankendesk.tsv`](.github/compdiff/frankendesk.tsv). The run summary counts the flags per board: high (components that differ, are missing or are extra) and medium (buttons, fields and rows). The artifact `compdiff-frankendesk` holds a report and both screenshots per board, and the job log prints each report too. compdiff opens the demo in a Dutch browser and the demo users have no language of their own, so the pages render in Dutch. The Dutch boards are measured against them, so components pair on their labels.

Once `.github/compdiff/baseline.json` exists, the step fails when a board has more flags than it records. A change made for another house style then cannot make La Frankendesk worse. When a count drops, put the new counts from `counts.json` in the artifact into the baseline in a pull request.

The dark login board is not measured yet: compdiff opens every page in light mode.

## Not included

- **La Suite Messages.** Its mail stack, at version 0.10.0, needs OpenSearch, Postfix and Celery workers next to the application. That is too much for a laptop demo.
- **Single sign-on in OpenProject.** It needs an Enterprise token, as above.
- **A link between Nextcloud and OpenProject.** The `integration_openproject` app can show work packages in Files. It needs OAuth set up in both directions, which this demo does not do yet.
- **Collabora Online.** openDesk and MijnBureau edit documents with it. This demo uses Euro-Office in that slot.

## Credits

La Frankendesk borrows its components from three public programmes:

- [La Suite numérique](https://lasuite.numerique.gouv.fr/en), by DINUM in France, for the design language.
- [openDesk](https://www.opendesk.eu/en), by ZenDiS in Germany, for the choice of components.
- [MijnBureau](https://github.com/MinBZK/mijn-bureau), by the Dutch Ministry of the Interior (BZK), for combining both.

Thematiq, Launchpad, OpenRegister, Dossiq and Pipelinq are Conduction's own Nextcloud apps.

## License

[EUPL-1.2](LICENSE). Made by [Conduction](https://conduction.nl).
