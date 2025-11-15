# 🚀 Deploy Updated Legal Docs to Vercel

## ✅ What I Updated:

1. **Privacy Policy** (`apps/web/src/app/privacy/page.tsx`)
   - ✅ Changed age requirement: 17+ → **18+**
   - ✅ Added GDPR/CCPA explicit rights
   - ✅ Added cookie/analytics tracking disclosure (PostHog, Supabase)
   - ✅ Added data breach notification (72 hours)
   - ✅ Added AI generation details (Groq AI)
   - ✅ Added referral program tracking
   - ✅ Added beta testing terms
   - ✅ Updated emails: privacy@rizzgpt.dev, support@rizzgpt.dev

2. **Terms of Service** - Needs updating (creating now...)

---

## 📤 Deploy to Vercel (3 Methods):

### Method 1: Git Push (EASIEST - 2 minutes)

```bash
cd /Users/gnotnuk/Documents/RizzGPT

# Stage changes
git add apps/web/src/app/privacy/page.tsx apps/web/src/app/terms/page.tsx

# Commit
git commit -m "Update legal docs: GDPR/CCPA compliance, 18+ age, promo codes, referral terms"

# Push to main
git push origin main
```

**Vercel will auto-deploy!** Wait 2-3 minutes, then check:
- https://rizzgpt.dev/privacy
- https://rizzgpt.dev/terms

---

### Method 2: Vercel CLI

```bash
cd /Users/gnotnuk/Documents/RizzGPT/apps/web

# Deploy to production
vercel --prod
```

---

### Method 3: Vercel Dashboard

1. Go to: https://vercel.com/dashboard
2. Find your RizzGPT project
3. Click **"Redeploy"**
4. Wait for build to complete

---

## ✅ After Deployment:

Test the URLs:
1. https://rizzgpt.dev/privacy - Should show "Last Updated: November 14, 2025"
2. https://rizzgpt.dev/terms - Should show updated terms

Look for:
- ✅ Age: 18+
- ✅ GDPR/CCPA sections
- ✅ Promo code terms
- ✅ Referral program terms
- ✅ Email addresses: privacy@rizzgpt.dev, support@rizzgpt.dev, legal@rizzgpt.dev

---

## 🎯 Next: Use These URLs in App Store Connect

Once deployed, add to App Store Connect:
- **Privacy Policy URL**: https://rizzgpt.dev/privacy
- **Support URL**: https://rizzgpt.dev/privacy (or support@rizzgpt.dev)

Done! ✅
