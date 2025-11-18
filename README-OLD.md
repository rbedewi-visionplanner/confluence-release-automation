# Confluence Release Automation - Setup Guide

## Overview
This n8n workflow provides fully automated release deployment based on Confluence release readiness report approvals.

## Features
- 🔄 Automatic monitoring of Confluence pages (every 5 minutes)
- ✅ Approval detection via page content and labels
- 🚀 Automated deployment trigger (API or script execution)
- 📝 Confluence page updates with deployment status
- 💬 Slack notifications for success/failure
- 🛡️ Error handling and rollback notifications

## Prerequisites
- n8n instance (v1.0.0 or higher)
- Confluence Cloud or Data Center account with API access
- Slack workspace (optional, for notifications)
- Deployment environment access

## Setup Instructions

### 1. Import the Workflow
1. Open your n8n instance
2. Click on "Workflows" → "Import from File"
3. Select `confluence-release-automation.json`
4. The workflow will be imported with all nodes

### 2. Configure Credentials

#### Confluence OAuth2 API
1. Go to n8n Settings → Credentials
2. Create new "Confluence OAuth2 API" credential
3. For Confluence Cloud:
   - **OAuth Grant Type:** Authorization Code
   - **Authorization URL:** `https://auth.atlassian.com/authorize`
   - **Access Token URL:** `https://auth.atlassian.com/oauth/token`
   - **Client ID:** Your Atlassian OAuth2 Client ID
   - **Client Secret:** Your Atlassian OAuth2 Client Secret
   - **Scope:** `read:confluence-content.all write:confluence-content`
   - **Auth URI Query Parameters:** `audience=api.atlassian.com&prompt=consent`

4. For Confluence Data Center:
   - Use Personal Access Token or Basic Auth
   - Base URL: Your Confluence instance URL

#### Deployment API Key (HTTP Header Auth)
1. Create new "Header Auth" credential
2. Set header name: `Authorization` or `X-API-Key`
3. Set value: Your deployment API token/key

#### Slack API (Optional)
1. Create new "Slack API" credential
2. Get Slack Bot Token from https://api.slack.com/apps
3. Required scopes: `chat:write`, `channels:read`

### 3. Configure Environment Variables

Add these environment variables to your n8n instance:

```bash
# Confluence Settings
CONFLUENCE_BASE_URL=https://your-domain.atlassian.net/wiki
CONFLUENCE_SPACE_KEY=RELEASE
CONFLUENCE_PAGE_ID=123456789  # Your release readiness page ID

# Deployment Settings
RELEASE_API_ENDPOINT=https://your-deployment-api.com/api/v1
RELEASE_SCRIPT_PATH=/opt/release-scripts

# Slack Settings (Optional)
SLACK_RELEASE_CHANNEL=#releases
```

### 4. Update Workflow Nodes

#### Schedule Trigger
- Default: Every 5 minutes
- Adjust the interval based on your needs

#### Get Release Readiness Report
- Set your Confluence space key
- Set the page ID of your release readiness template

#### Check if Approved
Customize approval criteria. Current options:
- Page content contains "APPROVED"
- Page has label "release-approved"

You can modify to check for:
- Specific status macros
- Custom fields
- Multiple approvers

### 5. Confluence Page Template

Your release readiness page should include:

```
Release Version: 2.5.0
Environment: production
Applications: api-service, web-app, worker-service
Approved by: John Doe
Approval Date: 2025-11-18

Status: APPROVED
```

Or add a label `release-approved` to the page.

### 6. Deployment Options

Choose one or both deployment methods:

#### Option A: API-based Deployment
- Configure the "Trigger Deployment API" node
- Point to your deployment API endpoint
- Ensure proper authentication

#### Option B: Script-based Deployment
- Configure the "Execute Release Script" node
- Place your deployment script at `RELEASE_SCRIPT_PATH`
- Ensure n8n has execution permissions

### 7. Testing

1. Create a test release readiness page in Confluence
2. Add required fields (version, environment, etc.)
3. Set status to "APPROVED" or add the "release-approved" label
4. Monitor the workflow execution in n8n
5. Check Slack for notifications
6. Verify Confluence page is updated

## Workflow Flow

```
Schedule (5 min) 
  ↓
Get Confluence Page
  ↓
Check if Approved
  ↓ (Yes)
Parse Release Info
  ↓
Validate Data
  ↓ (Valid)
Trigger Deployment (API + Script)
  ↓
Update Confluence (Deployed)
  ↓
Notify Slack (Success)

(On Error)
  ↓
Log Error
  ↓
Update Confluence (Failed)
  ↓
Notify Slack (Failure)
```

## Customization Ideas

### 1. Add Approval Workflow
- Integrate with Jira for approval tracking
- Require multiple approvals
- Add approval expiration logic

### 2. Enhanced Deployment
- Add pre-deployment health checks
- Implement blue-green deployment
- Add rollback functionality
- Deploy to multiple environments sequentially

### 3. Better Monitoring
- Send metrics to monitoring tools
- Create deployment dashboard
- Log to centralized logging system

### 4. Advanced Notifications
- Email notifications
- Teams/Discord integration
- Create Jira tickets for failed deployments

### 5. Compliance & Audit
- Log all deployments to audit database
- Generate compliance reports
- Integrate with change management systems

## Troubleshooting

### Workflow not triggering
- Check schedule trigger is active
- Verify Confluence credentials are valid
- Ensure page ID is correct

### Approval not detected
- Verify approval criteria in "Check if Approved" node
- Check page content format matches expected pattern
- Ensure labels are applied correctly

### Deployment fails
- Check deployment API endpoint is accessible
- Verify script path and permissions
- Review error logs in the "Log Error" node

### Confluence update fails
- Ensure OAuth2 token has write permissions
- Check page exists and is not locked
- Verify Confluence API rate limits

## Security Considerations

1. **Credentials**: Store all credentials securely in n8n credential store
2. **API Keys**: Rotate deployment API keys regularly
3. **Permissions**: Use least-privilege principle for service accounts
4. **Audit**: Enable logging for all deployment activities
5. **Network**: Use HTTPS for all API communications

## Support & Resources

- n8n Documentation: https://docs.n8n.io
- Confluence REST API: https://developer.atlassian.com/cloud/confluence/rest/
- Slack API: https://api.slack.com/

## License
MIT License - Feel free to modify and adapt for your needs.
