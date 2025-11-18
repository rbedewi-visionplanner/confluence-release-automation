# Confluence Release Automation - Implementation Guide

## Project Overview

This project provides a fully automated release deployment system using n8n that monitors Confluence release readiness pages and triggers deployments when approved.

**Use Case:** Autonomous agent that performs fully automated releases based on Confluence release readiness report approvals.

**Technology:** n8n workflow automation platform

---

## What We Built

### System Components

1. **n8n Workflow Engine** - Orchestrates the automation
2. **PostgreSQL Database** - Stores n8n workflow data and execution history
3. **Confluence Integration** - Monitors release readiness pages via REST API with Basic Auth
4. **Azure DevOps Integration** - Triggers release pipeline (Definition ID: 302) to QA9
5. **Deployment Verification** - Checks Azure DevOps API to verify deployment started
6. **Email Notifications** - Sends deployment confirmations via Gmail SMTP

### Workflow Flow

```
┌─────────────────────────────────────────────────────────────────┐
│ 1. Schedule Trigger (Every 5 minutes)                           │
└──────────────────────────┬──────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────┐
│ 2. Get Confluence Page (Release Readiness Report)               │
└──────────────────────────┬──────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────┐
│ 3. Check if Go VPC-ALL is Checked                               │
│    - Detects checkbox with task-id 10                           │
│    - Verifies status is "complete"                              │
└──────────────┬────────────────────────┬─────────────────────────┘
               │ Yes                    │ No
               ▼                        ▼
┌──────────────────────────┐    ┌─────────────────────┐
│ 4. Parse Release Info    │    │ Wait for next cycle │
│    - Version             │    └─────────────────────┘
│    - Environment         │
│    - Applications        │
│    - Approver            │
└──────────┬───────────────┘
           │
           ▼
┌─────────────────────────────────────────────────────────────────┐
│ 5. Validate Release Data                                        │
└──────────────┬────────────────────────┬─────────────────────────┘
               │ Valid                  │ Invalid
               ▼                        ▼
┌──────────────────────────┐    ┌─────────────────────┐
│ 6. Trigger Deployment    │    │ Log Error           │
│    - Azure DevOps API    │    │                     │
│    - Def ID: 302 → QA9   │    │                     │
└──────────┬───────────────┘    └─────────────────────┘
           │
           ▼
┌─────────────────────────────────────────────────────────────────┐
│ 7. Verify Deployment Started (Check Azure DevOps status)        │
└──────────────────────────┬──────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────┐
│ 8. Send Email Notification (Deployment details + Azure link)    │
└─────────────────────────────────────────────────────────────────┘
```

---

## Quick Setup Guide

### Prerequisites

- Docker Desktop installed and running
- Confluence Cloud account with admin access
- Gmail account for email notifications (with app password)

### Installation Steps

#### 1. Clone/Setup Project Structure

```bash
cd "c:\Visionplanner\Hackathon\SENTINEL DEPLOY"
```

Project contains:
- `confluence-release-automation.json` - n8n workflow
- `docker-compose.yml` - Container orchestration
- `.env.example` - Configuration template
- `scripts/deploy.sh` - Deployment script
- `README.md` - Full documentation
- `STEP-BY-STEP-TUTORIAL.md` - Detailed walkthrough

#### 2. Configure Environment

```bash
# Copy environment template
cp .env.example .env

# Generate encryption key
openssl rand -base64 32

# Edit .env file with your settings
```

**Key Configuration Values:**

```env
# n8n Authentication
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=hackathon2025
N8N_ENCRYPTION_KEY=<generated-key>

# Database
POSTGRES_PASSWORD=hackathon_db_2025

# Confluence
CONFLUENCE_BASE_URL=https://visionplanner.atlassian.net/wiki
CONFLUENCE_SPACE_KEY=VPC
CONFLUENCE_PAGE_ID=5129830401

# Slack (optional)
SLACK_RELEASE_CHANNEL=#releases
```

#### 3. Start n8n

