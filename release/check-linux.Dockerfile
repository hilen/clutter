FROM debian:trixie-slim
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    xvfb xauth xdotool openbox wmctrl mesa-vulkan-drivers libxkbcommon0 \
    libxrandr2 libxi6 libxfixes3 libxcursor1 libatomic1 desktop-file-utils \
    libwayland-client0 libvulkan1 libcairo2 ca-certificates \
    && rm -rf /var/lib/apt/lists/*
COPY . /packages/
WORKDIR /packages
RUN dpkg -i ./*.deb && desktop-file-validate /usr/share/applications/clutter.desktop
RUN bash check.sh
