# OpenWebUI patched build — homelab fork
# Builds upstream OpenWebUI at OPENWEBUI_GIT_REF, applies our audio.ts patch,
# replaces the static frontend bundle in the upstream image with the patched build.

ARG OPENWEBUI_GIT_REF=v0.9.2

# ---------- frontend build ----------
FROM node:22-alpine AS builder
ARG OPENWEBUI_GIT_REF
RUN apk add --no-cache git python3 make g++ bash
WORKDIR /src
RUN git clone --depth 1 --branch ${OPENWEBUI_GIT_REF} https://github.com/open-webui/open-webui.git .

# Apply patches (each *.patch in /patches in alphabetical order)
COPY patches/ /patches/
RUN set -eux ; \
    for p in /patches/*.patch ; do \
      echo "Applying $p" ; \
      git apply --verbose "$p" ; \
    done ; \
    # Sanity: assert the patch landed by grepping for the marker.
    grep -q 'BUG-OWUI-1' src/lib/utils/audio.ts || (echo "patch marker missing"; exit 1) ; \
    # Sanity: assert no other .ts/.svelte files were touched.
    git diff --name-only HEAD | tee /tmp/patched-files ; \
    test "$(cat /tmp/patched-files)" = "src/lib/utils/audio.ts"

RUN npm ci --no-audit --no-fund
RUN npm run build

# ---------- final image ----------
FROM ghcr.io/open-webui/open-webui:${OPENWEBUI_GIT_REF}
ARG OPENWEBUI_GIT_REF
COPY --from=builder /src/build /app/build

LABEL org.opencontainers.image.source="https://github.com/dragoshont/openwebui-patched"
LABEL org.opencontainers.image.description="OpenWebUI ${OPENWEBUI_GIT_REF} + BUG-OWUI-1 audio.ts halt() patch (see homelab SDD-26)"
LABEL org.opencontainers.image.licenses="MIT"
LABEL homelab.upstream-ref="${OPENWEBUI_GIT_REF}"
