#!/bin/bash
set -euo pipefail

echo "==> Waiting for Postgres..."
until python - <<'PY'
import os, sys
try:
    import psycopg2
    from urllib.parse import urlparse
    url = os.environ.get("DATABASE_URL", "").replace("postgres://", "postgresql://", 1)
    u = urlparse(url)
    conn = psycopg2.connect(
        dbname=(u.path or "/postgres").lstrip("/") or "postgres",
        user=u.username or "postgres",
        password=u.password or "",
        host=u.hostname or "db",
        port=u.port or 5432,
    )
    conn.close()
except Exception as exc:
    sys.stderr.write(str(exc) + "\n")
    sys.exit(1)
PY
do
  sleep 2
done

echo "==> Waiting for Elasticsearch..."
until curl -fsS "http://${ELASTIC_HOST:-elastic}:9200" >/dev/null 2>&1; do
  sleep 2
done

echo "==> Waiting for Redis..."
until python - <<'PY'
import os, sys, redis
url = os.environ.get("BROKER_URL", "redis://redis:6379/4")
try:
    redis.from_url(url).ping()
except Exception as exc:
    sys.stderr.write(str(exc) + "\n")
    sys.exit(1)
PY
do
  sleep 2
done

echo "==> Running migrations..."
python manage.py migrate --noinput

echo "==> Ensuring demo superuser (admin / 123456)..."
python <<'PY'
import os
os.environ.setdefault("DJANGO_SETTINGS_MODULE", "lore.settings")
import django
django.setup()
from django.contrib.auth import get_user_model
User = get_user_model()
username = "admin"
password = "123456"
email = "admin@lore.local"
user, created = User.objects.get_or_create(
    username=username,
    defaults={"email": email},
)
user.email = email
user.is_staff = True
user.is_superuser = True
user.set_password(password)
user.save()
print("Created superuser" if created else "Updated superuser", ":", username)
PY

echo "==> Starting Django development server on 0.0.0.0:8070..."
exec python manage.py runserver 0.0.0.0:8070
