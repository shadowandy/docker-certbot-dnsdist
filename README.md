## Docker setup for DNS-over-TLS and DNS-over-HTTP with dnsdist, let's encrypt (certbot) and CloudFlare

This setup make use of the vanilla docker images from **certbot** and **powerdns**:

- `certbot/dns-cloudflare`
- `powerdns/dnsdist-20:2.0.12`

Instead of exposing 80/tcp for domain validation, this setup uses DNS-01 challenge. I am using cloudflare for the domain, hence the need for cloudflare api key to for the challenge verification.

The following scripts are introduced to manage the cert request and renewals:

Script | Purpose
--|--
`./volume/entrypoint.sh` | Initiates or renews the certificate for DoT and DoH
`./volume/deploy-hook.sh` | Moves the certificate and sets the file permission for the dnsdist container to use
`./volume/conf.d/10-hotreload.conf` | LUA script to hot-reload dnsdist upon detecting certificate renewal


## Setup Instructions

### 1. Clone repo

Clone the repo for the necessary files
```
git clone https://www.github.com/shadowandy/docker-certbot-dnsdist.git
```

### 2. Edit the files

File | Variables to edit
--|--
`./compose.yml` | Under *certbot:*, update `CERT_DOMAIN` and `CERT_EMAIL`. <br> Under *dnsdist:*, update `CERT_DOMAIN` with the same value as above
`./volume/cloudflare.ini` | Update `dns_cloudflare_api_token` with your cloudflare api key that has permission to update domain records

### 3. Set correct file permissions

```
chmod a+x ./volume/entrypoint.sh ./volume/deploy-hook.sh
chown 400 ./volume/cloudflare.ini
```

### 4. Tweak dnsdist's DoH and DoT behavior

Feel free to tweak the settings in the following files under `./volume/conf.d/`

File | Purpose
--|--
`./volume/conf.d/00-base.conf` | Base configurations
`./volume/conf.d/10-hotreload.conf` | LUA script to detect cert refreshes and reload dnsdist
`./volume/conf.d/20-upstream.conf` | Upstream DNS servers to use
`./volume/conf.d/30-dot.conf` | DNS-over-TLS configuration
`./volume/conf.d/30-doh.conf` | DNS-over-HTTPS configuration

