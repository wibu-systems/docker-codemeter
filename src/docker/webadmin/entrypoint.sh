#!/usr/bin/env bash

# Example entrypoint script used for CmWebAdmin Container
# CM_WEBADMIN_CREATE_SELF_SIGNED_CERTIFICATE
#  - Let CmWebAdmin create self-signed certificate and use them for TLS (default: off)
#    Note: this options cannot be used with `CM_WEBADMIN_USE_CUSTOM_CERTIFICATES`
# CM_WEBADMIN_SELF_SIGNED_VALID_DAYS
#  - Define how long those certs are valid in days (default: 30 days)
# CM_WEBADMIN_ENABLE_HTTPS
#  - Enable CmWebAdmin TLS Communication (default: off)
# CM_WEBADMIN_USE_CUSTOM_CERTIFICATES
#  - Enable CmWebAdmin to use custom certificates (default: off)
#    Note: this options cannot be used with `CM_WEBADMIN_CREATE_SELF_SIGNED_CERTIFICATE`
# CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_PATH
#  - Path to your own custom certificate
# CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_KEY_PATH
#  - Path to the key of your own custom certificate


# Set to `on` to create self-signed CmWebAdmin Certificates
CM_WEBADMIN_CREATE_SELF_SIGNED_CERTIFICATE=${CM_WEBADMIN_CREATE_SELF_SIGNED_CERTIFICATE:-off}
CM_WEBADMIN_SELF_SIGNED_VALID_DAYS=${CM_WEBADMIN_SELF_SIGNED_VALID_DAYS:-30}

# Set to `on` to enable TLS Communication
CM_WEBADMIN_ENABLE_HTTPS=${CM_WEBADMIN_ENABLE_HTTPS:-off}

# Set to `on` to use custom certificates
CM_WEBADMIN_USE_CUSTOM_CERTIFICATES=${CM_WEBADMIN_USE_CUSTOM_CERTIFICATES:-off}

CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_PATH=${CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_PATH:-MyCert.pem}
CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_KEY_PATH=${CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_KEY_PATH:-MyCertKey.pem}

#################################################################################

if [[ "${CM_WEBADMIN_CREATE_SELF_SIGNED_CERTIFICATE,,}" == "on" && "${CM_WEBADMIN_USE_CUSTOM_CERTIFICATES,,}" == "on"  ]];
then
  echo "'CM_WEBADMIN_USE_CUSTOM_CERTIFICATES' and 'CM_WEBADMIN_CREATE_SELF_SIGNED_CERTIFICATE' cannot be used together!"
  echo "Please choose one and only one of those options"
  exit 1
fi

#################################################################################

if [[ "${CM_WEBADMIN_CREATE_SELF_SIGNED_CERTIFICATE,,}" == "on" ]];
then
  valid_until=$(date -d "+${CM_WEBADMIN_SELF_SIGNED_VALID_DAYS} days" "+%Y-%m-%d %H:%M:%S")
  /usr/sbin/CmWebAdmin create-self-signed-cert --validUntil="${valid_until} MST"
  CM_WEBADMIN_USE_CUSTOM_CERTIFICATES="on"
  CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_KEY_PATH="/var/lib/CodeMeter/WebAdmin/SelfSignedCertKey.pem"
  CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_PATH="/var/lib/CodeMeter/WebAdmin/SelfSignedCert.pem"
fi

#################################################################################

if [[ "${CM_WEBADMIN_USE_CUSTOM_CERTIFICATES,,}" == "on" ]];
then

  if ! test -f "${CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_KEY_PATH}" ;
  then
    echo "CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_KEY_PATH points to '${CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_KEY_PATH}'"
    echo " but that file seems to not exists"
    exit 1
  fi

  if ! test -f "${CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_PATH}" ;
  then
    echo "CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_PATH points to '${CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_PATH}'"
    echo " but that file seems to not exists"
    exit 1
  fi

  sed -i -E "s|CertificateChainFile=.*$|CertificateChainFile=${CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_PATH}|" /etc/wibu/CodeMeter/Server.ini
  sed -i -E "s|PrivateKeyFile=.*$|PrivateKeyFile=${CM_WEBADMIN_USE_CUSTOM_CERTIFICATE_KEY_PATH}|" /etc/wibu/CodeMeter/Server.ini
fi

#################################################################################

if [[ "${CM_WEBADMIN_ENABLE_HTTPS,,}" == "on" ]];
then
  sed -i "s/Enabled=0/Enabled=1/" /etc/wibu/CodeMeter/Server.ini
else
  sed -i "s/Enabled=1/Enabled=0/" /etc/wibu/CodeMeter/Server.ini
fi

#################################################################################

CM_WEBADMIN_CMD=('/usr/sbin/CmWebAdmin')

set -- "${CM_WEBADMIN_CMD[@]}" "$@"
## replace the current bash process with CmWebAdmin
exec "$@"
