# 🌐 Host Privacy Policy & Terms - 3 Options

## Option 1: GitHub Pages (EASIEST - 5 minutes, FREE)

### Step 1: Push to GitHub
```bash
cd /Users/gnotnuk/Documents/RizzGPT

# Initialize git if not already done
git init

# Add files
git add docs/privacy-policy.html docs/terms.html

# Commit
git commit -m "Add legal documents for hosting"

# Create GitHub repo (if not exists)
# Go to: https://github.com/new
# Name: RizzGPT

# Add remote and push
git remote add origin https://github.com/YOUR_USERNAME/RizzGPT.git
git push -u origin main
```

### Step 2: Enable GitHub Pages
1. Go to your repo: `https://github.com/YOUR_USERNAME/RizzGPT`
2. Click **Settings** tab
3. Scroll to **Pages** section
4. Under "Source", select: **main branch** → **/docs folder**
5. Click **Save**
6. Wait 2-3 minutes

### Step 3: Your URLs
```
Privacy Policy: https://YOUR_USERNAME.github.io/RizzGPT/privacy-policy.html
Terms: https://YOUR_USERNAME.github.io/RizzGPT/terms.html
```

### Step 4: Add to App Store Connect
1. Go to: https://appstoreconnect.apple.com
2. Select RizzGPT app
3. Go to: **App Information**
4. Add Privacy Policy URL: `https://YOUR_USERNAME.github.io/RizzGPT/privacy-policy.html`
5. Click **Save**

---

## Option 2: Netlify (FAST - 2 minutes, FREE)

### Step 1: Create Netlify Account
1. Go to: https://netlify.com
2. Sign up (free)

### Step 2: Deploy
1. Drag the `/docs` folder into Netlify
2. Wait 30 seconds
3. Get your URL: `https://random-name-123.netlify.app`

### Step 3: (Optional) Custom Domain
1. Click "Domain Settings"
2. Add: `legal.rizzgpt.app`
3. Update DNS records (provided by Netlify)

Your URLs:
```
Privacy: https://random-name-123.netlify.app/privacy-policy.html
Terms: https://random-name-123.netlify.app/terms.html
```

---

## Option 3: Custom Domain (PROFESSIONAL - 15 minutes)

### Buy Domain (if you don't have one)
- **Namecheap**: $8.88/year (.com)
- **Google Domains**: $12/year
- **Cloudflare**: $9.77/year

### Host on Vercel (FREE)
```bash
# Install Vercel CLI
npm i -g vercel

# Deploy
cd /Users/gnotnuk/Documents/RizzGPT/docs
vercel

# Follow prompts
# Set up custom domain in Vercel dashboard
```

Your URLs:
```
Privacy: https://rizzgpt.app/privacy-policy.html
Terms: https://rizzgpt.app/terms.html
```

---

## ✅ Verification Checklist

After hosting, verify:

- [ ] Privacy policy loads without errors
- [ ] Terms load without errors
- [ ] Links work (clicking "Terms" from Privacy page)
- [ ] Mobile-friendly (test on phone)
- [ ] HTTPS enabled (secure connection)
- [ ] Added URL to App Store Connect

---

## 🔗 Update App Store Connect

**Required for TestFlight & App Store:**

1. Go to: https://appstoreconnect.apple.com
2. My Apps → RizzGPT
3. App Information
4. Add:
   - **Privacy Policy URL**: `[Your hosted URL]`
   - **Support URL**: `[Your hosted URL or support email]`
5. Click **Save**

---

## 📧 Email Setup (Optional but Recommended)

The legal docs reference these emails:
- `privacy@rizzgpt.app`
- `support@rizzgpt.app`
- `legal@rizzgpt.app`

### Quick Email Setup:
1. **Google Workspace** ($6/month) - Professional
2. **Zoho Mail** (Free for 1 domain) - Budget-friendly
3. **Forward to Gmail** (Free) - Use Cloudflare email forwarding

Or just update the HTML files to use your personal email temporarily.

---

## 🚀 Quick Command (if using GitHub Pages)

```bash
# One command to deploy
cd /Users/gnotnuk/Documents/RizzGPT && \
git add docs/ && \
git commit -m "Add hosted legal documents" && \
git push origin main

# Then enable Pages in GitHub settings
```

---

## Next Steps

Once hosted:
1. ✅ Add URLs to App Store Connect
2. ✅ Test links work on mobile
3. ✅ Update emails if needed
4. ✅ Ready for TestFlight submission!

Choose Option 1 (GitHub Pages) for the fastest, free solution! 🚀
