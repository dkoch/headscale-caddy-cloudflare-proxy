#!/bin/ash
trap 'kill -TERM $PID' TERM INT

echo "This is Tailscale-Caddy-proxy version"
tailscale --version

if [ ! -z "$SKIP_CADDYFILE_GENERATION" ] ; then
   echo "Skipping Caddyfile generation as requested via environment"
else
   echo "Building Caddy configfile"

   mkdir -p /etc/caddy

   if [ ! -z "$CLOUDFLARE_DNS_API_TOKEN" ] ; then
      echo "Note: Using Cloudflare-based DNS challenge for Let's Encrypt."

cat >> /etc/caddy/Caddyfile <<EOL
{
  servers {
    protocols h1 h2
  }
}

${TS_HOSTNAME}.${TS_TAILNET} {
  tls {
    dns cloudflare ${CLOUDFLARE_DNS_API_TOKEN}
    resolvers 1.1.1.1
  }

  reverse_proxy ${CADDY_TARGET}
}

EOL

      caddy fmt /etc/caddy/Caddyfile --overwrite
   fi
fi

echo "Starting Caddy"
caddy start --config /etc/caddy/Caddyfile

echo "Starting Tailscale"

exec /usr/local/bin/containerboot