```bash
# Start containers
docker-compose up -d

# Verify containers are running
docker-compose ps

# Check logs
docker-compose logs -f n8n
```

Access n8n at: **http://localhost:5678**

#### 4. Configure Confluence OAuth2

**Create Atlassian OAuth App:**

1. Go to: https://developer.atlassian.com/console/myapps/
2. Create → OAuth 2.0 integration
3. Name: "n8n Release Automation"
4. Add Confluence API permissions:
   - `read:confluence-content.all`
   - `write:confluence-content`
   - `read:confluence-space.summary`
5. Set callback URL: `http://localhost:5678/rest/oauth2-credential/callback`
6. Save Client ID and Client Secret

**Example Credentials:**
- Client ID: `<your-atlassian-client-id>`
- Client Secret: `<your-atlassian-client-secret>`

#### 5. Import Workflow into n8n

1. Open http://localhost:5678
2. Login (admin / hackathon2025)
3. Workflows → Add Workflow → Import from File
4. Select: `confluence-release-automation.json`
5. Save

#### 6. Configure Credentials in n8n

**Confluence OAuth2:**
1. Click "Get Release Readiness Report" node
2. Create new credential → Confluence OAuth2 API
3. Fill in:
   - Authorization URL: `https://auth.atlassian.com/authorize`
   - Access Token URL: `https://auth.atlassian.com/oauth/token`
   - Client ID: `<your-client-id>`
   - Client Secret: `<your-client-secret>`
   - Scope: `read:confluence-content.all write:confluence-content offline_access`
   - Auth URI Query Parameters: `audience=api.atlassian.com&prompt=consent`
4. Connect account → Authorize
5. Save

**Slack (Optional):**
1. Create Slack app at https://api.slack.com/apps
2. Add bot scopes: `chat:write`, `channels:read`
3. Install to workspace
4. Copy Bot User OAuth Token
5. In n8n, configure Slack credential with token

---

## Confluence Page Format

### Release Readiness Page Template

Your Confluence page should follow this format:

```
Release Version: 2.5.0
Environment: production
Applications: api-service, web-app, worker-service
Approved by: John Doe
Approval Date: 2025-11-18

Status: APPROVED
```

**Key Fields:**
- **Release Version:** Version number to deploy
- **Environment:** Target environment (production, staging, dev)
- **Applications:** Comma-separated list of apps to deploy
- **Approved by:** Name of approver
- **Approval Date:** Date of approval
- **Status:** PENDING → APPROVED → DEPLOYED

**Alternative Approval Method:**
Add label `release-approved` to the page instead of changing status text.

### Getting Page ID

From Confluence URL:
```
https://visionplanner.atlassian.net/wiki/spaces/VPC/pages/5129830401/Page+Title
                                                                  └─────────┘
                                                                   Page ID
```

---

## Workflow Configuration

### Key Nodes and Settings

1. **Schedule Trigger**
   - Interval: Every 5 minutes (adjustable for testing: 1 minute)
   - Runs continuously when workflow is active

2. **Get Release Readiness Report**
   - Uses Confluence OAuth2 API
   - Fetches page by ID: `$env.CONFLUENCE_PAGE_ID`
   - Retrieves full page content and metadata

3. **Check if Approved**
   - Condition 1: Page body contains "APPROVED"
   - Condition 2: Page has label "release-approved"
   - Logic: OR (either condition triggers approval)

4. **Parse Release Information**
   - Extracts data using regex patterns
   - Fields: version, environment, applications, approver, date
   - Outputs structured JSON for deployment

5. **Validate Release Data**
   - Ensures required fields are present
   - Checks version and environment are not empty
   - Prevents deployment with incomplete data

6. **Trigger Deployment** (Two options)
   - **Option A:** HTTP API call to deployment service
   - **Option B:** Execute local deployment script
   - Can use both simultaneously for redundancy

7. **Update Confluence**
   - On success: Adds "- DEPLOYED" to title, updates content
   - On failure: Adds error message with warning macro
   - Maintains audit trail

