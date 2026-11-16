#!/bin/sh
set -eu
/opt/northstar-english/tools/certbot/bin/certbot renew --quiet --config-dir /opt/northstar-english/tls --work-dir /opt/northstar-english/certbot-work --logs-dir /opt/northstar-english/certbot-logs --deploy-hook '/usr/sbin/nginx -t && /bin/systemctl reload nginx'
