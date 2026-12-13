## Setup Instructions

### 1. Clone repo

Clone the repo for the necessary files
```
git clone https://www.github.com/shadowandy/docker-certbot-dnsdist.git
```

### 2. Edit the files

File | Variables to edit
--|--
`compose.yml` | Under *certbot:*, update `CERT_DOMAIN` and `CERT_EMAIL`. <br> Under *dnsdist:*, update `CERT_DOMAIN` with the same value as above
`volume/cloudflare.ini` | Update `dns_cloudflare_api_token` with your cloudflare api key that has permission to update domain records

### 3. Set correct file permissions

```
chmod a+x entrypoint.sh deploy-hook.sh
chown 400 cloudflare.ini
```

### 4. Tweak dnsdist's DoH and DoT behavior

Feel free to tweak the settings in the following files under `volume/conf.d/`

File | Purpose
--|--
`upstream.conf` | Upstream DNS servers to use
`dot.conf` | DNS-over-TLS configuration
`doh.conf` | DNS-over-HTTPS configuration
`hotreload.conf` | LUA script to detect cert refreshes and reload dnsdist
