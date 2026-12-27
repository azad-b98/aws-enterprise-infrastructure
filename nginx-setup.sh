#!/bin/bash
set -euxo pipefail

exec > >(tee /var/log/nginx-bootstrap.log) 2>&1

export DEBIAN_FRONTEND=noninteractive

# Install Nginx
apt-get update
apt-get install -y nginx

# Create website
cat > /var/www/html/index.html <<'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>AWS Enterprise Infrastructure</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #0f172a;
            color: white;
            text-align: center;
            padding: 80px 20px;
        }
        h1 { color: #38bdf8; }
        p { font-size: 18px; }
    </style>
</head>
<body>
    <h1>AWS Enterprise Infrastructure</h1>
    <h2>Automated with Terraform</h2>
    <p>Ubuntu 24.04 | Nginx | AWS EC2</p>
    <p>Cloud Infrastructure Engineering Project</p>
</body>
</html>
HTML

# Validate and start Nginx
nginx -t
systemctl enable --now nginx
systemctl restart nginx