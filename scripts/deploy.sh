#!/bin/bash

###############################################################################
# Automated Release Deployment Script
# This script is called by the n8n workflow when a release is approved
###############################################################################

set -e  # Exit on error
set -u  # Exit on undefined variable
set -o pipefail  # Exit on pipe failure

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="${SCRIPT_DIR}/logs"
LOG_FILE="${LOG_DIR}/deployment-$(date +%Y%m%d-%H%M%S).log"

# Create log directory if it doesn't exist
mkdir -p "${LOG_DIR}"

# Logging function
log() {
    local level=$1
    shift
    local message="$@"
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] [${level}] ${message}" | tee -a "${LOG_FILE}"
}

# Error handler
error_handler() {
    log "ERROR" "Deployment failed at line $1"
    exit 1
}

trap 'error_handler ${LINENO}' ERR

###############################################################################
# Parse Arguments
###############################################################################

if [ $# -lt 2 ]; then
    log "ERROR" "Usage: $0 <version> <environment> [applications...]"
    exit 1
fi

RELEASE_VERSION=$1
ENVIRONMENT=$2
shift 2
APPLICATIONS=("$@")

log "INFO" "Starting deployment"
log "INFO" "Version: ${RELEASE_VERSION}"
log "INFO" "Environment: ${ENVIRONMENT}"
log "INFO" "Applications: ${APPLICATIONS[*]:-all}"

###############################################################################
# Configuration
###############################################################################

# Environment-specific settings
case "${ENVIRONMENT}" in
    "production"|"prod")
        DEPLOY_SERVER="prod-deploy-01.example.com"
        DEPLOY_PATH="/opt/production"
        HEALTH_CHECK_URL="https://api.production.example.com/health"
        ;;
    "staging"|"stage")
        DEPLOY_SERVER="stage-deploy-01.example.com"
        DEPLOY_PATH="/opt/staging"
        HEALTH_CHECK_URL="https://api.staging.example.com/health"
        ;;
    "development"|"dev")
        DEPLOY_SERVER="dev-deploy-01.example.com"
        DEPLOY_PATH="/opt/development"
        HEALTH_CHECK_URL="https://api.dev.example.com/health"
        ;;
    *)
        log "ERROR" "Unknown environment: ${ENVIRONMENT}"
        exit 1
        ;;
esac

###############################################################################
# Pre-deployment Checks
###############################################################################

log "INFO" "Running pre-deployment checks..."

# Check if deployment server is reachable
if ! ping -c 1 "${DEPLOY_SERVER}" &> /dev/null; then
    log "ERROR" "Cannot reach deployment server: ${DEPLOY_SERVER}"
    exit 1
fi

# Check if required tools are available
for tool in ssh scp curl jq; do
    if ! command -v ${tool} &> /dev/null; then
        log "ERROR" "Required tool not found: ${tool}"
        exit 1
    fi
done

log "INFO" "Pre-deployment checks passed"

###############################################################################
# Backup Current Version
###############################################################################

log "INFO" "Creating backup of current deployment..."

BACKUP_DIR="${DEPLOY_PATH}/backups/backup-$(date +%Y%m%d-%H%M%S)"

