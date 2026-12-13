# Постоянный хостинг CeStudio + приложение «Управление сервером»

`control.py` — это приложение-контроллер. Оно слушает публичный порт и содержит:
- панель `/admin` с кнопками «Включить» и «Выключить» (вход по PIN);
- API `/api/status` (статус сервера, счётчики, бот);
- Telegram-бота: `/on`, `/off`, `/status`, `/admin`, inline-кнопки;
- обратный прокси на сайт.

Сайт `server.py` запускается контроллером как дочерний процесс на `127.0.0.1:12001`.
Бот остаётся на связи, когда сайт выключен, поэтому `/on` и панель могут вернуть его обратно.

## Какой хостинг

**Бесплатно и без карты → PythonAnywhere Free** (рекомендую; всегда онлайн):
`deploy/pythonanywhere.md`. Использует `pa_wsgi.py`.

Платные/условно-бесплатные (нужна карта или сон):
- Fly.io — бесплатный лимит для одного лёгкого приложения, при регистрации просят карту.
- Render Free — веб-сервис засыпает после ~15 мин простоя (бот/панель в этот момент не отвечают).
- Oracle Cloud Free — честный бесплатный ARM-VPS, но при регистрации нужна карта.
- VPS с systemd — классика, см. ниже; нужен сервер.

## VPS (рекомендую при наличии: постоянный диск и приватность)

```sh
apt-get update && apt-get install -y python3 git git-crypt caddy
git clone https://github.com/Karishka-sr/cestudio-site.git /srv/cestudio/src
cd /srv/cestudio/src && git-crypt unlock /path/to/git-crypt.key

mkdir -p /srv/cestudio/app /srv/cestudio/data
cp control.py server.py index.html style.css avatar.jpg stars.png /srv/cestudio/app/
cp visits.json counter.key /srv/cestudio/data/        # сохранить счётчик
chown -R www-data:www-data /srv/cestudio

cat > /srv/cestudio/.env <<'EOF'
TG_BOT_TOKEN=...
TG_OWNER_ID=...
EOF
chmod 600 /srv/cestudio/.env

cp deploy/cestudio.service /etc/systemd/system/
# в cestudio.service заменить PUBLIC_URL=https://example.com на свой домен
systemctl daemon-reload && systemctl enable --now cestudio

cp deploy/Caddyfile /etc/caddy/Caddyfile   # заменить домен
systemctl reload caddy
```

`visitor-ips.log` содержит сырые IP — переноси только если он нужен на новом хосте.

## Fly.io

```sh
fly auth login
fly volumes create cestudio_data --size 1 -a cestudio-site
fly secrets set TG_BOT_TOKEN=... TG_OWNER_ID=... -a cestudio-site
fly deploy --config deploy/fly.toml
```

В `deploy/fly.toml` замени `app` и `PUBLIC_URL` на свой URL.
Образ `ghcr.io/karishka-sr/cestudio-site:latest` собирает workflow `Docker image`.

## Render

1. Создай аккаунт Render и добавь registry credential для GHCR (если образ приватный).
2. New → Blueprint → репозиторий `Karishka-sr/cestudio-site`, файл `deploy/render.yaml`.
3. Заполни `PUBLIC_URL`, `TG_BOT_TOKEN`, `TG_OWNER_ID`.
4. Диск `/data` требует платного плана (`starter`).

## Панель и PIN (только владелец)

- Панель и APK — **только для владельца**. PIN никому не передавай.
- PIN генерируется длинным: 43 символа (`secrets.token_urlsafe(32)`).
- Бот присылает PIN по команде `/admin` (и один раз при старте контроллера).
- На хосте PIN лежит в `/data/admin.pin`; можно задать свой длинный через `ADMIN_PIN`.
- Android-приложение: https://github.com/Karishka-sr/cestudio-control/releases/latest
- На панели: статус, уникальные посетители, визиты, бот, кнопки «Включить»/«Выключить».

## После запуска

- `PUBLIC_URL` должен быть публичным URL хоста: от него строятся ссылки в боте и панели.
- `CORS_ORIGINS` уже содержит `https://karishka-sr.github.io`.
- Обнови `NB_API` в `docs/index.html` на URL хоста и запушь: Actions пересоберёт Pages.
- Проверь `https://HOST/healthz` → `{"ok": true, "site": "on"}`, `https://HOST/api/status`.
- Перенеси `visits.json`, `counter.key`, `site.state`, `admin.pin` в `/data`, чтобы сохранить счётчик и PIN.
- Секреты (`TG_BOT_TOKEN`, `TG_OWNER_ID`) — только в env/секретах хоста, не в git.
