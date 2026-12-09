# petrokem.com.ly

Website source. `main` = live.

Flow: push to `main` → cPanel cron (`deploy/cron-autodeploy.sh`, every 5 min) pulls and runs `.cpanel.yml` → files rsync into `/home/petrokem/public_html/`.

- Secrets stay on the server only (see `.gitignore`).
- Deploy history: `/home/petrokem/deploy.log` on the server.
