# 🎯 Hackathon Demo Guide - Confluence Release Automation

## Quick Demo Flow (5 minutes)

### 1. Show the Problem (30 seconds)
"Currently, we manually check Confluence, coordinate with teams, and trigger deployments. This is slow and error-prone."

### 2. Show the Solution (30 seconds)
"We built an autonomous agent that monitors Confluence and automatically deploys when approved."

### 3. Live Demo (3 minutes)

#### Step 1: Show Confluence Page
- **URL:** https://visionplanner.atlassian.net/wiki/spaces/VPC/pages/5129830401
- **Page:** Hackathon SENTINEL DEPLOY - Release Readiness Report
- **Key Element:** "Go VPC-ALL" checkbox

#### Step 2: Show n8n Workflow
- **URL:** http://localhost:5678
- **Login:** admin / hackathon2025
- **Workflow:** Confluence Release Automation
- Show the 9 connected nodes

#### Step 3: Demonstrate Automation
**Option A - Full Automation:**
1. Ensure "Go VPC-ALL" checkbox is **checked** in Confluence
2. In n8n, click **"Execute Workflow"**
3. Watch it flow through all nodes
4. Show Azure DevOps deployment triggered
5. Check email for deployment notification

**Option B - Step-by-Step:**
1. Execute "Get Confluence Page" → Show it fetches the page
2. Execute "Check if Go VPC-ALL is Checked" → Show it detects checkbox
3. Execute "Parse Release Info" → Show extracted data
4. Execute "Trigger Deployment API" → Show Azure DevOps response
5. Execute "check status is active" → Show status check
6. Execute "Send email" → Show email sent confirmation

#### Step 4: Show Results
- **Email Inbox:** Show deployment notification with Azure DevOps link
- **Azure DevOps:** https://dev.azure.com/visionplanner/Visionplanner%20Cloud/_release?definitionId=302
- **n8n Execution:** Show successful workflow run

### 4. Explain Value (1 minute)
- ✅ **Saves Time:** No manual deployment triggers
- ✅ **Reduces Errors:** Automated validation and checks
- ✅ **Audit Trail:** Full history in Confluence and n8n
- ✅ **Team Alignment:** Everyone sees deployment status in real-time
- ✅ **Scalable:** Can monitor multiple pages and trigger multiple deployments

---

## Technical Highlights

### What We Built
- **Platform:** n8n workflow automation (Docker)
- **Integration:** Confluence REST API (Basic Auth + API Token)
- **Deployment:** Azure DevOps Release Pipeline API (PAT Token)
- **Detection:** JavaScript checkbox parser (task-id 10)
- **Verification:** Azure API status check (release active)
- **Notification:** Gmail SMTP email notifications

### Key Technical Achievements
1. **Checkbox Detection:** Parses Confluence HTML to detect `<ac:task-status>complete</ac:task-status>`
2. **API Integration:** Authenticates with both Confluence and Azure DevOps REST APIs
3. **Deployment Verification:** Confirms deployment started before sending notification
4. **Error Handling:** Silent fail if checkbox not checked, logs errors if deployment fails
5. **Email Notifications:** Sends deployment details with Azure DevOps link via Gmail SMTP

### Workflow Nodes (9 total)
1. **Check Every 5 Minutes** - Schedule Trigger
2. **Get Confluence Page** - HTTP Request (GET) with Basic Auth
3. **Check if Go VPC-ALL is Checked** - Code node (JavaScript)
4. **Parse Release Info** - Code node (extracts release data)
5. **Validate Data** - IF node (checks required fields)
6. **Trigger Deployment API** - HTTP Request (POST) to Azure DevOps
7. **Check Deployment Status** - HTTP Request (GET) deployment details
8. **check status is active** - Code node (status === 'active')
9. **Send email** - Email node (Gmail SMTP with deployment details)
10. **Log Error** - Code node (error handling on failure path)

---

## Demo Troubleshooting

### If workflow doesn't trigger:
- Ensure "Go VPC-ALL" checkbox is checked in Confluence
- Check n8n credentials are configured (Basic Auth for Confluence, Azure PAT)
- Verify n8n is running: `docker ps` should show containers

### If deployment doesn't start:
- Check Azure DevOps PAT token has "Release: Read, write & execute" permission
- Verify Definition ID 302 exists and is accessible
- Check Azure DevOps UI manually

### If email doesn't arrive:
- Check Gmail SMTP credentials in n8n
- Verify email address is correct (rafatsaw@gmail.com)
- Check spam folder
- Check Confluence API token is valid
- Ensure Basic Auth credential configured in n8n

---

## Repository
**GitHub:** https://github.com/rbedewi-visionplanner/confluence-release-automation

**Quick Clone:**
```bash
git clone https://github.com/rbedewi-visionplanner/confluence-release-automation.git
cd confluence-release-automation
docker-compose up -d
```

---

## Contact
**Team:** Rafael Bedewi  
**Email:** rafaelbedewi@visionplanner.com  
**Hackathon:** 2025-11-18
