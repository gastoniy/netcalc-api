FROM cgr.dev/chainguard/python:latest-dev@sha256:4ce2a816a359b0fd231a23361edaa15284143d2209bfc3e85ea4fca8a4dfc8d5 AS builder

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /build

RUN python -m venv --without-pip /build/venv

ENV PATH="/build/venv/bin:$PATH"

COPY --chown=nonroot:nonroot requirements.txt .

# --require-hashes: every wheel must match a sha256 recorded in the lock, so a
RUN pip install --no-cache-dir --require-hashes \
    --target=/build/site-packages -r requirements.txt

FROM cgr.dev/chainguard/python:latest@sha256:132d5a4bcae283946e429b5f727acd8e13188c56d8cc0dc86a9c4e4c7be50797 AS final

# Overridable at build time (default is dev):
# --build-arg APP_VERSION=$(git rev-parse --short HEAD)
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION} \
    PYTHONUNBUFFERED=1

LABEL org.opencontainers.image.title="netcalc-api" \
      org.opencontainers.image.description="Subnet/CIDR calculator API" \
      org.opencontainers.image.revision="${APP_VERSION}" \
      org.opencontainers.image.source="https://github.com/gastoniy/netcalc-api" \
      org.opencontainers.image.licenses="MIT"

WORKDIR /application

COPY --from=builder --chown=nonroot:nonroot /build/site-packages /application/site-packages
COPY --chown=nonroot:nonroot /app /application/app

ENV PYTHONPATH="/application/site-packages:/application"

EXPOSE 8000

CMD ["-m", "app"]
