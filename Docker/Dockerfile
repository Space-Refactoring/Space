FROM debian:trixie-slim AS base

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN groupadd --system --gid 1000 appgroup && \
    useradd --system --uid 1000 --gid appgroup --no-create-home \
        --home-dir /tmp --shell /usr/sbin/nologin appuser

ENV HOME=/tmp

WORKDIR /app


FROM base AS compiler

ARG OS_TARGET=win32
ARG CPU_TARGET=i386
ARG CCOMPILER=ppcross386

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        fpc \
        fpc-source \
        lazarus \
        make \
        gcc \
        mingw-w64 \
        curl \
        ca-certificates && \
    FPCVER="$(fpc -iV)" && \
    mkdir -p /tmp/fpc-src && \
    curl -fsSL "https://downloads.freepascal.org/fpc/dist/${FPCVER}/source/fpc-${FPCVER}.source.tar.gz" \
        | tar -xz -C /tmp/fpc-src --strip-components=1 && \
    make -C /tmp/fpc-src clean all OS_TARGET="${OS_TARGET}" CPU_TARGET="${CPU_TARGET}" && \
    make -C /tmp/fpc-src crossinstall OS_TARGET="${OS_TARGET}" CPU_TARGET="${CPU_TARGET}" INSTALL_PREFIX=/usr && \
    ln -sf "/usr/lib/fpc/${FPCVER}/${CCOMPILER}" "/usr/bin/${CCOMPILER}" && \
    { \
        echo "-Fu/usr/lib/fpc/${FPCVER}/units/\$fpctarget"; \
        echo "-Fu/usr/lib/fpc/${FPCVER}/units/\$fpctarget/*"; \
        echo "-Fu/usr/lib/fpc/${FPCVER}/units/\$fpctarget/rtl"; \
    } >> /etc/fpc.cfg && \
    LAZDIR="$(readlink -f /usr/lib/lazarus/default)" && \
    lazbuild --os="${OS_TARGET}" --cpu="${CPU_TARGET}" --ws="${OS_TARGET}" \
        "${LAZDIR}/lcl/interfaces/lcl.lpk" && \
    rm -rf /tmp/fpc-src /tmp/.lazarus /tmp/.config /tmp/.fppkg && \
    apt-get remove -y curl ca-certificates && \
    apt-get autoremove -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

USER appuser:appgroup


FROM compiler AS wine

USER root

RUN dpkg --add-architecture i386 && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        wine \
        wine32 \
        fonts-wine && \
    rm -rf /var/lib/apt/lists/* && \
    install -d -o appuser -g appgroup /opt/wine

ENV WINEPREFIX=/opt/wine \
    WINEARCH=win32 \
    WINEDEBUG=-all

USER appuser:appgroup

RUN wineboot --init && wineserver --wait


FROM compiler AS coverage

USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        libgtk2.0-dev \
        xvfb \
        xauth \
        kcov && \
    LAZDIR="$(readlink -f /usr/lib/lazarus/default)" && \
    lazbuild --ws=gtk2 "${LAZDIR}/lcl/interfaces/lcl.lpk" && \
    rm -rf /tmp/.lazarus /tmp/.config /tmp/.fppkg && \
    rm -rf /var/lib/apt/lists/*

USER appuser:appgroup
