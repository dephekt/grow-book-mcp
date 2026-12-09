FROM ghcr.io/astral-sh/uv:0.9.21 AS uv

# The dual-index backend embeds via Voyage's HTTP API (api.voyageai.com); the
# container needs outbound HTTPS at ingest and query time. PyMuPDF/Pillow ship
# self-contained musllinux wheels, so no poppler/system PDF or GPU deps are needed.
FROM docker.io/python:3.12-alpine

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_NO_CACHE=1 \
    UV_PYTHON_DOWNLOADS=never \
    UV_PROJECT_ENVIRONMENT=/opt/venv \
    PATH="/opt/venv/bin:${PATH}"

COPY --from=uv /uv /uvx /usr/local/bin/

RUN apk upgrade --no-cache && apk add --no-cache ca-certificates curl libgomp libstdc++

WORKDIR /app

COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project

COPY app/cci_blackbook /app/app/cci_blackbook
RUN uv sync --locked --no-dev

EXPOSE 8000

CMD ["cci-blackbook-mcp"]
