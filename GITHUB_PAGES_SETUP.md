# GitHub Pages Setup Instructions

## Prerequisites
- A GitHub account
- A GitHub repository (create one at https://github.com/new)

## Setup Steps

1. **Create a GitHub Repository** (if you haven't already):
   - Go to https://github.com/new
   - Name it `HandAndFoot` (or your preferred name)
   - Make it Public (required for free GitHub Pages)
   - Don't initialize with README, .gitignore, or license

2. **Add the Remote and Push:**
   ```bash
   cd /Users/zacharyh/HandAndFoot
   git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git
   git branch -M main
   git add .
   git commit -m "Initial commit with app source and GitHub Pages"
   git push -u origin main
   ```

3. **Enable GitHub Pages:**
   - Go to your repository on GitHub
   - Click "Settings" → "Pages"
   - Under "Source", select "Deploy from a branch"
   - Select branch: `main`
   - Select folder: `/docs`
   - Click "Save"

4. **Wait for Deployment:**
   - GitHub Pages will be available at: `https://YOUR_USERNAME.github.io/YOUR_REPO_NAME/`
   - Support URL: `https://YOUR_USERNAME.github.io/YOUR_REPO_NAME/support.html`
   - Privacy Policy URL: `https://YOUR_USERNAME.github.io/YOUR_REPO_NAME/privacy.html`

5. **Update Fastlane Metadata:**
   - After GitHub Pages is live, update these files with your actual URLs:
   - `fastlane/metadata/en-US/support_url.txt`
   - `fastlane/metadata/en-US/privacy_url.txt`

## Custom Domain (Optional)

If you want to use a custom domain:
1. Add a `CNAME` file in the `docs/` folder with your domain name
2. Configure DNS records as instructed by GitHub Pages
3. Update the URLs in Fastlane metadata

