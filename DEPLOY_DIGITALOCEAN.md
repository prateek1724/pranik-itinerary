# DigitalOcean Deployment Guide

Complete guide to deploy the wedding itinerary website on DigitalOcean with Nginx and Git.

---

## Prerequisites

- DigitalOcean account
- SSH access to your droplet
- Domain name (optional, but recommended)
- Git installed locally

---

## Part 1: DigitalOcean Droplet Setup

### Step 1: Create Droplet

1. Log in to DigitalOcean
2. Click **Create** → **Droplets**
3. Choose configuration:
   - **Image**: Ubuntu 22.04 LTS (recommended)
   - **Plan**: Basic ($6/month is sufficient)
   - **CPU**: Regular Intel (Shared CPU)
   - **Datacenter**: Choose closest to your guests
   - **Authentication**: SSH Key (recommended) or Password
4. Click **Create Droplet**
5. Note your droplet's IP address

### Step 2: Initial Server Setup

SSH into your droplet:

```bash
ssh root@your_droplet_ip
```

Update system:

```bash
apt update && apt upgrade -y
```

Create non-root user (recommended):

```bash
adduser deploy
usermod -aG sudo deploy
su - deploy
```

---

## Part 2: Install Required Software

### Install Nginx

```bash
sudo apt install nginx -y
sudo systemctl start nginx
sudo systemctl enable nginx
```

Verify Nginx is running:

```bash
sudo systemctl status nginx
```

Test in browser: `http://your_droplet_ip` (you should see Nginx welcome page)

### Install Git

```bash
sudo apt install git -y
git --version
```

### Install Certbot (for SSL)

```bash
sudo apt install certbot python3-certbot-nginx -y
```

---

## Part 3: Setup Git Repository

### Option A: Using GitHub (Recommended)

**On your local machine:**

```bash
cd /Users/pshreyan/Documents/coding/wedding-itinerary

# Initialize git
git init
git add .
git commit -m "Initial commit"

# Create repository on GitHub, then:
git remote add origin https://github.com/yourusername/wedding-itinerary.git
git branch -M main
git push -u origin main
```

**On your droplet:**

```bash
# Create web directory
sudo mkdir -p /var/www/wedding-itinerary
sudo chown -R $USER:$USER /var/www/wedding-itinerary

# Clone repository
cd /var/www
git clone https://github.com/yourusername/wedding-itinerary.git
```

### Option B: Direct Git on Server

**On your droplet (as root or with sudo):**

```bash
# Create bare repository
mkdir -p /var/repos/wedding-itinerary.git
cd /var/repos/wedding-itinerary.git
git init --bare

# Create post-receive hook for auto-deployment
cat > hooks/post-receive << 'EOF'
#!/bin/bash
TARGET="/var/www/wedding-itinerary"
GIT_DIR="/var/repos/wedding-itinerary.git"
BRANCH="main"

while read oldrev newrev ref
do
    if [[ $ref = refs/heads/$BRANCH ]]; then
        echo "Deploying ${BRANCH} branch to production..."
        git --work-tree=$TARGET --git-dir=$GIT_DIR checkout -f
        echo "Deployment complete!"
    fi
done
EOF

chmod +x hooks/post-receive

# Create target directory
mkdir -p /var/www/wedding-itinerary
```

**On your local machine:**

```bash
cd /Users/pshreyan/Documents/coding/wedding-itinerary

git init
git add .
git commit -m "Initial commit"
git remote add production deploy@your_droplet_ip:/var/repos/wedding-itinerary.git
git push production main
```

---

## Part 4: Configure Nginx

### Create Nginx configuration

```bash
# On your droplet
sudo nano /etc/nginx/sites-available/wedding-itinerary
```

Copy the contents from `nginx.conf` file in your repository, then update:
- Replace `yourdomain.com` with your actual domain
- Or use IP address for testing

**For IP-only access (testing):**

```nginx
server {
    listen 80;
    listen [::]:80;
    
    server_name your_droplet_ip;
    
    root /var/www/wedding-itinerary;
    index index.html;
    
    location / {
        try_files $uri $uri/ =404;
    }
    
    location ~* \.(jpg|jpeg|png|gif|ico|css|js)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
```

### Enable the site

```bash
# Create symlink
sudo ln -s /etc/nginx/sites-available/wedding-itinerary /etc/nginx/sites-enabled/

# Remove default site (optional)
sudo rm /etc/nginx/sites-enabled/default

# Test configuration
sudo nginx -t

# Reload Nginx
sudo systemctl reload nginx
```

### Test your site

Visit `http://your_droplet_ip` in your browser

---

## Part 5: Configure Domain (Optional)

### Add DNS Records

At your domain registrar (Namecheap, GoDaddy, etc.):

```
Type: A
Name: @
Value: your_droplet_ip
TTL: 3600

Type: A
Name: www
Value: your_droplet_ip
TTL: 3600
```

