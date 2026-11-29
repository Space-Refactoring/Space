# Reuse the existing Windows cross-compiler through the Compose build context.
FROM compiler

ARG UID=1000
ARG GID=1000

WORKDIR /app

RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        wine \
        wine32 \
        fonts-wine && \
    rm -rf /var/lib/apt/lists/* && \
    groupadd --system --gid ${GID} appgroup && \
    useradd --system --uid ${UID} --gid appgroup --home-dir /tmp/space-test-home --shell /usr/sbin/nologin appuser

# Build the Windows LCL while system package directories are still writable.
# Test runs themselves use the unprivileged appuser.
RUN set -eu; \
    for candidate in /usr/lib/lazarus /usr/lib/lazarus/*; do \
        if [ -d "$candidate/lcl" ]; then \
            lazbuild --lazarusdir="$candidate" --os=win32 --cpu=i386 --ws=win32 \
                "$candidate/lcl/interfaces/lcl.lpk"; \
            printf '%s\n' "$candidate" > /etc/space-test-lazarus-dir; \
            exit 0; \
        fi; \
    done; \
    echo "Lazarus-Verzeichnis mit lcl wurde nicht gefunden." >&2; exit 1

# Keep the test entrypoint inside the image, including LF line endings.
RUN printf '%s\n' \
    '#!/bin/sh' \
    'set -eu' \
    'mkdir -p /tmp/space-tests "$HOME"' \
    'lazbuild --lazarusdir="$(cat /etc/space-test-lazarus-dir)" --build-mode=Docker --build-all --os=win32 --cpu=i386 --ws=win32 tests/TestRunner.lpi' \
    'exec wine /tmp/space-tests/TestRunner.exe "$@"' \
    > /usr/local/bin/space-tests

USER appuser:appgroup

ENV HOME=/tmp/space-test-home \
    WINEPREFIX=/tmp/space-test-home/.wine \
    WINEARCH=win32 \
    WINEDEBUG=-all

ENTRYPOINT ["sh", "/usr/local/bin/space-tests"]
CMD ["--all", "--format=plain"]
