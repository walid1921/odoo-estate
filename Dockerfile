# ============================================================
# PREPARE
# ============================================================
FROM python:3.13-slim AS prepare

WORKDIR /odoo

COPY . .

RUN find addons -regex ".*\.po$" -not -regex ".*(de|en)\.po$" -type f -delete


# ============================================================
# BUILDER
# ============================================================
FROM python:3.13-slim AS builder

ARG TARGETARCH

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean && \
    apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        python3-dev \
        pkg-config \
        libffi-dev \
        libssl-dev \
        libxml2-dev \
        libxslt1-dev \
        zlib1g-dev \
        libpq-dev \
        libldap-dev \
        libsasl2-dev \
        libcairo2-dev \
        curl \
        ca-certificates

COPY --from=ghcr.io/astral-sh/uv:0.5 /uv /uvx /usr/local/bin/

COPY requirements.txt .
RUN --mount=type=cache,target=/root/.cache/uv \
    uv venv /opt/venv && \
    VIRTUAL_ENV=/opt/venv uv pip install -v -r requirements.txt pycairo

RUN case ${TARGETARCH:-amd64} in \
        amd64)   ARCH=amd64   ;; \
        arm64)   ARCH=arm64   ;; \
        ppc64le) ARCH=ppc64el ;; \
    esac && \
    curl -fsSL -o /tmp/wkhtmltox.deb \
        https://github.com/wkhtmltopdf/packaging/releases/download/0.12.6.1-3/wkhtmltox_0.12.6.1-3.bookworm_${ARCH}.deb


# ============================================================
# RUNTIME
# ============================================================
FROM python:3.13-slim

LABEL org.opencontainers.image.authors="Wim Wenigerkind HEPTACOM GmbH <wenigerkind@heptacom.de>"

ENV LANG=C.UTF-8 \
    PATH="/opt/venv/bin:$PATH" \
    ODOO_RC=/odoo/odoo.conf

WORKDIR /odoo

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean && \
    apt-get update && apt-get install -y --no-install-recommends \
        gnupg curl ca-certificates && \
    echo "deb http://apt.postgresql.org/pub/repos/apt trixie-pgdg main" > /etc/apt/sources.list.d/pgdg.list && \
    curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --dearmor -o /etc/apt/trusted.gpg.d/pgdg.gpg && \
    apt-get update && apt-get install -y --no-install-recommends \
        postgresql-client-18 \
        libxml2 \
        libxslt1.1 \
        libpq5 \
        libldap2 \
        libsasl2-2 \
        libcairo2 \
        libjpeg62-turbo \
        fontconfig \
        libxrender1 \
        xfonts-75dpi \
        xfonts-base && \
    apt-get purge -y gnupg && \
    apt-get autoremove -y

COPY --from=builder /opt/venv /opt/venv

COPY --from=builder /tmp/wkhtmltox.deb /tmp/wkhtmltox.deb
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    apt-get install -y --no-install-recommends /tmp/wkhtmltox.deb && \
    rm /tmp/wkhtmltox.deb

COPY --from=prepare /odoo /odoo

RUN chmod +x entrypoint.sh bin/generate-odoo-conf.sh

EXPOSE 8069

ENV ODOO_RC=/odoo/odoo.conf

ENTRYPOINT ["./entrypoint.sh"]