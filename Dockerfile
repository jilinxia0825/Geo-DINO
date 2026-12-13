# Build only after preparing the source-free portable release directory.
# Context: build/distribution/geodino-linux-x86_64/
FROM ubuntu:22.04
RUN apt-get update && apt-get install -y --no-install-recommends \
    libgl1 libglib2.0-0 libgomp1 ca-certificates \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /opt/geodino
COPY . /opt/geodino/
ENV NVIDIA_VISIBLE_DEVICES=all NVIDIA_DRIVER_CAPABILITIES=compute,utility
RUN /opt/geodino/geodino --version
ENTRYPOINT ["/opt/geodino/geodino"]
