# Confluence Release Readiness Template

Use this template for your release readiness reports in Confluence.

---

## Release Information

**Release Version:** 2.5.0  
**Target Environment:** production  
**Scheduled Date:** 2025-11-18  
**Release Manager:** [Your Name]

## Applications to Deploy

- api-service
- web-app
- worker-service

## Pre-Release Checklist

- [ ] Code review completed
- [ ] All tests passing (unit, integration, E2E)
- [ ] Security scan completed
- [ ] Performance testing completed
- [ ] Documentation updated
- [ ] Database migrations prepared
- [ ] Rollback plan documented
- [ ] Stakeholders notified

## Approval Section

**Approved by:** John Doe  
**Approval Date:** 2025-11-18  

**Status:** APPROVED

---

## Alternative: Using Labels

Instead of status text, you can add the label `release-approved` to the page.

## Workflow Detection

The n8n workflow will detect approval by:
1. Checking if the page content contains "APPROVED"
2. OR checking if the page has the label "release-approved"

Once detected, the automated deployment will begin!

## Post-Deployment

After deployment, this page will be automatically updated with:
- Deployment timestamp
- Deployment status (success/failure)
- Link to deployment logs

---

**Important:** Ensure all required fields are filled before setting status to APPROVED!
