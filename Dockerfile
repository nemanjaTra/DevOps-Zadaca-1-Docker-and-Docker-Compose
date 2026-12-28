# ---------- Фаза 1: ги инсталира библиотеките ----------
FROM python:3.14-alpine AS builder

RUN python -m venv /opt/venv

# Прво само requirements.txt: додека не се смени, Docker го користи кешот.
COPY requirements.txt .
RUN /opt/venv/bin/pip install --no-cache-dir -r requirements.txt \
    && /opt/venv/bin/pip uninstall -y pip

# ---------- Фаза 2: конечната слика ----------
FROM python:3.14-alpine

ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# Обичен корисник, без лозинка и без домашна папка.
RUN adduser -D -H -u 10001 appuser

WORKDIR /app

# Од првата фаза се зема само готовата околина.
COPY --from=builder /opt/venv /opt/venv
COPY app/ .

USER appuser

EXPOSE 8000

HEALTHCHECK --interval=10s --timeout=5s --start-period=10s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1:8000/health || exit 1

CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "2", "--worker-tmp-dir", "/dev/shm", "main:app"]
