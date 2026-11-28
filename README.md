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


# 1. Create workspace and initialize Git
mkdir -p ~/self-healing-server/{website,scripts,nginx}
cd ~/self-healing-server
git init
git branch -M main

# 2. Deploy website and set permissions (assumes website/index.html is already created)
sudo mkdir -p /var/www/healing-app
sudo cp ~/self-healing-server/website/index.html /var/www/healing-app/
sudo chown -R www-data:www-data /var/www/healing-app
sudo chmod -R 755 /var/www/healing-app

# 3. Enable Nginx site and reload (assumes /etc/nginx/sites-available/healing-app is already created)
sudo ln -sf /etc/nginx/sites-available/healing-app /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx

# 4. Set permissions on watchdog script and create log file (assumes scripts/watchdog.sh is already created)
chmod +x ~/self-healing-server/scripts/watchdog.sh
sudo touch /var/log/watchdog.log
sudo chown $USER:$USER /var/log/watchdog.log

# 5. Allow passwordless Nginx start and schedule Cron job every 1 minute
echo "$USER ALL=(ALL) NOPASSWD: /bin/systemctl start nginx" | sudo tee /etc/sudoers.d/nginx-watchdog
(crontab -l 2>/dev/null | grep -v "watchdog.sh"; echo "* * * * * /bin/bash $HOME/self-healing-server/scripts/watchdog.sh") | crontab -

# 6. Copy Nginx config to repo and push to GitHub (assumes README.md is already created)
cd ~/self-healing-server
cp /etc/nginx/sites-available/healing-app nginx/healing-app.conf
git add .
git commit -m "Complete self-healing Nginx server setup with Bash watchdog and Cron"
git remote add origin https://github.com/utsavnandypro/self-healing-server.git
git push -u origin main
