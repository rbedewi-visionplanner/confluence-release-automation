# 🚀 Confluence Release Automation

> Autonomous deployment agent that automatically releases software based on Confluence approval checkmarks

[![n8n](https://img.shields.io/badge/n8n-workflow-orange)](https://n8n.io)
[![Docker](https://img.shields.io/badge/docker-ready-blue)](https://www.docker.com/)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

**Built for:** Visionplanner Hackathon 2025  
**Technology:** n8n workflow automation

---

## 📋 Overview

This project provides a fully automated release deployment system that:
- 🔍 Monitors Confluence release readiness pages
- ✅ Detects approval status automatically
- 🚀 Triggers deployments when approved
- 📝 Updates documentation with deployment status
- 💬 Sends Slack notifications
- 🔄 Handles errors with automatic rollback

**No manual intervention required!**

## 🎯 Use Case

**Problem:** Manual release processes are slow, error-prone, and require coordination across multiple teams.

**Solution:** Autonomous agent monitors Confluence for approved release readiness reports and automatically deploys to specified environments.

## ✨ Features

- ✅ **Automated Monitoring** - Checks Confluence every 5 minutes
- ✅ **Checkbox Detection** - Recognizes "Go VPC-ALL" checkbox completion
- ✅ **Smart Parsing** - Extracts release date, modules, and environment details
- ✅ **Azure DevOps Integration** - Triggers release pipeline (ID: 302) to QA9
- ✅ **Deployment Verification** - Confirms deployment started via Azure API
- ✅ **Real-time Updates** - Updates Confluence with deployment link and status
- ✅ **Audit Trail** - Complete history in Confluence and n8n
- ✅ **Team Notifications** - Optional Slack alerts for success/failure
- ✅ **Error Handling** - Graceful failure with detailed logging

## 🏗️ Architecture

```
```
Confluence Page ("Go VPC-ALL" ✓) 
    ↓
n8n Workflow (Checkbox Detection)
    ↓
Azure DevOps API (Trigger Release 302)
    ↓
QA9 Environment Deployment
    ↓
Email Notification (Gmail)
```
```

**Components:**
- **n8n** - Workflow automation engine
- **PostgreSQL** - Workflow data storage
- **Confluence REST API** - Page monitoring with Basic Auth + API token
- **Azure DevOps REST API** - Release pipeline trigger (Definition 302)
- **Slack API** - Notifications (optional)
- **n8n** - Workflow orchestration engine
- **PostgreSQL** - Persistent storage for workflows
- **Confluence API** - Page monitoring and updates
- **Deployment Script** - Bash script for actual deployment
- **Slack API** - Team notifications

## 🚀 Quick Start

### Prerequisites

- Docker Desktop installed and running
- Confluence Cloud account
- (Optional) Slack workspace

### 1. Clone Repository

```bash
git clone https://github.com/YOUR-USERNAME/confluence-release-automation.git
cd confluence-release-automation
```

### 2. Configure Environment

```bash
# Copy environment template
cp .env.example .env

# Generate encryption key
openssl rand -base64 32

# Edit .env with your settings
nano .env
```

### 3. Start n8n

```bash
docker-compose up -d
```

Access n8n at: **http://localhost:5678**

### 4. Import Workflow

1. Open http://localhost:5678
2. Login with credentials from `.env`
3. Workflows → Import from File
4. Select `confluence-release-automation.json`

### 5. Configure Credentials

See [STEP-BY-STEP-TUTORIAL.md](STEP-BY-STEP-TUTORIAL.md) for detailed setup instructions.

## 📖 Documentation

- **[QUICKSTART.md](QUICKSTART.md)** - Get started in 5 minutes
- **[STEP-BY-STEP-TUTORIAL.md](STEP-BY-STEP-TUTORIAL.md)** - Detailed walkthrough for beginners
- **[IMPLEMENTATION-GUIDE.md](IMPLEMENTATION-GUIDE.md)** - Complete implementation reference
- **[README.md](README.md)** - Full documentation (original)

## 🔧 Configuration

### Confluence Page Format

Create a release readiness page with this format:

```
Release Version: 2.5.0
Environment: production
Applications: api-service, web-app, worker-service
Approved by: John Doe
Approval Date: 2025-11-18

Status: APPROVED
```

### Environment Variables

Key settings in `.env`:

```env
# n8n Authentication
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=your_password

# Confluence
CONFLUENCE_BASE_URL=https://your-domain.atlassian.net/wiki
CONFLUENCE_SPACE_KEY=YOUR_SPACE
CONFLUENCE_PAGE_ID=123456789

# Slack (optional)
SLACK_RELEASE_CHANNEL=#releases
```

## 🧪 Testing

### Create Test Release

1. Create Confluence page with release details
2. Set `Status: PENDING`
3. In n8n, manually execute workflow
4. Verify it detects pending status
5. Change to `Status: APPROVED`
6. Watch automated deployment

### Monitor Execution

- **n8n Dashboard:** View execution logs
- **Confluence:** Check page updates
- **Slack:** Receive notifications
- **Logs:** `scripts/logs/` folder

## 📊 Workflow Nodes

1. **Schedule Trigger** - Runs every 5 minutes
2. **Get Confluence Page** - Fetches release readiness report
3. **Check if Approved** - Detects approval status
4. **Parse Release Info** - Extracts deployment details
5. **Validate Data** - Ensures all required fields present
6. **Trigger Deployment** - Executes via API or script
7. **Update Confluence** - Marks as deployed/failed
8. **Notify Slack** - Sends team notification

## 🛠️ Customization

### Modify Deployment Script

Edit `scripts/deploy.sh` to customize:
- Environment configurations
- Artifact repository URLs
- Service management commands
- Health check endpoints
- Rollback procedures

### Extend Workflow

Add nodes for:
- Jira ticket updates
- Email notifications
- Metrics collection
- Additional approval gates
- Multi-environment deployments

## 🔒 Security

- ✅ OAuth2 for Confluence API
- ✅ Encrypted credentials in n8n
- ✅ Environment variable secrets
- ✅ Docker network isolation
- ✅ Audit logging enabled

**Production recommendations:**
- Use HTTPS with reverse proxy
- Rotate credentials regularly
- Enable firewall rules
- Implement IP allowlisting
- Set up automated backups

## 📈 Metrics & Monitoring

Track these KPIs:
- Deployment frequency
- Success rate
- Average deployment time
- Time from approval to production
- Error rate and types

## 🐛 Troubleshooting

### Common Issues

**Containers won't start:**
```bash
docker-compose logs
docker-compose down && docker-compose up -d
```

**Approval not detected:**
- Verify page format matches template
- Check "APPROVED" is capitalized
- Ensure page ID is correct

**Deployment fails:**
- Review logs in `scripts/logs/`
- Check server accessibility
- Verify health check URLs

See [IMPLEMENTATION-GUIDE.md](IMPLEMENTATION-GUIDE.md) for detailed troubleshooting.

## 🤝 Contributing

This was created for a hackathon but contributions are welcome!

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## 📝 License

MIT License - see [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **n8n** - Amazing workflow automation platform
- **Atlassian** - Confluence API
- **Visionplanner** - Hackathon opportunity

## 📞 Support

For questions or issues:
- Check [IMPLEMENTATION-GUIDE.md](IMPLEMENTATION-GUIDE.md)
- Review n8n docs: https://docs.n8n.io
- Open an issue on GitHub

---

**Created:** November 18, 2025  
**Status:** Production Ready ✅  
**Hackathon:** Visionplanner 2025

**Happy Automating! 🎉**
