# Постоянный хостинг CeStudio

Сервер — обычный Python 3 (только stdlib). Ему нужны постоянный диск и HTTPS.
Состояние: `visits.json` (хэши), `counter.key` (соль), `visitor-ips.log` (сырые IP — только для владельца).

## Вариант 1. VPS (рекомендую: постоянный диск и приватность)

```sh
apt-get update && apt-get install -y python3 git git-crypt caddy
git clone https://github.com/Karishka-sr/cestudio-site.git /srv/cestudio/src
cd /srv/cestudio/src && git-crypt unlock /path/to/git-crypt.key

mkdir -p /srv/cestudio/app /srv/cestudio/data
cp server.py index.html style.css avatar.jpg stars.png /srv/cestudio/app/
cp visits.json counter.key /srv/cestudio/data/        # сохранить счётчик
chown -R www-data:www-data /srv/cestudio

cat > /srv/cestudio/.env <<'EOF'
TG_BOT_TOKEN=...
TG_OWNER_ID=...
EOF
chmod 600 /srv/cestudio/.env

cp deploy/cestudio.service /etc/systemd/system/
systemctl daemon-reload && systemctl enable --now cestudio

cp deploy/Caddyfile /etc/caddy/Caddyfile   # заменить домен
systemctl reload caddy
```

`visitor-ips.log` содержит сырые IP. Переноси его только если он нужен на новом хосте.

## Вариант 2. Fly.io

```sh
fly auth login
fly volumes create cestudio_data --size 1 -a cestudio-site
fly secrets set TG_BOT_TOKEN=... TG_OWNER_ID=... -a cestudio-site
fly deploy --config deploy/fly.toml
```

Образ `ghcr.io/karishka-sr/cestudio-site:latest` собирает workflow `Docker image`.
Если пакет приватный, настрой для Fly доступ к GHCR (или сделай пакет публичным).

## Вариант 3. Render

1. Создай аккаунт Render и добавь registry credential для GHCR (если образ приватный).
2. New → Blueprint → репозиторий `Karishka-sr/cestudio-site`, файл `deploy/render.yaml`.
3. Заполни `TG_BOT_TOKEN` и `TG_OWNER_ID`.
4. Диск `/data` требует платного плана (`starter`).

## После запуска

- Пропиши в `CORS_ORIGINS` на хосте origin Pages: `https://karishka-sr.github.io`.
- Обнови `NB_API` в `docs/index.html` на URL нового хоста (`https://...`) и запушь:
  Actions пересоберёт Pages.
- Проверь: `https://HOST/healthz` → `{"ok": true}`, `https://HOST/api/count` → счётчик.
- Секреты (`TG_BOT_TOKEN`, `TG_OWNER_ID`) храни только в env/секретах хоста, не в git.
