# Creating GitHub Repository - Step by Step

## Option 1: Using GitHub Web Interface (Recommended)

### Step 1: Create Repository on GitHub

1. **Go to GitHub:** https://github.com
2. **Login** to your account
3. **Click the "+" icon** in top-right corner
4. **Select "New repository"**

### Step 2: Configure Repository

Fill in these details:

- **Repository name:** `confluence-release-automation`
- **Description:** `Autonomous deployment agent that automatically releases software based on Confluence approval`
- **Visibility:** Choose Public or Private
- **Initialize:** ❌ Do NOT check any boxes (no README, no .gitignore, no license)
- **Click "Create repository"**

### Step 3: Push Your Code

GitHub will show you commands. Use these instead:

```bash
# Initialize git repository
git init

# Add all files
git add .

# Commit
git commit -m "Initial commit: Confluence release automation system"

# Add remote (replace YOUR-USERNAME with your GitHub username)
git remote add origin https://github.com/YOUR-USERNAME/confluence-release-automation.git

# Rename branch to main
git branch -M main

# Push to GitHub
git push -u origin main
```

---

## Option 2: Using GitHub CLI (Faster)

### Step 1: Install GitHub CLI

**Windows:**
```bash
winget install --id GitHub.cli
```

**Already installed?** Check with:
```bash
gh --version
```

### Step 2: Login to GitHub

```bash
gh auth login
```

Follow the prompts:
- Choose "GitHub.com"
- Choose "HTTPS"
- Authenticate via web browser

### Step 3: Create Repository and Push

```bash
# Initialize git
git init

# Add files
git add .

# Commit
git commit -m "Initial commit: Confluence release automation system"

# Create GitHub repo and push (all in one command!)
gh repo create confluence-release-automation --public --source=. --remote=origin --push

# Or for private repo:
gh repo create confluence-release-automation --private --source=. --remote=origin --push
```

---

## Step 4: Verify Your Repository

1. **Open your repository** on GitHub
2. **You should see:**
   - ✅ All project files
   - ✅ README-GITHUB.md (rename to README.md)
   - ✅ .gitignore working (no .env or logs)
   - ✅ LICENSE file
   - ✅ All documentation

### Fix README Name

The main README should be README.md. Let's rename:

```bash
# Remove the old README if it exists
git rm README.md

# Rename README-GITHUB.md to README.md
git mv README-GITHUB.md README.md

# Commit and push
git commit -m "Update README for GitHub"
git push
```

---

## Step 5: Add Topics and Description

On GitHub repository page:

1. Click the **⚙️ gear icon** next to "About"
2. **Description:** `Autonomous deployment agent using n8n that monitors Confluence for release approvals and automatically deploys`
3. **Website:** (optional) Your n8n instance URL
4. **Topics:** Add these tags:
   - `n8n`
   - `confluence`
   - `automation`
   - `deployment`
   - `ci-cd`
   - `devops`
   - `hackathon`
   - `workflow`
   - `docker`
5. **Click "Save changes"**

---

## Step 6: Create Releases (Optional)

```bash
# Tag your first release
git tag -a v1.0.0 -m "Initial release - Visionplanner Hackathon 2025"
git push origin v1.0.0

# Or using GitHub CLI
gh release create v1.0.0 --title "v1.0.0 - Initial Release" --notes "First release from Visionplanner Hackathon 2025"
```

---

## Troubleshooting

### Issue: "Permission denied (publickey)"

Use HTTPS instead of SSH:
```bash
git remote set-url origin https://github.com/YOUR-USERNAME/confluence-release-automation.git
```

### Issue: ".env file is committed"

If you accidentally committed .env:

```bash
# Remove from git but keep locally
git rm --cached .env

# Commit the removal
git commit -m "Remove .env from tracking"

# Push
git push
```

### Issue: "Repository already exists"

```bash
# Just add the remote
git remote add origin https://github.com/YOUR-USERNAME/confluence-release-automation.git
git push -u origin main
```

---

## Quick Commands Reference

```bash
# Check git status
git status

# View remote
git remote -v

# View commit history
git log --oneline

# Create new branch
git checkout -b feature-name

# Push branch to GitHub
git push -u origin feature-name

# Pull latest changes
git pull origin main
```

---

## Next Steps After Creating Repository

1. ✅ **Share with team** - Add collaborators in Settings → Collaborators
2. ✅ **Enable GitHub Actions** - For automated testing (optional)
3. ✅ **Setup branch protection** - Require reviews for main branch
4. ✅ **Add badges** - Build status, license, etc.
5. ✅ **Create issues** - Track future enhancements
6. ✅ **Setup Discussions** - For Q&A with users

---

## Repository Structure

Your GitHub repo will have:

```
confluence-release-automation/
├── .gitignore
├── LICENSE
├── README.md (renamed from README-GITHUB.md)
├── QUICKSTART.md
├── STEP-BY-STEP-TUTORIAL.md
├── IMPLEMENTATION-GUIDE.md
├── confluence-template.md
├── docker-compose.yml
├── .env.example
├── confluence-release-automation.json
└── scripts/
    ├── deploy.sh
    └── README.md
```

**Not included (gitignored):**
- `.env` (secrets)
- `n8n_data/` (runtime data)
- `postgres_data/` (database)
- `scripts/logs/` (deployment logs)
- `scripts/artifacts/` (downloaded files)

---

**Ready to create your repository?** Follow Option 1 or Option 2 above! 🚀