8. **Notify Slack**
   - Success: Green message with deployment details
   - Failure: Red message with error information
   - Includes link back to Confluence page

---

## Deployment Script

### Location
`scripts/deploy.sh`

### Customization Points

**Environment Configuration:**
```bash
case "${ENVIRONMENT}" in
    "production"|"prod")
        DEPLOY_SERVER="prod-server.example.com"
        DEPLOY_PATH="/opt/production"
        HEALTH_CHECK_URL="https://api.prod.example.com/health"
        ;;
    "staging"|"stage")
        DEPLOY_SERVER="stage-server.example.com"
        DEPLOY_PATH="/opt/staging"
        HEALTH_CHECK_URL="https://api.stage.example.com/health"
        ;;
esac
```

**Artifact Download:**
```bash
ARTIFACT_URL="https://artifacts.example.com/releases/${RELEASE_VERSION}"
curl -f -L -o "${ARTIFACT_FILE}" "${ARTIFACT_URL}"
```

**Service Management:**
```bash
# Systemd
systemctl stop app-service
systemctl start app-service

# Docker
docker-compose down
docker-compose up -d

# Kubernetes
kubectl rollout restart deployment/app-name
```

**Health Checks:**
```bash
curl -f -s "${HEALTH_CHECK_URL}" | jq -e '.status == "healthy"'
```

### Features

- ✅ Pre-deployment validation
- ✅ Automatic backup before deployment
- ✅ Health checks with retries
- ✅ Auto-rollback on failure
- ✅ Detailed logging
- ✅ Deployment reports (JSON)
- ✅ Cleanup of old releases

---

## Testing the System

### 1. Create Test Release Page

In Confluence, create a page with:
```
Release Version: 1.0.0-test
Environment: staging
Applications: test-app
Approved by: Your Name
Approval Date: 2025-11-18

Status: PENDING
```

### 2. Manual Test in n8n

1. Open workflow in n8n
2. Click "Execute Workflow" button
3. Watch execution flow
4. Check each node output
5. Verify no errors (red nodes)

### 3. Approve Release

Edit Confluence page:
```
Status: APPROVED
```

### 4. Monitor Execution

1. n8n Executions tab → View latest run
2. Confluence → Verify page updated to "DEPLOYED"
3. Slack → Check for success notification
4. Logs → `scripts/logs/` folder for deployment details

### 5. Test Failure Scenario

Create page with missing required field:
```
Release Version: 
Environment: staging

Status: APPROVED
```

Should fail validation and log error.

---

## Production Deployment

### Security Checklist

- [ ] Change default passwords in `.env`
- [ ] Use strong encryption key (32+ characters)
- [ ] Rotate Confluence OAuth credentials
- [ ] Use HTTPS with SSL/TLS (reverse proxy)
- [ ] Enable firewall rules
- [ ] Restrict network access (VPN/IP allowlist)
- [ ] Enable audit logging
- [ ] Set up automated backups
- [ ] Use secrets manager for credentials
- [ ] Implement rate limiting

### Backup Strategy

```bash
# Backup PostgreSQL database
docker exec n8n-postgres pg_dump -U n8n n8n > backup-$(date +%Y%m%d).sql

# Backup n8n data volume
docker run --rm -v sentineldeploy_n8n_data:/data -v $(pwd):/backup alpine tar czf /backup/n8n-data-backup.tar.gz /data

# Backup configuration
cp .env .env.backup
```

### Monitoring

**Key Metrics to Monitor:**
- Workflow execution success rate
- Deployment frequency
- Average deployment time
- Error frequency and types
- Confluence API rate limits
- Container resource usage

**Tools:**
- n8n built-in execution logs
- Docker logs: `docker-compose logs -f`
- Custom monitoring endpoints
- Slack notifications for failures

---

## Troubleshooting

### Common Issues

**1. Docker containers not starting**
```bash
# Check logs
docker-compose logs

# Restart containers
docker-compose down
docker-compose up -d
```

