#escape=`

FROM --platform=linux/$TARGETARCH debian:stable-slim AS prepare

ARG TARGETARCH
ARG CODEMETER_VERSION=9.10.8178.501
ADD codemeter-lite_${CODEMETER_VERSION}_${TARGETARCH}.deb /cmlite.deb

RUN set -eux; `
    dpkg-deb -xv /cmlite.deb /codemeter;

FROM --platform=linux/$TARGETARCH debian:stable-slim
ARG TARGETARCH
ARG CODEMETER_VERSION=9.10.8178.501
ARG CM_IMAGE_VERSION=2.2.1

LABEL `
    org.opencontainers.image.url="https://github.com/wibu-systems/docker-codemeter" `
    org.opencontainers.image.documentation="https://github.com/wibu-systems/docker-codemeter" `
    org.opencontainers.image.source="https://github.com/wibu-systems/docker-codemeter" `    
    org.opencontainers.image.authors="info@wibu.com"`    
    org.opencontainers.image.version=${CODEMETER_VERSION}`
    org.opencontainers.image.vendor="WIBU-SYSTEMS AG"`
    org.opencontainers.image.title="CodeMeter RunTime Base Image"`
    org.opencontainers.image.description="Contains all required components to use CodeMeter RunTime within a Dockerized environment"`
    com.wibu.version=${CODEMETER_VERSION}`
    com.wibu.image.version=${CM_IMAGE_VERSION}`
    com.wibu.opensource.path="/usr/share/doc/CodeMeter/OpenSource_en.pdf"`
    com.wibu.eula.path="/usr/share/doc/codemeter/copyright"

ENV DEBIAN_FRONTEND=noninteractive `
    LANG='en_US.UTF-8' `
    LANGUAGE='en_US:en' `
    LC_ALL='en_US.UTF-8'

# CodeMeter's default Communication port
EXPOSE 22350

# For CmWAN Communication this port is used
EXPOSE 22351

COPY --from=prepare /codemeter/usr/bin/codemeter-info /usr/bin/codemeter-info
COPY --from=prepare /codemeter/usr/bin/cmu /usr/bin/cmu
COPY --from=prepare /codemeter/usr/sbin/CodeMeterLin /usr/sbin/CodeMeterLin
COPY --from=prepare /codemeter/usr/lib/*-linux-gnu*/libwibucm.so /usr/lib/libwibucm.so
COPY --from=prepare /codemeter/usr/share/doc/CodeMeter/OpenSource_en.pdf /usr/share/doc/CodeMeter/OpenSource_en.pdf
COPY --from=prepare /codemeter/usr/lib/*-linux-gnu*/libcpsrtcm.so /usr/lib/libcpsrtcm.so
COPY --from=prepare /codemeter/usr/share/doc/codemeter-lite/copyright /usr/share/doc/codemeter/copyright

COPY CmServices.yaml /etc/wibu/CodeMeter/cmservices.yaml
COPY --chmod=755 entrypoint.sh /entrypoint.sh
COPY --chmod=755 healthcheck.sh /healthcheck.sh
COPY Server.ini /etc/wibu/CodeMeter/Server.ini

# Those files are optional
COPY --chmod=755 smartbind-entrypoint.sh /smartbind-entrypoint.sh
COPY --chmod=755 docker-proxy-filter.sh /docker-proxy-filter.sh

# declare volume first
VOLUME [ "/etc/wibu/CodeMeter" ]

RUN <<EOF
#!/bin/bash -ex
apt install --update --no-install-recommends -y locales socat
apt upgrade -y
apt purge -y --auto-remove -o APT::AutoRemove::RecommendsImportant=false
apt dist-clean

# since we don't have the installer this needs to be created manually
mkdir -p /var/lib/CodeMeter/CmAct
mkdir -p /var/lib/CodeMeter/CmCloud

localedef -i en_US -c -f UTF-8 -A /usr/share/locale/locale.alias en_US.UTF-8

# Create home directory here since entrypoint requires a writeable directory
useradd --system --user-group --create-home codemeter-backend-classic

# Setup permissions for files usually handled by the CodeMeter Installer
chown -R codemeter-backend-classic:codemeter-backend-classic /var/lib/CodeMeter/CmAct
chown -R codemeter-backend-classic:codemeter-backend-classic /var/lib/CodeMeter/CmCloud
chown -R codemeter-backend-classic:codemeter-backend-classic /etc/wibu/CodeMeter/

# Setup permissions for entrypoints and scripts
chown -R codemeter-backend-classic:codemeter-backend-classic /healthcheck.sh
chown -R codemeter-backend-classic:codemeter-backend-classic /entrypoint.sh

EOF

# Ensure a safe shutdown of the CodeMeter Service
STOPSIGNAL SIGINT

HEALTHCHECK --start-period=8s --interval=1m --start-interval=2s CMD /healthcheck.sh

ENTRYPOINT [ "/entrypoint.sh" ]
