# Deployment Scripts

This directory contains the deployment scripts used by the n8n automation workflow.

## Files

### deploy.sh
Main deployment script that handles:
- Environment-specific deployments (dev, staging, production)
- Artifact download and deployment
- Service stop/start management
- Health checks and rollback on failure
- Backup and cleanup
- Deployment reporting

## Usage

### Standalone Execution
```bash
./deploy.sh <version> <environment> [applications...]
```

Example:
```bash
./deploy.sh 2.5.0 production api-service web-app worker-service
```

### Called by n8n
The script is automatically invoked by the n8n workflow with the appropriate parameters parsed from the Confluence release readiness report.

## Customization

### Environment Configuration
Edit the environment-specific settings in the script:
- Deployment server addresses
- Deployment paths
- Health check URLs

### Service Management
Modify the service stop/start commands based on your infrastructure:
- systemd services
- Docker containers
- Kubernetes deployments
- Cloud platform services

### Artifact Management
Update the artifact download section to match your artifact repository:
- Nexus
- Artifactory
- AWS S3
- Azure Blob Storage
- GitHub Releases

### Health Checks
Customize health check logic for your applications:
- HTTP endpoints
- Database connectivity
- Queue status
- Custom health metrics

## Prerequisites

- SSH access to deployment servers
- Appropriate user permissions
- Required tools: ssh, scp, curl, jq
- Artifact repository access

## Logging

Logs are stored in:
- `logs/deployment-YYYYMMDD-HHMMSS.log` - Detailed deployment logs
- `logs/deployment-report-VERSION.json` - Deployment report in JSON format

## Security

- Use SSH key-based authentication
- Store sensitive credentials in environment variables or secret management systems
- Ensure proper file permissions (chmod 700 for scripts)
- Audit all deployment activities
