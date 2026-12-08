FROM eclipse-temurin:21-jre-jammy

RUN apt-get update \
    && apt-get install -y --no-install-recommends bzip2 ca-certificates curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/photon
RUN curl --fail --silent --show-error --location --retry 3 \
      https://github.com/komoot/photon/releases/download/1.0.1/photon-1.0.1.jar \
      --output photon.jar \
    && echo '4ef937f7f33fb89fef403f825edae14299240a0115df756f8fad67b3dc266437  photon.jar' | sha256sum --check -

COPY start.sh ./start.sh

ENV PORT=10000
EXPOSE 10000
ENTRYPOINT ["/bin/bash", "/opt/photon/start.sh"]
