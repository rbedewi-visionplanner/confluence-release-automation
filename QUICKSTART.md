# Quick Start Guide

## Get Started in 5 Minutes

### 1. Clone and Configure
```bash
cd "c:\Visionplanner\Hackathon\SENTINEL DEPLOY"
cp .env.example .env
# Edit .env with your configuration
```

### 2. Generate Encryption Key
```bash
# On Linux/Mac
openssl rand -base64 32

# On Windows (PowerShell)
[Convert]::ToBase64String((1..32 | ForEach-Object { Get-Random -Minimum 0 -Maximum 256 }))
```
Copy the output to `N8N_ENCRYPTION_KEY` in `.env`

### 3. Start n8n
```bash
docker-compose up -d
```

### 4. Access n8n
Open browser: http://localhost:5678
- Username: admin (or as configured in .env)
- Password: change_me_to_secure_password (or as configured in .env)

### 5. Import Workflow
1. In n8n, click "Workflows" → "Import from File"
2. Select `confluence-release-automation.json`
3. Workflow is now ready to configure

### 6. Configure Credentials
See the main README.md for detailed credential setup.

### 7. Activate Workflow
Click the "Active" toggle in the top-right corner.

## Testing

1. Create a test Confluence page with:
```
Release Version: 1.0.0-test
Environment: staging
Applications: test-app
Approved by: Your Name
Approval Date: 2025-11-18

Status: APPROVED
```

2. Wait 5 minutes (or manually execute the workflow)
3. Check Slack for notifications
4. Verify deployment occurred

## Troubleshooting

### n8n won't start
```bash
docker-compose logs n8n
```

### Database issues
```bash
docker-compose down -v
docker-compose up -d
```

### View logs
```bash
docker-compose logs -f n8n
```

## Next Steps

- Customize the deployment script in `scripts/deploy.sh`
- Adjust approval criteria in the workflow
- Add your actual deployment endpoints
- Configure production credentials
- Set up proper SSL/TLS for production use

Good luck with your hackathon! 🚀
