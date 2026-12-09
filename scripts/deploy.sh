#!/bin/sh
# Build the Jekyll site and deploy it as a Worker with a dedicated deploy token
# kept in the macOS Keychain (item "cloudflare-deploy-token"). The everyday
# CLOUDFLARE_API_TOKEN stays read-mostly; this token is read here, handed to
# wrangler for this one process only, and never printed.
#
# One-time setup (you type the token; it is not echoed):
#   security add-generic-password -a "$USER" -s cloudflare-deploy-token -U -w
set -e
cd "$(dirname "$0")/.."

TOKEN="$(security find-generic-password -a "$USER" -s cloudflare-deploy-token -w 2>/dev/null)" || {
  echo "deploy: no 'cloudflare-deploy-token' item in the Keychain (see the setup note at the top of this script)" >&2
  exit 1
}

# TZ=UTC matches Cloudflare's build servers, so dates render the same as before.
# JEKYLL_CONFIG can point at an alternate config (e.g. to hold back a draft post).
rm -rf _site
TZ=UTC JEKYLL_ENV=production bundle exec jekyll build --config "${JEKYLL_CONFIG:-_config.yml}"

CLOUDFLARE_API_TOKEN="$TOKEN" exec npx wrangler deploy "$@"