### Wait for DNS Propagation

```bash
# Check DNS propagation
dig yourdomain.com
nslookup yourdomain.com
```

---

## Part 6: Setup SSL Certificate (HTTPS)

### Using Let's Encrypt (Free)

```bash
# Update Nginx config with your domain first
sudo nano /etc/nginx/sites-available/wedding-itinerary
# Change server_name to: yourdomain.com www.yourdomain.com

# Test Nginx config
sudo nginx -t

# Reload Nginx
sudo systemctl reload nginx

# Obtain SSL certificate
sudo certbot --nginx -d yourdomain.com -d www.yourdomain.com

# Follow prompts:
# - Enter email address
# - Agree to terms
# - Choose: 2 (Redirect HTTP to HTTPS)
```

### Test SSL

Visit `https://yourdomain.com` - should work with padlock icon

### Auto-renewal

Certbot sets up auto-renewal. Test it:

```bash
sudo certbot renew --dry-run
```

---

## Part 7: Deployment Workflow

### Using the Deploy Script

**1. Update deploy.sh with your details:**

```bash
# Edit locally
nano deploy.sh

# Update these values:
DROPLET_IP="your.droplet.ip"
DROPLET_USER="deploy"
DROPLET_PATH="/var/www/wedding-itinerary"
```

**2. Make it executable:**

```bash
chmod +x deploy.sh
```

**3. Deploy:**

```bash
./deploy.sh
```

### Manual Deployment

**If using GitHub:**

```bash
# On your local machine
git add .
git commit -m "Update website"
git push origin main

# On your droplet
cd /var/www/wedding-itinerary
git pull origin main
sudo systemctl reload nginx
```

**If using direct Git:**

```bash
# On your local machine
git add .
git commit -m "Update website"
git push production main
# Automatically deploys via post-receive hook!
```

---

## Part 8: Security Hardening

### Setup Firewall (UFW)

```bash
# Enable UFW
sudo ufw allow OpenSSH
sudo ufw allow 'Nginx Full'
sudo ufw enable
sudo ufw status
```

### Disable Root Login

```bash
sudo nano /etc/ssh/sshd_config

# Change:
PermitRootLogin no
PasswordAuthentication no  # if using SSH keys

# Restart SSH
sudo systemctl restart sshd
```

### Install Fail2Ban

```bash
sudo apt install fail2ban -y
sudo systemctl start fail2ban
sudo systemctl enable fail2ban
```

---

## Part 9: Monitoring & Maintenance

### Check Nginx Logs

```bash
# Access logs
sudo tail -f /var/log/nginx/wedding-itinerary-access.log

# Error logs
sudo tail -f /var/log/nginx/wedding-itinerary-error.log
```

### Monitor Server Resources

```bash
# Disk usage
df -h

# Memory usage
free -m

# CPU usage
top
```

### Update System

```bash
# Regular updates (monthly)
sudo apt update && sudo apt upgrade -y
sudo systemctl restart nginx
```

---

## Troubleshooting

### Website Not Loading

```bash
# Check Nginx status
sudo systemctl status nginx

# Test Nginx config
sudo nginx -t

# Check file permissions
ls -la /var/www/wedding-itinerary

# Check firewall
sudo ufw status
```

### SSL Certificate Issues

```bash
# Check certificate status
sudo certbot certificates

# Renew manually
sudo certbot renew

# Check Nginx SSL config
sudo nginx -t
```

### Git Issues

```bash
# Check remote
git remote -v

# Check branch
git branch

# Force pull
git fetch --all
git reset --hard origin/main
```

---

## Cost Breakdown

| Item | Cost | Notes |
|------|------|-------|
| DigitalOcean Droplet | $6/month | Basic plan sufficient |
| Domain Name | $10-15/year | One-time annual |
| SSL Certificate | FREE | Let's Encrypt |
| **Total** | **~$7/month** | Or $84/year |

---

## Quick Command Reference

```bash
# Deploy
./deploy.sh

# Check Nginx
sudo systemctl status nginx
sudo nginx -t

# View logs
sudo tail -f /var/log/nginx/wedding-itinerary-access.log

# Reload Nginx
sudo systemctl reload nginx

# Renew SSL
sudo certbot renew

# Check server resources
htop
df -h
```

---

## Next Steps

1. ✅ Deploy your website
2. ✅ Configure domain
3. ✅ Setup SSL
4. ✅ Test from mobile
5. ✅ Generate QR code locally:
   ```bash
   # Install dependencies first (locally)
   pip3 install qrcode[pil]
   
   # Generate QR (from another directory with the script)
   python3 -c "import qrcode; qr = qrcode.QRCode(); qr.add_data('https://yourdomain.com'); qr.make(); img = qr.make_image(fill_color='#667eea', back_color='white'); img.save('wedding_qr.png')"
   ```

---

**Your website is now live and production-ready! 🚀**

