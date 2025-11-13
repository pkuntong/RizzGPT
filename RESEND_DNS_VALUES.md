# 📋 Exact DNS Values for Namecheap (from your Resend screenshots)

## ⚠️ IMPORTANT: Copy FULL Values from Resend!

The values below are truncated in the screenshots. You need to copy the COMPLETE values from Resend.

---

## 🎯 How to Get Full Values from Resend

### **For Each Record:**

1. **Click on the record** in Resend dashboard
2. Look for a **"Copy"** button or icon
3. **Click to copy the full value**
4. Then paste into Namecheap

**DO NOT type the truncated values manually!**

---

## 📧 Records to Add (Based on Your Screenshots)

### **1. DKIM Record**

```
Type:     TXT Record
Host:     resend._domainkey
Value:    p=MIGfMA0GCSqGSIb3DQEB... (COPY FULL VALUE FROM RESEND!)
TTL:      Automatic
```

**How to get full value:**
- In Resend, find the DKIM record
- Click the copy icon next to `p=MIGfMA0GCSqGSIb3DQEB...`
- Paste into Namecheap

---

### **2. SPF Record**

```
Type:     TXT Record
Host:     send
Value:    v=spf1 include:amazons... (COPY FULL VALUE FROM RESEND!)
TTL:      Automatic
```

**Full value likely looks like:**
`v=spf1 include:amazonses.com ~all`

---

### **3. MX Record**

```
Type:     MX Record
Host:     send
Value:    feedback-smtp.us-east-... (COPY FULL VALUE FROM RESEND!)
Priority: 10
TTL:      Automatic
```

**Full value likely looks like:**
`feedback-smtp.us-east-1.amazonses.com`

---

### **4. DMARC Record (Optional)**

```
Type:     TXT Record
Host:     _dmarc
Value:    v=DMARC1; p=none;
TTL:      Automatic
```

---

## 🔧 Copy Full Values in Resend

### **Method 1: Click the Record Row**

1. In Resend dashboard (your screenshots)
2. **Click on any record** (the entire row)
3. A detail view should open
4. Look for **"Copy"** button
5. Click to copy the full value

### **Method 2: Look for Copy Icons**

Some DNS values have a copy icon (📋) next to them:
- Click the icon
- Value is copied to clipboard
- Paste into Namecheap

### **Method 3: Expand Truncated Values**

- If values show `...` at the end
- Hover over them or click to see full value
- Select all text and copy

---

## ✅ Verification Checklist

After adding records to Namecheap:

### **DKIM Record:**
- [ ] Type: TXT
- [ ] Host: `resend._domainkey` (exact, no domain at end)
- [ ] Value: Starts with `p=MIG` and is VERY LONG (several hundred characters)
- [ ] Saved successfully

### **SPF Record:**
- [ ] Type: TXT
- [ ] Host: `send` (just "send", not "send.rizzgpt.app")
- [ ] Value: Starts with `v=spf1 include:`
- [ ] Saved successfully

### **MX Record:**
- [ ] Type: MX
- [ ] Host: `send`
- [ ] Value: Full Amazon SES hostname
- [ ] Priority: 10
- [ ] Saved successfully

### **DMARC Record (optional):**
- [ ] Type: TXT
- [ ] Host: `_dmarc`
- [ ] Value: `v=DMARC1; p=none;`
- [ ] Saved successfully

---

## 🎯 In Namecheap, Host Names Should Be:

```
✅ CORRECT:
- resend._domainkey
- send
- _dmarc

❌ WRONG:
- resend._domainkey.rizzgpt.app
- send.rizzgpt.app
- _dmarc.rizzgpt.app
```

**Namecheap automatically adds `.rizzgpt.app` to your Host names!**

---

## 📸 How to Find Copy Button in Resend

Look in your Resend dashboard for:

1. **Three dots menu (⋮)** next to each record → Click → "Copy Value"
2. **Copy icon (📋)** next to the value
3. **Click the record row** → Detail panel opens → Copy button
4. **Select the text** and Cmd+C / Ctrl+C

---

## ⏰ After Adding All Records

1. **Save All Changes** in Namecheap (button at bottom)
2. **Wait 30-60 minutes** for DNS to propagate
3. **Go back to Resend** → Click **"Restart"** button (top right)
4. **Check status** → Should change from "Failed" to "Success" ✅

---

## 🆘 Need Help?

If you're having trouble copying the full values:

1. Take a screenshot of the Resend page with the record expanded
2. Or check Resend documentation: https://resend.com/docs/dashboard/domains/introduction
3. Or contact Resend support - they can provide the exact values

---

## 🎉 After Setup

Once verified, your emails will come from:
- `hello@rizzgpt.app`
- `noreply@rizzgpt.app`
- `team@rizzgpt.app`

Instead of:
- `noreply@mail.app.supabase.io` ❌

Much more professional! ✅