**2. Confluence authentication fails**
- Verify Client ID and Secret are correct
- Check OAuth callback URL matches: `http://localhost:5678/rest/oauth2-credential/callback`
- Ensure required scopes are granted
- Re-authorize the connection

**3. Workflow doesn't detect approval**
- Verify page format matches expected structure
- Check "APPROVED" is spelled correctly (case-sensitive)
- Ensure page ID is correct in `.env`
- Test "Check if Approved" node conditions

**4. Deployment script fails**
- Check script has execution permissions
- Verify server is accessible
- Review logs in `scripts/logs/`
- Test script manually: `bash scripts/deploy.sh version environment`

**5. Environment variables not loaded**
```bash
# Restart n8n after .env changes
docker-compose restart n8n

# Verify in n8n: Settings → Environment Variables
```

### Debug Mode

**Enable verbose logging in workflow:**
1. Click any node
2. Settings → "Always Output Data" ✓
3. Execute workflow
4. View detailed JSON output

**Check execution history:**
1. n8n → Executions tab
2. Click on specific execution
3. View each node's input/output
4. Check error messages

---

## Architecture Decisions

### Why n8n?

- **Visual workflow builder** - Easy to understand and modify
- **Self-hosted** - Full control over data and execution
- **Extensive integrations** - Confluence, Slack, HTTP, Scripts
- **Built-in scheduling** - No need for external cron jobs
- **Error handling** - Automatic retry and failure paths
- **Audit trail** - Complete execution history

### Why Docker?

- **Easy setup** - One command to start everything
- **Consistent environment** - Works same on all machines
- **Isolation** - Doesn't conflict with other software
- **Portability** - Move to any server easily
- **PostgreSQL included** - Persistent storage out of the box

### Why Confluence?

- **Central documentation** - Already used for release planning
- **Approval tracking** - Built-in audit trail
- **Familiar interface** - No training required
- **Rich content** - Support for tables, attachments, comments
- **API access** - Easy automation integration

---

## Extension Ideas

### 1. Multi-Environment Deployments
Deploy to dev → staging → production sequentially with approval gates.

### 2. Rollback Automation
Add workflow to detect deployment failures and auto-rollback.

### 3. Integration with CI/CD
Trigger builds in Jenkins/GitHub Actions before deployment.

### 4. Advanced Notifications
- Email notifications
- Microsoft Teams integration
- PagerDuty alerts for failures
- Custom webhooks

### 5. Metrics & Dashboards
- Deployment frequency charts
- Success/failure rates
- Average deployment time
- DORA metrics (Lead Time, MTTR, etc.)

### 6. Change Management Integration
- Create ServiceNow change requests
- Update Jira tickets
- Log to compliance database

### 7. Blue-Green Deployments
Add logic to deploy to secondary environment first, then switch traffic.

### 8. Canary Releases
Deploy to subset of servers, monitor metrics, then full rollout.

---

## Project Files Reference

### Core Files

- **`confluence-release-automation.json`** - Main n8n workflow definition
- **`docker-compose.yml`** - Container orchestration configuration
- **`.env`** - Environment variables and secrets (not committed)
- **`.env.example`** - Template for environment configuration

### Scripts

- **`scripts/deploy.sh`** - Main deployment script
- **`scripts/README.md`** - Script documentation
- **`scripts/logs/`** - Deployment logs (auto-created)
- **`scripts/artifacts/`** - Downloaded release artifacts (auto-created)

### Documentation

- **`README.md`** - Complete setup and configuration guide
- **`STEP-BY-STEP-TUTORIAL.md`** - Detailed walkthrough for beginners
- **`QUICKSTART.md`** - 5-minute getting started guide
- **`confluence-template.md`** - Template for release readiness pages

### Docker Volumes

- **`n8n_data/`** - n8n workflows and credentials (persisted)
- **`postgres_data/`** - PostgreSQL database (persisted)

---

## Team Collaboration

