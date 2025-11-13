# 📧 Namecheap DNS Setup for Resend Email

## 🎯 What You Need to Add

Based on your Resend dashboard, you need to add **4 DNS records** to Namecheap:

---

## 📋 Records to Add in Namecheap

### **1. DKIM Record (TXT)**

**Type:** `TXT Record`  
**Host:** `resend._domainkey`  
**Value:** `p=MIGfMA0GCSqGSIb3DQEB...` (copy the FULL value from Resend)  
**TTL:** `Automatic`

---

### **2. SPF Record (TXT)**

**Type:** `TXT Record`  
**Host:** `send`  
**Value:** `v=spf1 include:amazons...` (copy the FULL value from Resend)  
**TTL:** `Automatic`

---

### **3. MX Record for Sending**

**Type:** `MX Record`  
**Host:** `send`  
**Value:** `feedback-smtp.us-east-...` (copy the FULL value from Resend)  
**Priority:** `10`  
**TTL:** `Automatic`

---

### **4. DMARC Record (TXT) - Optional but Recommended**

**Type:** `TXT Record`  
**Host:** `_dmarc`  
**Value:** `v=DMARC1; p=none;`  
**TTL:** `Automatic`

---

## 🔧 Step-by-Step in Namecheap

### **Step 1: Login to Namecheap**

1. Go to: https://www.namecheap.com
2. Login to your account
3. Go to **Domain List**
4. Find `rizzgpt.app` and click **Manage**
5. Click the **Advanced DNS** tab

---

### **Step 2: Add DKIM Record**

1. Click **Add New Record** button
2. **Type:** Select `TXT Record`
3. **Host:** Type `resend._domainkey`
4. **Value:** Paste the full DKIM value from Resend (starts with `p=MIGfMA0GCSqGSIb3DQEB...`)
5. **TTL:** Leave as `Automatic`
6. Click the ✓ (checkmark) to save

---

### **Step 3: Add SPF Record**

1. Click **Add New Record** button
2. **Type:** Select `TXT Record`
3. **Host:** Type `send`
4. **Value:** Paste the SPF value from Resend (starts with `v=spf1 include:amazons...`)
5. **TTL:** Leave as `Automatic`
6. Click the ✓ (checkmark) to save

---

### **Step 4: Add MX Record**

1. Click **Add New Record** button
2. **Type:** Select `MX Record` (YES, Namecheap DOES have MX records!)
3. **Host:** Type `send`
4. **Value:** Paste the MX value from Resend (looks like `feedback-smtp.us-east-...`)
5. **Priority:** Type `10`
6. **TTL:** Leave as `Automatic`
7. Click the ✓ (checkmark) to save

---

### **Step 5: Add DMARC Record (Optional)**

1. Click **Add New Record** button
2. **Type:** Select `TXT Record`
3. **Host:** Type `_dmarc`
4. **Value:** Type `v=DMARC1; p=none;`
5. **TTL:** Leave as `Automatic`
6. Click the ✓ (checkmark) to save

---

### **Step 6: Save All Changes**

Look for a **Save All Changes** button at the bottom of the page and click it!

---

## ⏰ Wait for Propagation

**DNS changes take time to propagate:**
- Minimum: 10-30 minutes
- Maximum: 24-48 hours
- Usually: 1-2 hours

---

## ✅ Verify in Resend

After 30 minutes:

1. Go back to Resend Dashboard
2. Click on your domain (`rizzgpt.app`)
3. Click the **Restart** button (top right)
4. Resend will re-check your DNS records

**Status should change from "Failed" to "Success"** ✅

---

## 🔍 Check Your DNS Records

You can verify your records are live using these commands:

### **Check DKIM:**
```bash
dig resend._domainkey.rizzgpt.app TXT +short
```

### **Check SPF:**
```bash
dig send.rizzgpt.app TXT +short
```

### **Check MX:**
```bash
dig send.rizzgpt.app MX +short
```

Or use online tools:
- https://mxtoolbox.com/SuperTool.aspx
- https://dnschecker.org/

---

## 📸 What It Should Look Like in Namecheap

After adding all records, your **Advanced DNS** page should have:

```
┌────────────────────────────────────────────────────────────────┐
│ Type    Host                  Value                        TTL  │
├────────────────────────────────────────────────────────────────┤
│ TXT     resend._domainkey     p=MIGfMA0GCSqGSIb3DQEB...   Auto │
│ TXT     send                  v=spf1 include:amazons...   Auto │
│ MX      send                  feedback-smtp.us-east-...   Auto │
│ TXT     _dmarc                v=DMARC1; p=none;           Auto │
└────────────────────────────────────────────────────────────────┘
```

---

## ⚠️ Common Issues

### **"I don't see MX Record option"**

**Solution:** In the "Type" dropdown, scroll down! MX Record is there, it's just further down in the list.

If you truly can't find it:
- Try using the **Mail Settings** tab instead
- Or contact Namecheap support (they can add it for you)

---

### **"Records still showing as Failed"**

**Wait longer!** DNS propagation can take up to 2 hours. Then:
1. Click "Restart" in Resend dashboard
2. Or wait for automatic re-check (every 30 min)

---

### **"I added the records but Resend still says failed"**

Double-check:
1. **Host names are exact** (no extra spaces, no `.rizzgpt.app` at the end)
2. **Values are complete** (copy the FULL value from Resend)
3. **Clicked "Save All Changes"** at the bottom of Namecheap page
4. **Waited at least 30 minutes** for DNS propagation

---

## 🎯 Quick Checklist

- [ ] Login to Namecheap → Domain List → rizzgpt.app → Advanced DNS
- [ ] Add TXT record: `resend._domainkey` with DKIM value
- [ ] Add TXT record: `send` with SPF value
- [ ] Add MX record: `send` with MX server value, priority 10
- [ ] Add TXT record: `_dmarc` with DMARC policy (optional)
- [ ] Click "Save All Changes" at bottom
- [ ] Wait 30-60 minutes
- [ ] Go to Resend → Click "Restart" button
- [ ] Status should change to "Success" ✅

---

## 📧 After Setup is Complete

Once all records show "Success" in Resend:

### **For Supabase Email:**
1. Go to Supabase Dashboard
2. **Authentication** → **Email Templates**
3. **SMTP Settings** (if using custom SMTP)
4. Configure to use `send@rizzgpt.app` as sender

### **For Resend API:**
Your emails can now come from:
- `hello@rizzgpt.app`
- `info@rizzgpt.app`
- `noreply@rizzgpt.app`
- Any email `@rizzgpt.app`!

---

## ✅ You're Done!

After DNS propagation and verification, you'll be able to send professional emails from your own domain! 🎉

**Note:** This setup is ONLY for **sending** emails. If you want to **receive** emails at `info@rizzgpt.app`, that's a separate setup (requires email forwarding or email hosting).

