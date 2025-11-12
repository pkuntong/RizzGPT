# 🔑 Generate Apple Sign-In JWT for Supabase

## 🎯 **Quick Steps**

You have:
- ✅ Key ID: `UJD92T64RK`
- ✅ Private Key (.p8 file)
- ❓ Need: **Team ID** (find it below)

---

## 📋 **Step 1: Find Your Team ID**

1. Go to: https://developer.apple.com/account
2. Look at the **top right corner**
3. You'll see your Team ID (10 characters like `ABCD123456`)
4. **Copy it** - you'll need it!

**Example locations to find Team ID:**
- Top right of Apple Developer homepage
- In your App ID details
- In your Certificates list
- Membership details page

---

## 🔧 **Step 2: Generate JWT**

### **Option A: Run the Script (Easiest)** ⭐

```bash
cd /Users/gnotnuk/Documents/RizzGPT
node generate_apple_jwt.js YOUR_TEAM_ID
```

**Replace `YOUR_TEAM_ID` with your actual Team ID!**

**Example:**
```bash
node generate_apple_jwt.js ABCD123456
```

**Output:**
```
✅ Apple Sign-In JWT Generated Successfully!

📋 Copy this ENTIRE JWT and paste into Supabase "Secret Key" field:

eyJhbGciOiJFUzI1NiIsImtpZCI6IlVKRDkyVDY0UksifQ.eyJpc3MiOiJBQkNEMTIzNDU2IiwiaWF0IjoxNzMxMzg...
[LONG STRING]

⏱️  Token expires: 2025-05-15T12:34:56.789Z
```

**Copy the entire JWT string!**

---

### **Option B: Use Online Tool**

If Node.js doesn't work, use this online tool:

1. Go to: https://jwt.io/
2. In **"ALGORITHM"** dropdown, select: **ES256**
3. In **"HEADER"**, paste:
```json
{
  "alg": "ES256",
  "kid": "UJD92T64RK"
}
```

4. In **"PAYLOAD"**, paste (replace `YOUR_TEAM_ID`):
```json
{
  "iss": "YOUR_TEAM_ID",
  "iat": 1731380000,
  "exp": 1746932000,
  "aud": "https://appleid.apple.com",
  "sub": "paukuntong.RizzGPT1"
}
```

5. In **"VERIFY SIGNATURE"**, paste:
```
-----BEGIN PRIVATE KEY-----
MIGTAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBHkwdwIBAQQgcm4lZYGB0VwWbHpB
CSCh49gPyk/Uf37MafQ/5xJLEyGgCgYIKoZIzj0DAQehRANCAARE2OwrqUClWjP1
O0OhmsnsiC2p/fhp2uCayQt7l8S40p68IsLgkmdkexrofI6zipYfOuN0TF0zFPSF
HFZT5MHu
-----END PRIVATE KEY-----
```

6. **Copy the encoded JWT** from the left side (the long string)

---

## 📝 **Step 3: Configure Supabase**

1. Go to **Supabase Dashboard** → **Authentication** → **Providers** → **Apple**
2. **Enable Provider**: Toggle ON ✅
3. Fill in:

**Client ID (Services ID)**:
```
paukuntong.RizzGPT1
```

**Secret Key** (paste the JWT you generated):
```
eyJhbGciOiJFUzI1NiIsImtpZCI6IlVKRDkyVDY0UksifQ.eyJpc3MiOiJZT1VSX1RFQU1fSUQiLCJpYXQiOjE3MzEzODAwMDAsImV4cCI6MTc0NjkzMjAwMCwiYXVkIjoiaHR0cHM6Ly9hcHBsZWlkLmFwcGxlLmNvbSIsInN1YiI6InBhdWt1bnRvbmcuUml6ekdQVDEifQ.SIGNATURE_HERE
```
(This is just an example - use YOUR generated JWT!)

**Authorized redirect URIs**:
```
paukuntong.rizzgpt://auth/callback
```

4. Click **"Save"**

---

## ✅ **Step 4: Test Apple Sign-In**

1. **Rebuild your app** (Cmd+R)
2. **Tap "Sign in with Apple"**
3. **Face ID** prompt appears
4. **Approve** → You're logged in! ✅

---

## 🔍 **Troubleshooting**

### **"Team ID not found"**
→ Go to https://developer.apple.com/account → Click "Membership" in sidebar → Team ID is shown there

### **"node: command not found"**
→ Install Node.js: https://nodejs.org/
→ OR use the online jwt.io tool instead

### **"Invalid JWT format"**
→ Make sure you copied the ENTIRE JWT (it's very long, 300+ characters)
→ No spaces or line breaks
→ Should start with `eyJ`

### **"Invalid signature"**
→ Make sure Team ID is correct
→ Make sure private key includes header/footer lines
→ Try regenerating the JWT

---

## 📊 **Your Configuration Summary**

```
Apple Sign-In Configuration
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Key ID:        UJD92T64RK
Team ID:       [YOUR_TEAM_ID - find it!]
Client ID:     paukuntong.RizzGPT1
Redirect URI:  paukuntong.rizzgpt://auth/callback

Secret Key:    [JWT generated from script or jwt.io]
```

---

## 🎯 **Quick Commands**

```bash
# Navigate to project
cd /Users/gnotnuk/Documents/RizzGPT

# Generate JWT (replace YOUR_TEAM_ID!)
node generate_apple_jwt.js YOUR_TEAM_ID

# Copy output and paste into Supabase
```

---

## 💡 **Important Notes**

1. **JWT expires in 180 days** - You'll need to regenerate it every 6 months
2. **Keep your .p8 file safe** - You can't re-download it
3. **Team ID is different from Key ID** - Don't confuse them!
4. **The JWT is very long** (300-500 characters) - make sure you copy it all

---

**Find your Team ID and run the script now!** 🚀

Once you have the JWT, paste it into Supabase and test Apple Sign-In!