### For Developers

**Adding new deployment steps:**
1. Edit `scripts/deploy.sh`
2. Add your custom logic
3. Test locally: `bash scripts/deploy.sh version env`
4. Commit changes

**Modifying approval logic:**
1. Open workflow in n8n
2. Edit "Check if Approved" node
3. Adjust conditions
4. Test with sample page
5. Export workflow: Workflow → Download

### For Release Managers

**Creating release:**
1. Create Confluence page using template
2. Fill in release details
3. Set Status: PENDING
4. Review and validate
5. Change Status: APPROVED
6. Monitor Slack for notifications

**Checking deployment status:**
1. Open Confluence page (auto-updated)
2. Check Slack channel for notifications
3. Review logs in `scripts/logs/`
4. View n8n executions: http://localhost:5678

### For DevOps

**Monitoring the system:**
```bash
# Check container health
docker-compose ps

# View n8n logs
docker-compose logs -f n8n

# Check database
docker exec -it n8n-postgres psql -U n8n -c "SELECT * FROM execution_entity ORDER BY id DESC LIMIT 10;"

# Backup everything
./backup.sh
```

**Updating the system:**
```bash
# Pull latest n8n version
docker-compose pull

# Restart with new version
docker-compose up -d

# Verify
docker-compose logs n8n
```

---

## Success Metrics

### Key Performance Indicators

- **Deployment Frequency:** How often releases are deployed
- **Lead Time:** Time from approval to production
- **Success Rate:** % of successful deployments
- **MTTR (Mean Time To Recovery):** Time to fix failed deployments
- **Manual Effort Reduction:** Hours saved vs manual process

### Expected Improvements

- ⚡ **90% faster deployments** - Automated vs manual
- 📉 **50% fewer errors** - Standardized process
- 🕐 **24/7 availability** - Deploy anytime
- 📊 **100% audit trail** - Complete history in Confluence
- 👥 **Less coordination needed** - Self-service releases

---

## License & Credits

**License:** MIT

**Created for:** Visionplanner Hackathon 2025-11-18

**Technology Stack:**
- n8n (https://n8n.io)
- Docker & Docker Compose
- PostgreSQL
- Confluence Cloud API
- Slack API
- Bash scripting

---

## Future Prompt Template

Use this prompt to recreate or extend the system:

```
Create an n8n workflow that automates release deployments based on Confluence approval:

Environment:
- n8n running in Docker with PostgreSQL
- Confluence Cloud at: visionplanner.atlassian.net
- Space: VPC
- Page ID: 5129830401

Credentials:
- Confluence OAuth2 Client ID: z8p18lmgRrMqxjImqBvv5EeyChJjxMUW
- n8n URL: http://localhost:5678

Requirements:
1. Monitor Confluence page every 5 minutes
2. Detect approval when Status = "APPROVED" or label = "release-approved"
3. Parse release info: version, environment, applications, approver
4. Execute deployment via script or API
5. Update Confluence page with deployment status
6. Send Slack notification
7. Handle errors gracefully with rollback

The workflow should include:
- Schedule trigger
- Confluence API integration
- Conditional logic for approval
- Data parsing and validation
- Deployment execution
- Status updates
- Error handling
- Notifications

Provide complete docker-compose.yml, .env configuration, n8n workflow JSON, and deployment script.
```

---

## Quick Reference Commands

```bash
# Start system
docker-compose up -d

# Stop system
docker-compose down

# Restart n8n
docker-compose restart n8n

# View logs
docker-compose logs -f n8n

# Check status
docker-compose ps

# Access n8n
http://localhost:5678 (admin / hackathon2025)

# Backup database
docker exec n8n-postgres pg_dump -U n8n n8n > backup.sql

# Test deployment script
bash scripts/deploy.sh 1.0.0 staging

# Update environment
vi .env
docker-compose restart n8n
```

---

**Documentation Version:** 1.0  
**Last Updated:** 2025-11-18  
**Status:** Production Ready ✅
