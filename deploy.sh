#!/bin/bash
#
# Deployment script for Wedding Itinerary to DigitalOcean
# This script automates the deployment process using Git
#

set -e

# Configuration - UPDATE THESE
DROPLET_IP="your.droplet.ip.address"
DROPLET_USER="root"  # or your non-root user
DROPLET_PATH="/var/www/wedding-itinerary"
SSH_PORT="22"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "============================================================"
echo "  Wedding Itinerary - DigitalOcean Deployment"
echo "============================================================"
echo ""

# Check if git is initialized
if [ ! -d .git ]; then
    echo "${YELLOW}Git repository not initialized. Initializing...${NC}"
    git init
    git add .
    git commit -m "Initial commit"
    echo "${GREEN}✓ Git initialized${NC}"
fi

# Check for uncommitted changes
if [[ -n $(git status -s) ]]; then
    echo "${YELLOW}You have uncommitted changes. Commit them first:${NC}"
    git status -s
    echo ""
    read -p "Commit changes automatically? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        git add .
        git commit -m "Update before deployment"
        echo "${GREEN}✓ Changes committed${NC}"
    else
        echo "${RED}✗ Deployment cancelled${NC}"
        exit 1
    fi
fi

echo ""
echo "📦 Deploying to $DROPLET_IP..."
echo ""

# Test SSH connection
echo "Testing SSH connection..."
if ssh -p $SSH_PORT -o ConnectTimeout=5 $DROPLET_USER@$DROPLET_IP "echo 'Connection successful'" > /dev/null 2>&1; then
    echo "${GREEN}✓ SSH connection successful${NC}"
else
    echo "${RED}✗ Cannot connect to droplet${NC}"
    echo "  Check your SSH configuration and credentials"
    exit 1
fi

# Deploy via Git
echo ""
echo "Deploying files..."
ssh -p $SSH_PORT $DROPLET_USER@$DROPLET_IP << ENDSSH
    # Navigate to deployment directory
    cd $DROPLET_PATH || exit 1
    
    # Pull latest changes
    echo "Pulling latest changes from Git..."
    git pull origin main || git pull origin master
    
    # Set proper permissions
    echo "Setting permissions..."
    chown -R www-data:www-data $DROPLET_PATH
    chmod -R 755 $DROPLET_PATH
    chmod 644 $DROPLET_PATH/*.html
    chmod 644 $DROPLET_PATH/*.css
    chmod 644 $DROPLET_PATH/*.png
    
    # Reload Nginx
    echo "Reloading Nginx..."
    nginx -t && systemctl reload nginx
    
    echo "Deployment complete!"
ENDSSH

if [ $? -eq 0 ]; then
    echo ""
    echo "${GREEN}============================================================${NC}"
    echo "${GREEN}  ✅ Deployment Successful!${NC}"
    echo "${GREEN}============================================================${NC}"
    echo ""
    echo "Your website is live at:"
    echo "  https://yourdomain.com"
    echo ""
else
    echo ""
    echo "${RED}============================================================${NC}"
    echo "${RED}  ✗ Deployment Failed${NC}"
    echo "${RED}============================================================${NC}"
    echo ""
    echo "Check the error messages above and try again"
    exit 1
fi

