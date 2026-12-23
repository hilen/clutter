FROM debian:trixie-slim AS compiler
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential clang curl ca-certificates openssh-client git \
    libcairo2 libatomic1 libvulkan1 file desktop-file-utils patchelf \
    libfuse2t64 xz-utils squashfs-tools zsync libglib2.0-bin \
    libx11-6 libxext6 libxi6 libxrandr2 libxcursor1 libxfixes3 \
    libwayland-client0 libwayland-cursor0 libwayland-egl1 libxkbcommon0 \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /work/hilen
COPY hilen/ ./
RUN make driver
ENV PATH="/work/hilen/target/self-host:${PATH}" HILEN_GRAPHICS_RUNTIME=/work/graphics
COPY graphics/ /work/graphics/
COPY tools/ /usr/local/bin/
RUN chmod 755 /usr/local/bin/linuxdeploy /usr/local/bin/linuxdeploy-plugin-appimage
ENV APPIMAGE_EXTRACT_AND_RUN=1
WORKDIR /work/apps/clutter
COPY updater/ /work/libs/updater/
COPY app/ ./

FROM compiler AS built
RUN make build

FROM built AS package
ARG VERSION
RUN bash release/linux.sh "$VERSION"

FROM scratch AS files
COPY --from=package /work/apps/clutter/dist/ /
