# Бесплатный хостинг: PythonAnywhere Free (карта НЕ нужна)

Контроллеру CeStudio нужен постоянно работающий Python-процесс с публичным HTTPS-адресом.
PythonAnywhere Free это даёт бесплатно и без привязки банковской карты:
один веб-адрес `<ваш-логин>.pythonanywhere.com` + возможность держать бота в фоновом потоке.

Используется `pa_wsgi.py`: он запускает `control.py` внутри WSGI-приложения и проксирует
все запросы с вашего домена внутрь. Сайт, панель, `/api/status`, `/control.apk` и бот
работают как обычно, 24/7.

## 1. Аккаунт — бесплатно, без карты

1. Открой https://www.pythonanywhere.com и зарегистрируйся (почта + логин + пароль).
2. Адрес вашего сайта будет `https://<логин>.pythonanywhere.com`.
3. В меню **Account → API token** создай токен — он нужен мне для автодеплоя.

## 2. Файлы на сервере

Загрузи в домашнюю папку: `control.py`, `server.py`, `pa_wsgi.py`,
`index.html`, `style.css`, `avatar.jpg`, `stars.png`.

В `~/cestudio-data` положи секреты:
- `tg-bot.token` — токен Telegram-бота,
- `tg-owner.id` — твой Telegram user id.

Либо задай те же значения через **Web → Web app → Environment variables**:
`TG_BOT_TOKEN`, `TG_OWNER_ID`, `PUBLIC_URL`, `CORS_ORIGINS`, `PRIVATE`.

## 3. Веб-приложение

- **Web → Add a new web app → Manual configuration → Python 3.12.**
- В WSGI-конфиге подключи адаптер: `from pa_wsgi import application`.
  (или создай файл `wsgi.py` в той же папке и вставь эту строку; в Web укажи путь к нему).
- Нажми **Reload**.

## 4. Проверка

- `https://<логин>.pythonanywhere.com/healthz` → `{"ok": true, "site": "on"}`
- `.../admin` → панель; PIN придёт в бот (напиши `/admin`).
- В APK «Управление сервером» впиши URL `https://<логин>.pythonanywhere.com`.
- В GitHub Pages (`docs/index.html`) поменяй `NB_API` на этот же URL.

## Лимиты бесплатного тарифа

- Один веб-адрес на вашем имени, HTTPS, без доплат.
- CPU/память скромные, но для контроллера (небольшой сайт + long-poll бот) хватает.
- Платформа иногда перезапускает воркер — бот переподключается при первом запросе.
- Счётчики и анти-фарминг остаются честными: данные лежат в файлах на диске.