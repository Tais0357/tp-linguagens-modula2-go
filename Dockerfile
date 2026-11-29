FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
    gm2 \
    golang-go \
    build-essential \
    time \
    binutils \
    file \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

COPY . /workspace

RUN sed -i 's/\r$//' /workspace/scripts/*.sh && chmod +x /workspace/scripts/*.sh

CMD ["bash"]
