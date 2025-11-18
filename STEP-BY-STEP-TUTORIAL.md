# Step-by-Step Tutorial: Confluence Release Automation

This guide will walk you through setting up the automated release system from scratch, step by step.

---

## 📋 Table of Contents

1. [Prerequisites](#step-1-prerequisites)
2. [Setup n8n](#step-2-setup-n8n)
3. [Configure Confluence](#step-3-configure-confluence)
4. [Import the Workflow](#step-4-import-the-workflow)
5. [Configure Credentials](#step-5-configure-credentials)
6. [Set Environment Variables](#step-6-set-environment-variables)
7. [Customize the Workflow](#step-7-customize-the-workflow)
8. [Setup Deployment Script](#step-8-setup-deployment-script)
9. [Create Test Release](#step-9-create-test-release)
10. [Test the Automation](#step-10-test-the-automation)
11. [Monitor and Debug](#step-11-monitor-and-debug)
12. [Go Live](#step-12-go-live)

---

## Step 1: Prerequisites

### What You Need
- [ ] Docker Desktop installed and running
- [ ] Confluence account (Cloud or Data Center)
- [ ] Slack workspace (optional, for notifications)
- [ ] Text editor (VS Code recommended)
- [ ] Terminal/Command Prompt access

### Verify Docker Installation
```bash
docker --version
docker-compose --version
```

You should see version numbers. If not, install Docker Desktop first.

---

## Step 2: Setup n8n

### 2.1 Prepare Configuration File

1. **Navigate to the project folder:**
   ```bash
   cd "c:\Visionplanner\Hackathon\SENTINEL DEPLOY"
   ```

2. **Copy the environment template:**
   ```bash
   copy .env.example .env
   ```

3. **Generate encryption key:**
   
   **Windows PowerShell:**
   ```powershell
   -join ((48..57) + (65..90) + (97..122) | Get-Random -Count 32 | ForEach-Object {[char]$_})
   ```
   
   **Git Bash/Linux:**
   ```bash
   openssl rand -base64 32
   ```

4. **Edit `.env` file:**
   
   Open `.env` in your text editor and update:
   ```env
   # Change these security settings
   N8N_BASIC_AUTH_USER=your_username
   N8N_BASIC_AUTH_PASSWORD=your_secure_password
   N8N_ENCRYPTION_KEY=paste_generated_key_here
   
   # Update database password
   POSTGRES_PASSWORD=your_secure_db_password
   ```

### 2.2 Start n8n

1. **Start the containers:**
   ```bash
   docker-compose up -d
   ```

2. **Check if containers are running:**
   ```bash
   docker-compose ps
   ```
   
   You should see both `n8n-release-automation` and `n8n-postgres` with status "Up".

3. **View logs (optional):**
   ```bash
   docker-compose logs -f n8n
   ```
   
   Press `Ctrl+C` to stop viewing logs.

4. **Access n8n:**
   
   Open your browser and go to: **http://localhost:5678**
   
   Login with the credentials you set in `.env`.

✅ **Checkpoint:** You should now see the n8n dashboard!

---

## Step 3: Configure Confluence

### 3.1 Create API Credentials

**For Confluence Cloud:**

1. **Go to Atlassian Developer Console:**
   - Visit: https://developer.atlassian.com/console/myapps/
   - Click "Create" → "OAuth 2.0 integration"

2. **Configure OAuth App:**
   - Name: "n8n Release Automation"
   - Click "Permissions" → "Add" → "Confluence API"
   - Add scopes:
     - `read:confluence-content.all`
     - `write:confluence-content`
     - `read:confluence-space.summary`

3. **Get Credentials:**
   - Click "Authorization" → "Add" → "OAuth 2.0 (3LO)"
   - Callback URL: `http://localhost:5678/rest/oauth2-credential/callback`
   - Save your **Client ID** and **Client Secret**

4. **Note your Cloud ID:**
   - Go to: https://your-domain.atlassian.net/_edge/tenant_info
   - Copy the `cloudId` value

**For Confluence Data Center:**

1. **Generate Personal Access Token:**
   - Go to Confluence → Settings → Personal Access Tokens
   - Click "Create token"
   - Name: "n8n automation"
   - Copy the token (you'll only see it once!)

### 3.2 Create Release Readiness Page

1. **Go to your Confluence space** (create one called "RELEASE" if needed)

2. **Create a new page** with this content:
   ```
   Release Version: 1.0.0-test
   Environment: staging
   Applications: test-app
   Approved by: Your Name
   Approval Date: 2025-11-18

   Status: PENDING
   ```

3. **Save the page** and note the page ID:
   - Look at the URL: `.../pages/123456789/Page+Title`
   - The number `123456789` is your page ID

4. **Note your space key:**
   - Usually visible in the URL: `.../spaces/RELEASE/...`
   - Or check Space Settings → Space details

✅ **Checkpoint:** You have a test page and noted the page ID and space key.

---

## Step 4: Import the Workflow

### 4.1 Import the JSON File

1. **In n8n dashboard:**
   - Click "Workflows" in the left menu
   - Click "Import from File" button (or "Add Workflow" → "Import from File")

2. **Select the workflow file:**
   - Browse to: `c:\Visionplanner\Hackathon\SENTINEL DEPLOY\confluence-release-automation.json`
   - Click "Import"

3. **Save the workflow:**
   - Click "Save" button in top-right
   - The workflow is now imported but not active yet

✅ **Checkpoint:** You should see the workflow with multiple connected nodes.

---

## Step 5: Configure Credentials

### 5.1 Confluence OAuth2 Credentials

1. **In the workflow, click on "Get Release Readiness Report" node**

2. **Click on "Credential to connect with" dropdown**

3. **Click "Create New Credential"**

4. **Fill in the details:**
   
   **For Confluence Cloud:**
   - **Credential Type:** Confluence OAuth2 API
   - **Authorization URL:** `https://auth.atlassian.com/authorize`
   - **Access Token URL:** `https://auth.atlassian.com/oauth/token`
   - **Client ID:** [Your Client ID from Step 3]
   - **Client Secret:** [Your Client Secret from Step 3]
   - **Scope:** `read:confluence-content.all write:confluence-content offline_access`
   - **Auth URI Query Parameters:** `audience=api.atlassian.com&prompt=consent`
   
   **For Confluence Data Center:**
   - **Credential Type:** Confluence API (use Basic Auth instead)
   - **Base URL:** Your Confluence URL (e.g., `https://confluence.yourcompany.com`)
   - **Email/Username:** Your username
   - **API Token/Password:** Your Personal Access Token

5. **Click "Connect my account"** and authorize the app

6. **Save the credential**

### 5.2 Deployment API Credentials (Optional)

If you have a deployment API:

1. **Click on "Trigger Deployment API" node**

2. **Create "Header Auth" credential:**
   - **Header Name:** `Authorization` (or `X-API-Key`)
   - **Header Value:** `Bearer YOUR_API_TOKEN` (or just your API key)

3. **Save the credential**

### 5.3 Slack Credentials (Optional)

1. **Create Slack App:**
   - Go to: https://api.slack.com/apps
   - Click "Create New App" → "From scratch"
   - Name: "Release Bot"
   - Choose your workspace

2. **Add Bot Token Scopes:**
   - Go to "OAuth & Permissions"
   - Under "Scopes" → "Bot Token Scopes", add:
     - `chat:write`
     - `channels:read`

3. **Install to Workspace:**
   - Click "Install to Workspace"
   - Copy the "Bot User OAuth Token"

4. **In n8n workflow:**
   - Click on "Notify Slack - Success" node
   - Create "Slack API" credential
   - Paste your Bot Token
   - Save

5. **Invite bot to channel:**
   - In Slack, go to your release channel
   - Type: `/invite @Release Bot`

✅ **Checkpoint:** All credentials are configured and connected.

---

## Step 6: Set Environment Variables

### 6.1 Update .env File

1. **Edit the `.env` file** with your actual values:

   ```env
   # Confluence Configuration
   CONFLUENCE_BASE_URL=https://your-domain.atlassian.net/wiki
   CONFLUENCE_SPACE_KEY=RELEASE
   CONFLUENCE_PAGE_ID=123456789
   
   # Deployment Configuration (if using API)
   RELEASE_API_ENDPOINT=https://your-deployment-api.com/api/v1
   
   # Slack Configuration
   SLACK_RELEASE_CHANNEL=#releases
   ```

2. **Restart n8n** to apply changes:
   ```bash
   docker-compose restart n8n
   ```

### 6.2 Verify Environment Variables in n8n

1. **In n8n, click "Settings" (gear icon) → "Environments"**

2. **You should see your variables listed**

✅ **Checkpoint:** Environment variables are loaded in n8n.

---

## Step 7: Customize the Workflow

### 7.1 Update Schedule Trigger

1. **Click on "Check Every 5 Minutes" node**

2. **Adjust the interval if needed:**
   - For testing: Set to 1 minute
   - For production: 5-10 minutes is recommended

3. **Save changes**

### 7.2 Configure Confluence Page Lookup

1. **Click on "Get Release Readiness Report" node**

2. **Update parameters:**
   - **Space Key:** Use the expression `{{ $env.CONFLUENCE_SPACE_KEY }}` or hardcode your space key
   - **Page ID:** Use the expression `{{ $env.CONFLUENCE_PAGE_ID }}` or hardcode your page ID

3. **Save changes**

### 7.3 Adjust Approval Criteria

1. **Click on "Check if Approved" node**

2. **Review the conditions:**
   - Current: Checks for "APPROVED" in page content OR "release-approved" label
   - Modify if you want different approval logic

3. **Save changes**

### 7.4 Choose Deployment Method

You have two options (you can use one or both):

**Option A: API-based deployment**
- Keep the "Trigger Deployment API" node
- Remove/disable "Execute Release Script" node if not needed

**Option B: Script-based deployment**
- Keep the "Execute Release Script" node
- Remove/disable "Trigger Deployment API" node if not needed

To disable a node:
- Right-click the node → "Disable"

✅ **Checkpoint:** Workflow is customized for your environment.

---

## Step 8: Setup Deployment Script

### 8.1 Review the Script

1. **Open `scripts/deploy.sh` in your editor**

2. **Customize these sections:**

   **Environment Configuration (lines 50-70):**
   ```bash
   case "${ENVIRONMENT}" in
       "production"|"prod")
           DEPLOY_SERVER="your-prod-server.com"
           DEPLOY_PATH="/opt/production"
           HEALTH_CHECK_URL="https://api.production.yourcompany.com/health"
           ;;
       # ... add your environments
   esac
   ```

   **Artifact Repository (lines 100-115):**
   ```bash
   ARTIFACT_URL="https://your-artifact-repo.com/releases/${RELEASE_VERSION}"
   ```

   **Service Commands (lines 140-155):**
   ```bash
   systemctl stop your-service-name
   # OR
   docker-compose down
   # OR
   kubectl rollout restart deployment/your-app
   ```

### 8.2 Make Script Executable

**On Linux/Mac:**
```bash
chmod +x scripts/deploy.sh
```

**On Windows:**
- The script will run inside the Docker container (Linux-based)
- No need to make it executable on Windows host

### 8.3 Test Script Locally (Optional)

```bash
# Run a dry-run test
bash scripts/deploy.sh 1.0.0-test staging
```

✅ **Checkpoint:** Deployment script is ready.

---

## Step 9: Create Test Release

### 9.1 Prepare Test Page

1. **Go to your Confluence test page** (created in Step 3.2)

2. **Update it with proper release information:**
   ```
   Release Version: 1.0.0-test
   Environment: staging
   Applications: test-app, test-worker
   Approved by: [Your Name]
   Approval Date: 2025-11-18

   Status: PENDING
   ```

3. **Save the page**

### 9.2 Verify Page Structure

The workflow expects:
- **Release Version:** followed by version number
- **Environment:** followed by environment name
- **Applications:** followed by comma-separated list
- **Approved by:** followed by approver name
- **Status:** followed by approval status

Make sure your page matches this format!

✅ **Checkpoint:** Test page is ready for approval.

---

## Step 10: Test the Automation

### 10.1 Activate the Workflow

1. **In n8n, open your workflow**

2. **Click the "Inactive" toggle** in the top-right corner

3. **It should change to "Active"**

### 10.2 Manually Test (Recommended First)

1. **Click on "Check Every 5 Minutes" node**

2. **Click "Execute Node"** (or "Test step" button)

3. **Watch the execution flow:**
   - Each node will light up as it processes
   - Check for any errors (red nodes)

4. **If it reaches "Check if Approved":**
   - It should go to "No" path (since status is PENDING)
   - This is expected!

### 10.3 Approve the Release

1. **Go back to your Confluence page**

2. **Edit the page and change:**
   ```
   Status: APPROVED
   ```

3. **Save the page**

### 10.4 Trigger Automation

**Option A: Wait for scheduled trigger**
- Wait up to 5 minutes (or your configured interval)
- Workflow will automatically run

**Option B: Manual execution**
- In n8n, click "Execute Workflow" button
- This immediately runs the entire workflow

### 10.5 Watch the Execution

1. **Go to "Executions" tab** in n8n (left sidebar)

2. **Click on the latest execution**

3. **Follow the flow:**
   - ✅ Get Confluence page → Should succeed
   - ✅ Check if Approved → Should go to "Yes" path
   - ✅ Parse Release Information → Should extract data
   - ✅ Validate Release Data → Should pass
   - ✅ Trigger Deployment → Should attempt deployment
   - ✅ Update Confluence → Should mark as deployed
   - ✅ Notify Slack → Should send notification

4. **Check for errors:**
   - Red nodes = errors
   - Click on the node to see error details

### 10.6 Verify Results

1. **Check Confluence:**
   - Page title should have " - DEPLOYED" added
   - Page content should show deployment timestamp

2. **Check Slack:**
   - Look for success message in your channel

3. **Check Logs:**
   - Look in `scripts/logs/` folder for deployment logs

✅ **Checkpoint:** Automation executed successfully!

---

## Step 11: Monitor and Debug

### 11.1 Common Issues

**Issue: "Confluence page not found"**
- ✅ Verify page ID is correct
- ✅ Check credential permissions
- ✅ Ensure space key is correct

**Issue: "Approval not detected"**
- ✅ Check page content matches expected format
- ✅ Verify "APPROVED" is spelled correctly
- ✅ Check the "Check if Approved" node conditions

**Issue: "Deployment failed"**
- ✅ Check deployment script has correct permissions
- ✅ Verify deployment server is accessible
- ✅ Review deployment logs
- ✅ Check health check URL is correct

**Issue: "Slack notification failed"**
- ✅ Verify bot is invited to channel
- ✅ Check bot token is valid
- ✅ Ensure channel name includes # (e.g., #releases)

### 11.2 Debug Mode

1. **Enable verbose logging:**
   - In workflow, click node
   - Check "Always Output Data" in settings

2. **View detailed execution data:**
   - Go to Executions tab
   - Click on execution
   - View JSON data for each node

### 11.3 Test Individual Nodes

1. **Click on any node**

2. **Click "Execute Node"**

3. **View output data**

4. **Adjust parameters as needed**

✅ **Checkpoint:** You know how to troubleshoot issues.

---

## Step 12: Go Live

### 12.1 Production Checklist

- [ ] Update `.env` with production values
- [ ] Change default passwords
- [ ] Use secure encryption key
- [ ] Configure SSL/TLS (reverse proxy recommended)
- [ ] Set up proper backup for n8n data
- [ ] Configure production Confluence credentials
- [ ] Update deployment script with production servers
- [ ] Test in staging environment first
- [ ] Document runbook for your team
- [ ] Set up monitoring/alerting
- [ ] Configure proper logging

### 12.2 Production Deployment

1. **Update environment for production:**
   ```env
   N8N_HOST=n8n.yourcompany.com
   N8N_PROTOCOL=https
   CONFLUENCE_PAGE_ID=your_production_page_id
   RELEASE_API_ENDPOINT=https://production-api.yourcompany.com
   ```

2. **Restart containers:**
   ```bash
   docker-compose down
   docker-compose up -d
   ```

3. **Verify production workflow:**
   - Test with a non-critical release first
   - Monitor closely
   - Have rollback plan ready

### 12.3 Security Hardening

1. **Use a reverse proxy (nginx/Caddy) for SSL:**
   ```yaml
   # Add to docker-compose.yml
   nginx:
     image: nginx:alpine
     ports:
       - "443:443"
     volumes:
       - ./nginx.conf:/etc/nginx/nginx.conf
       - ./ssl:/etc/ssl
   ```

2. **Rotate credentials regularly**

3. **Limit network access:**
   - Use firewall rules
   - VPN access only
   - IP allowlisting

4. **Enable audit logging**

5. **Set up automated backups:**
   ```bash
   # Backup script
   docker exec n8n-postgres pg_dump -U n8n n8n > backup-$(date +%Y%m%d).sql
   ```

✅ **Checkpoint:** Production deployment complete!

---

## 🎉 Congratulations!

You now have a fully automated release system that:
- ✅ Monitors Confluence for approvals
- ✅ Automatically deploys when approved
- ✅ Updates documentation
- ✅ Notifies your team
- ✅ Handles errors gracefully

## 📚 Next Steps

1. **Customize for your needs:**
   - Add more approval steps
   - Integrate with your CI/CD
   - Add more notification channels
   - Implement advanced deployment strategies

2. **Scale it:**
   - Deploy to multiple environments
   - Handle multiple applications
   - Add parallel deployments
   - Implement canary releases

3. **Improve it:**
   - Add metrics collection
   - Create deployment dashboard
   - Implement automated rollback
   - Add deployment windows/schedules

## 🆘 Need Help?

- Check the main `README.md` for detailed documentation
- Review n8n docs: https://docs.n8n.io
- Check execution logs in n8n dashboard
- Review deployment logs in `scripts/logs/`

Good luck with your hackathon! 🚀
