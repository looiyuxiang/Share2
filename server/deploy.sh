#!/usr/bin/env bash
# Puts build/web and the server online. Needs tool/build_web.sh first, and
# either `npx wrangler login` or CLOUDFLARE_API_TOKEN and CLOUDFLARE_ACCOUNT_ID.
# The first time it also makes the database.
set -euo pipefail
cd "$(dirname "$0")"
name=share2-money

find_db() {
  npx wrangler d1 list --json | node -e '
    let s = ""; process.stdin.on("data", (d) => (s += d)).on("end", () =>
      console.log(JSON.parse(s).find((d) => d.name === process.argv[1])?.uuid ?? ""))' "$name"
}
id=$(find_db)
if [ -z "$id" ]; then
  npx wrangler d1 create "$name" --location apac
  id=$(find_db)
fi
[ -n "$id" ] || { echo "No database"; exit 1; }

sed "s/\"database_name\"/\"database_id\": \"$id\", \"database_name\"/" wrangler.jsonc > wrangler.deploy.jsonc
# Tables first, then the code that uses them. So a migration must also work
# with the code already online.
npx wrangler d1 migrations apply DB --remote -c wrangler.deploy.jsonc
npx wrangler deploy -c wrangler.deploy.jsonc
