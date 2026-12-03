#escape=`
FROM --platform=linux/$TARGETARCH debian:stable-slim AS prepare

ARG TARGETARCH
ARG CM_WEBADMIN_VERSION=9.10.8197.502
ADD codemeter-lite_${CM_WEBADMIN_VERSION}_${TARGETARCH}.deb /cmlite.deb

RUN dpkg-deb -xv /cmlite.deb /codemeter

FROM --platform=linux/$TARGETARCH debian:stable-slim
ARG TARGETARCH
ARG CM_WEBADMIN_VERSION=9.10.8197.502
ARG CM_WEBADMIN_IMAGE_VERSION=1.0.0

LABEL `
    org.opencontainers.image.url="https://github.com/wibu-systems/docker-codemeter" `
    org.opencontainers.image.documentation="https://github.com/wibu-systems/docker-codemeter" `
    org.opencontainers.image.source="https://github.com/wibu-systems/docker-codemeter" `    
    org.opencontainers.image.authors="info@wibu.com"`    
    org.opencontainers.image.version=${CM_WEBADMIN_VERSION}`
    org.opencontainers.image.vendor="WIBU-SYSTEMS AG"`
    org.opencontainers.image.title="CodeMeter WebAdmin"`
    org.opencontainers.image.description="CodeMeter WebAdmin to manage a Running CodeMeter Instance"`
    com.wibu.version=${CM_WEBADMIN_VERSION}`
    com.wibu.image.version=${CM_WEBADMIN_IMAGE_VERSION}`
    com.wibu.opensource.path="/usr/share/doc/CodeMeter/OpenSource_en.pdf"`
    com.wibu.eula.path="/usr/share/doc/codemeter/copyright"

ENV DEBIAN_FRONTEND=noninteractive `
    LANG='en_US.UTF-8' `
    LANGUAGE='en_US:en' `
    LC_ALL='en_US.UTF-8' `
    CM_WEBADMIN_CONTAINER=1

COPY --from=prepare /codemeter/usr/sbin/CmWebAdmin /usr/sbin/CmWebAdmin
COPY --from=prepare /codemeter/usr/bin/cmu /usr/bin/cmu
COPY --from=prepare /codemeter/usr/lib/*-linux-gnu*/libwibucm.so /usr/lib/libwibucm.so
COPY --from=prepare /codemeter/usr/share/doc/CodeMeter/OpenSource_en.pdf /usr/share/doc/CodeMeter/OpenSource_en.pdf
COPY --from=prepare /codemeter/usr/share/doc/codemeter-lite/copyright /usr/share/doc/codemeter/copyright

# declare volume first
VOLUME [ "/etc/wibu/CodeMeter" ]

COPY --chmod=755 entrypoint.sh /entrypoint.sh
COPY --chmod=755 healthcheck.sh /healthcheck.sh
COPY Server.ini /etc/wibu/CodeMeter/Server.ini

RUN <<EOF
#!/bin/bash -ex

apt update
apt install -y locales curl
rm -rf /var/lib/apt/lists/*
localedef -i en_US -c -f UTF-8 -A /usr/share/locale/locale.alias en_US.UTF-8
useradd --system --user-group --no-create-home codemeter-webadmin ;

mkdir -p /var/lib/CodeMeter/WebAdmin
chown -R codemeter-webadmin:codemeter-webadmin /var/lib/CodeMeter/WebAdmin
chown -R codemeter-webadmin:codemeter-webadmin /etc/wibu/CodeMeter/

EOF

# For HTTP Communication
EXPOSE 22352

# For HTTPS Communication
EXPOSE 22353
STOPSIGNAL SIGINT

# For WebAdmin we don't need extra permissions
USER codemeter-webadmin
HEALTHCHECK --start-period=3s --interval=1m --start-interval=2s CMD /healthcheck.sh

ENTRYPOINT [ "/entrypoint.sh" ]
