FROM python:3.5-slim-stretch

LABEL maintainer="LORE Docker Desktop"

# Debian Stretch is archived; point apt at archive.debian.org
RUN sed -i 's/deb.debian.org/archive.debian.org/g' /etc/apt/sources.list \
 && sed -i 's|security.debian.org|archive.debian.org|g' /etc/apt/sources.list \
 && sed -i '/stretch-updates/d' /etc/apt/sources.list \
 && printf 'Acquire::Check-Valid-Until "false";\n' > /etc/apt/apt.conf.d/99no-check-valid

# curl/ca-certificates are needed to fetch Node below (slim image ships neither)
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# Node 8 for django-compressor JSX (react-tools)
RUN curl -fsSL https://nodejs.org/dist/v8.17.0/node-v8.17.0-linux-x64.tar.gz \
    | tar -xz -C /usr/local --strip-components=1 \
 && node -v && npm -v

WORKDIR /src

# Pin tooling compatible with Python 3.5 / ancient packages
RUN pip install --no-cache-dir "pip<21" "setuptools<45" "wheel<0.37"

COPY requirements.txt ./
# Install build deps, compile Python packages, then purge compilers to shrink image
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    gcc \
    g++ \
    make \
    libpq-dev \
    libxml2-dev \
    libxslt1-dev \
    libmagic1 \
    libfreetype6 \
    libfontconfig1 \
    ca-certificates \
 && grep -vE '^\s*uwsgi==' requirements.txt > /tmp/requirements-docker.txt \
 && CFLAGS="-Wno-error=misleading-indentation" \
    pip install --no-cache-dir -r /tmp/requirements-docker.txt \
 && apt-get purge -y --auto-remove gcc g++ make git \
 && rm -rf /var/lib/apt/lists/* /tmp/requirements-docker.txt /root/.cache

COPY package.json ./
RUN npm install --production --no-optional \
 && npm cache clean --force

COPY . .

# Collect static assets at build time (sqlite default; no external services needed)
ENV DEBUG=True \
    LORE_DB_DISABLE_SSL=True \
    CELERY_ALWAYS_EAGER=True \
    ALLOWED_HOSTS='["*"]' \
    SECRET_KEY='docker-desktop-lore-secret-key-change-me'

RUN python manage.py collectstatic --noinput

# Normalize Windows CRLF so the shebang works under Linux
RUN sed -i 's/\r$//' /src/docker-entrypoint.sh \
 && chmod +x /src/docker-entrypoint.sh \
 && adduser --disabled-password --gecos "" lore \
 && chown -R lore:lore /src

USER lore

EXPOSE 8070
ENV PORT=8070 \
    XDG_CACHE_HOME=/tmp/.cache

ENTRYPOINT ["/src/docker-entrypoint.sh"]
