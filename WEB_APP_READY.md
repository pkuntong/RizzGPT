# RizzGPT Web App - Ready to Deploy! 🎉

## ✅ What's Been Built

Your RizzGPT landing page is now complete and running at **http://localhost:3000**

### Pages Created:

1. **Home Page** (`/`) - Beautiful landing page with:
   - Hero section with purple/pink gradient background
   - Feature showcase (4 main features)
   - Pricing comparison (Free vs Premium $19.99/month)
   - Call-to-action sections
   - Footer with links to privacy/terms

2. **Privacy Policy** (`/privacy`) - Complete GDPR/CCPA compliant privacy policy
   - Hosted at http://localhost:3000/privacy
   - Ready to publish to https://rizzgpt.app/privacy

3. **Terms of Service** (`/terms`) - Comprehensive legal terms
   - Hosted at http://localhost:3000/terms
   - Ready to publish to https://rizzgpt.app/terms

### Design Features:

- 🎨 **Purple & Pink Gradient Theme** - Matches your iOS app
- 📱 **Fully Responsive** - Works on mobile, tablet, and desktop
- ✨ **Smooth Animations** - Hover effects, transitions, and scale animations
- 🎯 **SEO Optimized** - Proper meta tags, descriptions, and Open Graph tags
- ⚡ **Fast Performance** - Built with Next.js 16 and Turbopack

---

## 🌐 Access Your Site

**Local Development:**
- Homepage: http://localhost:3000
- Privacy: http://localhost:3000/privacy
- Terms: http://localhost:3000/terms

**Network Access (for testing on phone):**
- Homepage: http://192.168.1.223:3000
- Privacy: http://192.168.1.223:3000/privacy
- Terms: http://192.168.1.223:3000/terms

---

## 🚀 Deployment Options

### Option 1: Vercel (Recommended - Free & Easy)

1. **Push to GitHub:**
   ```bash
   cd /Users/gnotnuk/Documents/RizzGPT
   git add apps/web
   git commit -m "Add RizzGPT landing page"
   git push origin main
   ```

2. **Deploy to Vercel:**
   - Go to [vercel.com](https://vercel.com)
   - Click "New Project"
   - Import your GitHub repository
   - Root Directory: `apps/web`
   - Framework Preset: Next.js
   - Click "Deploy"

3. **Custom Domain:**
   - In Vercel dashboard, go to Settings → Domains
   - Add `rizzgpt.app`
   - Update DNS records as instructed
   - Your site will be live at https://rizzgpt.app

**Time to deploy: ~5 minutes**

### Option 2: Netlify (Alternative)

1. Connect GitHub repository
2. Build command: `cd apps/web && npm run build`
3. Publish directory: `apps/web/.next`
4. Deploy

### Option 3: Self-Hosted (AWS, DigitalOcean, etc.)

```bash
cd apps/web
npm run build
npm start
```

---

## 📝 Update iOS App URLs

Once deployed, update these files in your iOS app:

**File:** [AppStoreAssets.swift:300-301](../../RizzGPT/AppStoreAssets.swift#L300-L301)
```swift
// Current (localhost):
static let termsOfServiceURL = URL(string: "https://rizzgpt.app/terms")!
static let privacyPolicyURL = URL(string: "https://rizzgpt.app/privacy")!

// After deployment - URLs are already correct! ✅
// Just deploy to rizzgpt.app and they'll work
```

---

## 🎯 Next Steps for App Store

1. **Deploy website to rizzgpt.app** (5 minutes with Vercel)
2. **Verify URLs work:**
   - https://rizzgpt.app/privacy ✅
   - https://rizzgpt.app/terms ✅
3. **Create IAP subscriptions** in App Store Connect
4. **Complete App Privacy** questionnaire
5. **Upload iOS build** from Xcode
6. **Submit for review** 🚀

---

## 🛠️ Development Commands

**Start development server:**
```bash
cd /Users/gnotnuk/Documents/RizzGPT/apps/web
npm run dev
```

**Build for production:**
```bash
npm run build
```

**Start production server:**
```bash
npm start
```

**Run entire monorepo:**
```bash
cd /Users/gnotnuk/Documents/RizzGPT
npm run dev
```

---

## 📁 Project Structure

```
apps/web/
├── src/
│   └── app/
│       ├── page.tsx          # Home page (landing)
│       ├── layout.tsx         # Root layout with metadata
│       ├── globals.css        # Global styles
│       ├── privacy/
│       │   └── page.tsx       # Privacy policy page
│       └── terms/
│           └── page.tsx       # Terms of service page
├── public/                    # Static assets
├── package.json
└── next.config.ts            # Next.js configuration
```

---

## 🎨 Customization

### Change Colors:
Edit the Tailwind classes in `page.tsx`:
- `from-purple-600` → Change gradient start color
- `via-pink-500` → Change gradient middle color
- `to-purple-700` → Change gradient end color

### Update Pricing:
Search for `$19.99` and `$199.99` in `page.tsx` and update as needed.

### Add More Features:
Add new sections in `page.tsx` between the existing sections.

### Update Meta Tags:
Edit `layout.tsx` to change title, description, and SEO tags.

---

## ✅ Checklist for App Store Submission

- [x] Landing page built
- [x] Privacy policy page created
- [x] Terms of service page created
- [x] Responsive design
- [x] SEO optimized
- [ ] Deploy to rizzgpt.app (5 min with Vercel)
- [ ] Create IAP subscriptions
- [ ] Complete App Privacy questionnaire
- [ ] Upload iOS build
- [ ] Submit for review

**You're almost there! Just deploy the website and you can submit your iOS app!** 🎉

---

## 🆘 Troubleshooting

**Port already in use:**
```bash
killall node
npm run dev
```

**Clear cache:**
```bash
rm -rf .next
npm run dev
```

**Blank page in browser:**
- Hard refresh: `Cmd + Shift + R` (Mac) or `Ctrl + Shift + R` (Windows)
- Or use Incognito mode

---

## 📞 Support

- **Issues:** Open an issue on GitHub
- **Questions:** Email support@rizzgpt.app
- **Documentation:** https://nextjs.org/docs

**Built with Next.js 16, React 19, Tailwind CSS 4, and TypeScript 5**