ssh deploy@${DEPLOY_SERVER} << EOF
    mkdir -p ${BACKUP_DIR}
    cp -r ${DEPLOY_PATH}/current/* ${BACKUP_DIR}/ || true
    echo "Backup created at ${BACKUP_DIR}"
EOF

log "INFO" "Backup completed: ${BACKUP_DIR}"

###############################################################################
# Download Release Artifacts
###############################################################################

log "INFO" "Downloading release artifacts..."

# Example: Download from artifact repository
ARTIFACT_URL="https://artifacts.example.com/releases/${RELEASE_VERSION}"
ARTIFACT_FILE="${SCRIPT_DIR}/artifacts/${RELEASE_VERSION}.tar.gz"

mkdir -p "${SCRIPT_DIR}/artifacts"

if [ -f "${ARTIFACT_FILE}" ]; then
    log "INFO" "Artifact already downloaded: ${ARTIFACT_FILE}"
else
    log "INFO" "Downloading from: ${ARTIFACT_URL}"
    curl -f -L -o "${ARTIFACT_FILE}" "${ARTIFACT_URL}" || {
        log "ERROR" "Failed to download artifact"
        exit 1
    }
fi

log "INFO" "Artifact download completed"

###############################################################################
# Deploy Applications
###############################################################################

log "INFO" "Deploying applications..."

# Upload artifact to deployment server
scp "${ARTIFACT_FILE}" deploy@${DEPLOY_SERVER}:/tmp/release.tar.gz

# Execute deployment on remote server
ssh deploy@${DEPLOY_SERVER} << EOF
    set -e
    
    # Stop services
    echo "Stopping services..."
    systemctl stop app-api || true
    systemctl stop app-worker || true
    systemctl stop app-web || true
    
    # Extract new version
    echo "Extracting release ${RELEASE_VERSION}..."
    cd ${DEPLOY_PATH}
    rm -rf ${DEPLOY_PATH}/release-${RELEASE_VERSION}
    mkdir -p ${DEPLOY_PATH}/release-${RELEASE_VERSION}
    tar -xzf /tmp/release.tar.gz -C ${DEPLOY_PATH}/release-${RELEASE_VERSION}
    
    # Update symlink
    echo "Updating current symlink..."
    rm -f ${DEPLOY_PATH}/current
    ln -s ${DEPLOY_PATH}/release-${RELEASE_VERSION} ${DEPLOY_PATH}/current
    
    # Run database migrations (if applicable)
    echo "Running database migrations..."
    cd ${DEPLOY_PATH}/current
    ./migrate.sh || true
    
    # Start services
    echo "Starting services..."
    systemctl start app-api
    systemctl start app-worker
    systemctl start app-web
    
    # Wait for services to start
    sleep 10
    
    echo "Deployment completed"
EOF

log "INFO" "Application deployment completed"

###############################################################################
# Health Checks
###############################################################################

log "INFO" "Running health checks..."

MAX_RETRIES=10
RETRY_DELAY=5

for i in $(seq 1 ${MAX_RETRIES}); do
    log "INFO" "Health check attempt ${i}/${MAX_RETRIES}..."
    
    if curl -f -s "${HEALTH_CHECK_URL}" | jq -e '.status == "healthy"' > /dev/null; then
        log "INFO" "Health check passed"
        break
    fi
    
    if [ ${i} -eq ${MAX_RETRIES} ]; then
        log "ERROR" "Health check failed after ${MAX_RETRIES} attempts"
        
        # Rollback to previous version
        log "INFO" "Initiating rollback..."
        ssh deploy@${DEPLOY_SERVER} << EOF
            systemctl stop app-api app-worker app-web
            rm -f ${DEPLOY_PATH}/current
            ln -s ${BACKUP_DIR} ${DEPLOY_PATH}/current
            systemctl start app-api app-worker app-web
EOF
        log "ERROR" "Rollback completed. Deployment failed."
        exit 1
    fi
    
    sleep ${RETRY_DELAY}
done

###############################################################################
# Post-deployment Tasks
###############################################################################

log "INFO" "Running post-deployment tasks..."

# Clear caches
ssh deploy@${DEPLOY_SERVER} << EOF
    ${DEPLOY_PATH}/current/clear-cache.sh || true
EOF

# Warm up services
log "INFO" "Warming up services..."
curl -s "${HEALTH_CHECK_URL}/warmup" > /dev/null || true

# Clean up old releases (keep last 5)
ssh deploy@${DEPLOY_SERVER} << EOF
    cd ${DEPLOY_PATH}
    ls -t | grep "^release-" | tail -n +6 | xargs rm -rf || true
EOF

log "INFO" "Post-deployment tasks completed"

###############################################################################
# Generate Deployment Report
###############################################################################

REPORT_FILE="${LOG_DIR}/deployment-report-${RELEASE_VERSION}.json"

cat > "${REPORT_FILE}" << EOF
{
  "version": "${RELEASE_VERSION}",
  "environment": "${ENVIRONMENT}",
  "timestamp": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "status": "success",
  "deployed_by": "n8n-automation",
  "backup_location": "${BACKUP_DIR}",
  "log_file": "${LOG_FILE}"
}
EOF

log "INFO" "Deployment report generated: ${REPORT_FILE}"

###############################################################################
# Completion
###############################################################################

log "INFO" "Deployment completed successfully!"
log "INFO" "Version ${RELEASE_VERSION} is now live in ${ENVIRONMENT}"

# Return success
exit 0
