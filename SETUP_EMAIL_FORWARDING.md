# 📧 Set Up Email Forwarding on Namecheap

## Quick Setup (5 minutes):

### Step 1: Log into Namecheap
1. Go to: https://www.namecheap.com/myaccount/login/
2. Click **Domain List**
3. Click **Manage** next to `rizzgpt.dev`

### Step 2: Enable Email Forwarding
1. Find the **Email Forwarding** section (usually on the left sidebar)
2. Click **Add Forwarder** or **Manage Email Forwarding**

### Step 3: Create Forwards
Add these 3 forwarders:

**Forwarder 1:**
- Alias: `support`
- Forward to: `paudcin@gmail.com`

**Forwarder 2:**
- Alias: `legal`
- Forward to: `paudcin@gmail.com`

**Forwarder 3:**
- Alias: `privacy`
- Forward to: `paudcin@gmail.com`

### Step 4: Verify
- Namecheap will send confirmation emails to `paudcin@gmail.com`
- Click the verification links in each email
- Wait 5-10 minutes for DNS to propagate

---

## ✅ After Setup:

When someone emails `support@rizzgpt.dev`, you'll receive it at `paudcin@gmail.com`

**Your personal email stays HIDDEN** - users only see `support@rizzgpt.dev`

---

## 🧪 Test It:

After 10 minutes, test by sending an email to:
- `support@rizzgpt.dev`
- Check if it arrives at `paudcin@gmail.com`

---

## 📝 Legal Docs:

The privacy policy and terms will show:
- **Email:** support@rizzgpt.dev
- **Legal:** legal@rizzgpt.dev
- **Privacy:** privacy@rizzgpt.dev

But all emails secretly forward to `paudcin@gmail.com` (never shown publicly)

---

## ⚠️ Important Note:

If Namecheap Email Forwarding doesn't work with Resend (DNS conflict):

You might need to use **Cloudflare Email Routing** instead:
1. Transfer DNS to Cloudflare (free)
2. Set up email forwarding there
3. Works perfectly with Resend

Let me know if you hit any issues!
