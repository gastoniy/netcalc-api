FROM cgr.dev/chainguard/python:latest-dev@sha256:7987572490c3fd25cff98c4eb1ed5b5c55ff242a903317b46457f819fff3907c AS builder

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /build

RUN python -m venv --without-pip /build/venv

ENV PATH="/build/venv/bin:$PATH"

COPY --chown=nonroot:nonroot requirements.txt .

# --require-hashes: every wheel must match a sha256 recorded in the lock, so a
RUN pip install --no-cache-dir --require-hashes \
    --target=/build/site-packages -r requirements.txt

FROM cgr.dev/chainguard/python:latest@sha256:13cbd50081a43ebafdd75a287f6a05de939b11dc2bd21f1ecfbe269d58fb8776 AS final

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
