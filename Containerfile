# Linux build/test image for Enpei (Podman or Docker compatible)
FROM docker.io/library/gcc:14-bookworm

RUN apt-get update \
 && apt-get install -y --no-install-recommends cmake ninja-build gdb openssh-server \
 && rm -rf /var/lib/apt/lists/*

WORKDIR /work/Enpei
CMD ["bash"]
