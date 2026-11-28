# Self-Healing Nginx Web Server

An automated local web server infrastructure built on Ubuntu (WSL2) that hosts a static status dashboard behind Nginx and uses a Bash watchdog script scheduled via Cron to detect outages and automatically restart the service within 60 seconds.

## Architecture & How It Works

1. **Web Server (`Nginx`):** Serves a custom HTML/CSS status dashboard from `/var/www/healing-app` on port `8085`.
2. **Watchdog Script (`scripts/watchdog.sh`):** Checks whether the `nginx` systemd service is active (`systemctl is-active --quiet nginx`). If stopped or crashed, it automatically triggers a restart and logs a timestamped event to `/var/log/watchdog.log`.
3. **Automation (`Cron`):** Executes `watchdog.sh` every 1 minute (`* * * * *`) for continuous self-healing without manual intervention.

## Project Structure

```text
self-healing-server/
├── nginx/
│   └── healing-app.conf    # Nginx server block listening on port 8085
├── scripts/
│   └── watchdog.sh         # Bash health-check and auto-restart script
├── website/
│   └── index.html          # Dark-mode server status dashboard
└── README.md
