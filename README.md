# OpenWebUI Patched (homelab fork)

A minimal-delta build of [open-webui/open-webui](https://github.com/open-webui/open-webui)
with one patch applied: **`patches/0001-fix-audioqueue-halt-empty-src.patch`**.

## Why this exists

OpenWebUI's "Read Aloud" button (TTS playback of assistant messages) is silent
on iOS Safari and Chromium-Electron because `AudioQueue#halt()` in
`src/lib/utils/audio.ts` assigns `audio.src = ''`, which raises
`MEDIA_ELEMENT_ERROR code 4` and poisons the persistent `<audio>` element.
The next blob URL never plays.

Full diagnostic write-up: [SDD-26 in dragoshont/homelab](https://github.com/dragoshont/homelab/blob/main/docs/sdd/26-openwebui-tts-readaloud-fix/spec.md).

The same patch is being submitted to upstream. When merged there, this fork
will be retired (a weekly audit job in the homelab repo opens a tracking
issue when the upstream tag no longer needs the patch).

## What's in this image

- Base: `ghcr.io/open-webui/open-webui:<UPSTREAM_REF>`
- Frontend `/app/build` rebuilt from source with the audio patch applied.
- Backend Python image, models, configs: unchanged.

## Tag scheme

`<upstream-tag>-homelab.<n>`, e.g. `v0.9.2-homelab.1`. The trailing
counter increments only if we add or fix a homelab patch against the
same upstream tag. A new upstream release resets the counter to `.1`.

## Reproducing the build

```bash
docker buildx build --platform linux/amd64,linux/arm64 \
  --build-arg OPENWEBUI_GIT_REF=v0.9.2 \
  -t openwebui-patched:test .
```

## Provenance

Every published tag carries:
- multi-arch manifest (linux/amd64 + linux/arm64)
- SBOM (SPDX-JSON, attached as OCI artifact)
- cosign keyless signature (Sigstore)
- Trivy CVE scan results in the build summary

License: MIT. Upstream OpenWebUI is BSD-3-Clause-with-Attribution; this
repo only ships the patch + Dockerfile, both MIT.
