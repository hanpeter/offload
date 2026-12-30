FROM python:3.13-slim AS builder

# Install build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    libheif-dev \
    exiftool

# Collect Perl and ExifTool for the distroless runtime, with package records for image scanners
RUN set -eo pipefail && mkdir -p /exiftool-root/var/lib/dpkg/status.d && \
    packages=$(dpkg-query -W -f '${db:Status-Abbrev} ${Package}\n' 'perl*' 'libperl*' libimage-exiftool-perl \
    | awk '$1 == "ii" {print $2}') && \
    for p in $packages; do dpkg-query -s "$p" > "/exiftool-root/var/lib/dpkg/status.d/$p"; done && \
    dpkg -L $packages \
    | grep -E '^/usr/(bin|lib|share/perl)' \
    | while read -r f; do if [ -f "$f" ] || [ -L "$f" ]; then cp -a --parents "$f" /exiftool-root; fi; done

# Install Poetry
ENV POETRY_NO_INTERACTION=1 \
    POETRY_VIRTUALENVS_IN_PROJECT=1 \
    POETRY_NO_CACHE=1 \
    PATH="/opt/poetry/bin:$PATH"
RUN python3 -m venv /opt/poetry && \
    /opt/poetry/bin/pip install --no-cache-dir poetry==2.5.1

# Set working directory
WORKDIR /offload

# Copy dependency files and README
COPY pyproject.toml poetry.lock README.md ./

# Install dependencies
RUN poetry install --without=dev --no-root

# Set the package version from the release tag
ARG VERSION=0.0.0
RUN poetry version "${VERSION}"

# Copy application code
COPY offload/ ./offload/

# Install application
RUN poetry install --without=dev

# Fix Python symlinks in venv to point to distroless Python 3.13
RUN rm -f /offload/.venv/bin/python* && \
    ln -s /usr/bin/python /offload/.venv/bin/python && \
    ln -s /usr/bin/python /offload/.venv/bin/python3 && \
    ln -s /usr/bin/python /offload/.venv/bin/python3.13

FROM gcr.io/distroless/python3-debian13 AS runtime

# Set working directory
WORKDIR /offload

# Copy Perl and ExifTool from builder
COPY --from=builder /exiftool-root/ /

# Copy virtual environment from builder
COPY --from=builder /offload/.venv /offload/.venv
COPY --from=builder /offload/offload /offload/offload

# Set entrypoint
ENTRYPOINT ["/offload/.venv/bin/offload"]
