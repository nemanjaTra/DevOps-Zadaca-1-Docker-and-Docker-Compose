# Број на посети

Мала веб апликација во Python (Flask) што брои посети и го чува бројот во
PostgreSQL. Се стартува со една команда преку Docker Compose.

![Апликацијата во прелистувач](docs/screenshot.png)

## Стартување

Потребен е Docker со Compose (на Windows: Docker Desktop).

```bash
cp .env.example .env          # потоа смени ја лозинката во .env
docker compose up -d --build
```

Отвори <http://localhost:8000>. Секое освежување ја зголемува бројката за 1.
Ако портата 8000 е зафатена, смени ја `APP_PORT` во `.env`.

| Команда | Што прави |
| --- | --- |
| `docker compose ps` | состојба на сервисите (`healthy` = сè е во ред) |
| `docker compose logs -f app` | логови од апликацијата |
| `docker compose down` | ги брише контејнерите, **податоците остануваат** |
| `docker compose down -v` | го брише и волуменот, односно и податоците |

Лозинката се поставува само при првото стартување, додека волуменот е празен.
Ако ја смениш подоцна во `.env`, базата и понатаму ја бара старата.

## Датотеки

| Датотека | Улога |
| --- | --- |
| `app/main.py` | апликацијата: `/` брои посета, `/health` ја проверува базата |
| `db/init.sql` | ја создава табелата при првото стартување |
| `Dockerfile` | multi-stage слика, корисник `appuser`, HEALTHCHECK |
| `.dockerignore` | во сликата влегуваат само `app/` и `requirements.txt` |
| `compose.yaml` | сервиси `app` и `db`, волумен `db-data`, мрежа `backend` |
| `.env.example` | пример без вистинска лозинка; `.env` е во `.gitignore` |
| `.github/workflows/publish.yml` | ја објавува сликата во GHCR (бонус) |

## Големина на сликата

Границата е 200 MB. Сликата има 102 MB:

```
$ docker images broj-poseti
IMAGE               ID             DISK USAGE   CONTENT SIZE   EXTRA
broj-poseti:1.0.0   c85a12c0e06a        102MB           25MB    U
```

## Апликацијата не работи како root

```
$ docker compose exec app id
uid=10001(appuser) gid=10001(appuser) groups=10001(appuser)
```

## Податоците остануваат по `down` и `up`

По три посети бројот е 3. Контејнерите се бришат и се создаваат нови:

```
$ docker compose down
$ docker compose up -d
$ docker compose ps
SERVICE   IMAGE                STATUS
app       broj-poseti:1.0.0    Up 5 seconds (healthy)
db        postgres:18-alpine   Up 11 seconds (healthy)
```

Следната посета покажува 5, а не 1 (сликата од екранот погоре е токму таа
посета). Бројот е во волуменот `db-data`, кој `docker compose down` не го брише.

## Објавување во GitHub Container Registry

```bash
git tag v1.0.0
git push origin v1.0.0
```

GitHub Actions ја гради сликата и ја објавува како
`ghcr.io/<корисник>/<репо>:1.0.0`.
