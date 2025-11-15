# 📄 Upload Legal Docs to rizzgpt.dev

## Files to Upload:

You have 2 updated HTML files ready:

1. **Privacy Policy**: `/Users/gnotnuk/Documents/RizzGPT/docs/privacy-policy-updated.html`
2. **Terms of Service**: `/Users/gnotnuk/Documents/RizzGPT/docs/terms-updated.html`

---

## 🔧 How to Upload (Choose Your Method):

### Option 1: If you have FTP/SFTP access

1. Connect to your server via FTP client (FileZilla, Cyberduck, etc.)
2. Navigate to your web root (usually `/public_html` or `/www`)
3. Upload files:
   - `privacy-policy-updated.html` → Rename to `privacy.html` (or `privacy-policy.html`)
   - `terms-updated.html` → Rename to `terms.html`

### Option 2: If you have cPanel/Web Hosting Panel

1. Log into your hosting control panel
2. Go to **File Manager**
3. Navigate to `public_html` or web root
4. Click **Upload**
5. Upload both files
6. Rename them to match your existing URLs

### Option 3: If you use Vercel/Netlify/Similar

```bash
# From your terminal
cd /Users/gnotnuk/Documents/RizzGPT/docs

# If using Vercel
vercel --prod

# If using Netlify
netlify deploy --prod
```

### Option 4: If you need me to create a deployment script

Tell me your hosting setup and I'll create the exact commands.

---

## ✅ After Upload, Verify:

Test these URLs load correctly:

1. **Privacy Policy**: https://rizzgpt.dev/privacy
   - Or: https://rizzgpt.dev/privacy-policy.html

2. **Terms of Service**: https://rizzgpt.dev/terms
   - Or: https://rizzgpt.dev/terms.html

---

## 📋 What Changed (Summary for you):

### Privacy Policy Updates:
- ✅ Age requirement: 18+ (was 17+)
- ✅ GDPR/CCPA specific rights added
- ✅ Cookie/analytics tracking disclosure (PostHog, Supabase)
- ✅ Data breach notification (72-hour email)
- ✅ AI content generation details (Groq AI)
- ✅ Referral program tracking disclosure
- ✅ Beta testing data collection
- ✅ International data transfer mechanisms

### Terms of Service Updates:
- ✅ Age requirement: 18+ (was 17+)
- ✅ Promo code terms (including lifetime access like VIPLIFE4)
- ✅ Referral program terms and fraud prevention
- ✅ Beta testing acknowledgments
- ✅ AI content disclaimers (entertainment/educational use)
- ✅ Free trial conversion terms
- ✅ Subscription auto-renewal details

---

## 🎯 Once Uploaded:

Tell me the URLs and I'll verify they're working correctly!

Then we move to creating IAP subscriptions in App Store Connect. 🚀
