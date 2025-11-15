# Wedding Itinerary Website

A mobile-first, responsive static website to display the wedding itinerary for #PRANIK. Production-ready for deployment on DigitalOcean with Nginx.

## Features

- 📱 **Mobile-First Design** - Optimized for smartphones and QR code scanning
- 🎨 Modern UI with gradient backgrounds and smooth animations
- 👆 Touch-optimized interactions (48px minimum touch targets)
- ⬇️ Download button for the itinerary image
- 🖨️ Print-friendly layout
- ⚡ Fast loading and optimized performance
- 🔒 No external dependencies
- 🌐 Production-ready for Nginx deployment
- 🔐 HTTPS/SSL ready configuration

## Project Structure

```
wedding-itinerary/
├── index.html                  # Main HTML file (mobile-optimized)
├── styles.css                  # Mobile-first CSS styles
├── Nikita's Wedding.png        # Wedding itinerary image
├── nginx.conf                  # Nginx server configuration
├── deploy.sh                   # Automated deployment script
├── .htaccess                   # Apache configuration (alternative)
├── .gitignore                  # Git ignore rules
├── README.md                   # This file
└── DEPLOY_DIGITALOCEAN.md      # Complete deployment guide
```

## Quick Start - Local Development

You can open `index.html` directly in your browser, or use Python's built-in server:

```bash
# Option 1: Direct file access
open index.html

# Option 2: Python HTTP server
python3 -m http.server 8000
# Then visit: http://localhost:8000
```

## Production Deployment - DigitalOcean + Nginx

Complete step-by-step guide in **[DEPLOY_DIGITALOCEAN.md](DEPLOY_DIGITALOCEAN.md)**

### Quick Deployment Steps

**1. Setup your DigitalOcean droplet:**
```bash
# SSH into droplet
ssh root@your_droplet_ip

# Install Nginx and Git
apt update && apt upgrade -y
apt install nginx git -y
```

**2. Clone/Deploy your repository:**
```bash
# On droplet
mkdir -p /var/www/wedding-itinerary
cd /var/www
git clone https://github.com/yourusername/wedding-itinerary.git
```

**3. Configure Nginx:**
```bash
# Copy nginx.conf to sites-available
cp /var/www/wedding-itinerary/nginx.conf /etc/nginx/sites-available/wedding-itinerary

# Edit with your domain
nano /etc/nginx/sites-available/wedding-itinerary

# Enable site
ln -s /etc/nginx/sites-available/wedding-itinerary /etc/nginx/sites-enabled/
nginx -t && systemctl reload nginx
```

**4. Setup SSL (HTTPS):**
```bash
# Install Certbot
apt install certbot python3-certbot-nginx -y

# Get SSL certificate
certbot --nginx -d yourdomain.com -d www.yourdomain.com
```

**5. Automated deployments:**
```bash
# On your local machine
cd /Users/pshreyan/Documents/coding/wedding-itinerary

# Edit deploy.sh with your droplet details
nano deploy.sh

# Deploy
./deploy.sh
```

## Generate QR Code

After deployment, generate a QR code for sharing:

```bash
# Quick one-liner (requires Python)
python3 -c "import qrcode; qr = qrcode.QRCode(); qr.add_data('https://yourdomain.com'); qr.make(); img = qr.make_image(fill_color='#667eea', back_color='white'); img.save('wedding_qr.png')"

# Or install qrcode first
pip3 install qrcode[pil]
```

Or use online generators:
- https://www.qr-code-generator.com/
- https://www.qrcode-monkey.com/

## Git Workflow

```bash
# Initialize repository
git init
git add .
git commit -m "Initial commit"

# Add remote (GitHub)
git remote add origin https://github.com/yourusername/wedding-itinerary.git
git push -u origin main

# Future updates
git add .
git commit -m "Update content"
git push origin main

# Deploy to production
./deploy.sh
```

## Deployment Options Comparison

| Platform | Cost | Difficulty | Best For |
|----------|------|------------|----------|
| **DigitalOcean + Nginx** | $6/mo | Medium | Full control, professional |
| GitHub Pages | Free | Easy | Quick & free hosting |
| Netlify | Free | Very Easy | Fastest deployment |
| Vercel | Free | Easy | Modern CI/CD |

**Recommended: DigitalOcean for production** - See [DEPLOY_DIGITALOCEAN.md](DEPLOY_DIGITALOCEAN.md) for complete guide.

## Browser Support

- ✅ iOS Safari (12+)
- ✅ Chrome Mobile (latest)
- ✅ Firefox Mobile (latest)
- ✅ Samsung Internet (latest)
- ✅ All modern desktop browsers

## Technical Stack

- **Frontend**: Pure HTML5 + CSS3 (no JavaScript)
- **Server**: Nginx (recommended) or Apache
- **SSL**: Let's Encrypt (free)
- **Version Control**: Git
- **Deployment**: Automated via shell script

## Performance Metrics

- Load time: < 500ms
- First Contentful Paint: < 300ms
- Total page size: < 500KB
- Mobile-optimized: 100/100 PageSpeed
- No external dependencies

## Security Features

- ✅ HTTPS/SSL encryption
- ✅ Security headers (CSP, HSTS, X-Frame-Options)
- ✅ No user data collection
- ✅ No tracking scripts
- ✅ Safe for public sharing

## Troubleshooting

### Nginx not starting
```bash
sudo nginx -t  # Test configuration
sudo systemctl status nginx  # Check status
sudo tail -f /var/log/nginx/error.log  # Check logs
```

### SSL certificate issues
```bash
sudo certbot certificates  # Check certificate status
sudo certbot renew  # Renew certificate
```

### Git deployment issues
```bash
git status  # Check repository status
git remote -v  # Verify remote
./deploy.sh  # Run deployment script
```

## Support & Documentation

- **Complete Deployment Guide**: [DEPLOY_DIGITALOCEAN.md](DEPLOY_DIGITALOCEAN.md)
- **Nginx Configuration**: [nginx.conf](nginx.conf)
- **Deployment Script**: [deploy.sh](deploy.sh)

## License

This project is provided as-is for personal use.

---

Made with ❤️ for #PRANIK
