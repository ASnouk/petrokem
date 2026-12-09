# petrokem.com.ly

Website source. `main` = live.

Flow: push to `main` → cPanel cron (every 5 min) runs `deploy/cron-autodeploy.sh` from `~/petrokem-site` → pulls and rsyncs into `/home/petrokem/public_html/` when there is a new commit.

- Secrets stay on the server only (see `.gitignore`).
- Deploy history: `/home/petrokem/deploy.log` on the server.
