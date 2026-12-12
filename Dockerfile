FROM python:3.12-slim
WORKDIR /app
COPY server.py control.py index.html style.css avatar.jpg stars.png ./
ENV PORT=8080 \
    PRIVATE=/data \
    VISITS_FILE=/data/visits.json \
    SALT_FILE=/data/counter.key \
    IP_LOG=/data/visitor-ips.log \
    CORS_ORIGINS=https://karishka-sr.github.io
RUN mkdir -p /data
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD python3 -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/healthz')" || exit 1
CMD ["python3", "control.py"]
