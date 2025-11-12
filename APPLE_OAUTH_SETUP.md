# 🍎 Apple Sign-In OAuth Setup for Supabase

## 📋 **Quick Summary**

**Client ID**: `paukuntong.RizzGPT1` (your Bundle ID)
**Secret Key**: Generate from Apple Developer Console (steps below)

---

## 🔑 **Step 1: Get Your Client ID**

✅ **Already done!** Your Client ID is your Bundle ID:
```
paukuntong.RizzGPT1
```

---

## 🔐 **Step 2: Generate Secret Key**

### **A. Go to Apple Developer**
1. Go to: https://developer.apple.com/account/resources/authkeys/list
2. Sign in with your Apple Developer account

### **B. Create a New Key**
1. Click **"+"** (Create a new key)
2. **Key Name**: `RizzGPT Supabase Auth` (or any name you want)
3. **Check the box**: ☑️ **Sign in with Apple**
4. Click **"Configure"** next to Sign in with Apple

### **C. Configure the Key**
1. **Primary App ID**: Select `paukuntong.RizzGPT1`
2. Click **"Save"**
3. Click **"Continue"**
4. Click **"Register"**

### **D. Download the Key**
1. **IMPORTANT**: Click **"Download"**
   - You can only download this ONCE
   - File will be named like: `AuthKey_XXXXXXXXXX.p8`
   - Save it somewhere safe!

2. **Note the Key ID** (shows on screen):
   - Example: `XXXXXXXXXX` (10 characters)
   - You'll need this!

3. **Note your Team ID**:
   - Top right of Apple Developer page
   - Example: `YYYYYYYYYY` (10 characters)
   - You'll need this too!

---

## 🔧 **Step 3: Convert .p8 Key to Secret**

Apple gives you a `.p8` file, but Supabase needs it in a specific format.

### **Option A: Use Supabase's Tool (Easiest)** ⭐

1. Go to your Supabase Dashboard
2. **Authentication** → **Providers** → **Apple**
3. Click **"Enable Provider"**
4. You'll see fields for:
   - **Client ID** (Services ID)
   - **Secret Key**
   - **Authorized redirect URIs**

5. Supabase will show a tool to convert your `.p8` file
   - OR paste the `.p8` content directly

### **Option B: Manual Conversion**

If you need to generate the JWT manually:

```bash
# Install required tool (if not already installed)
npm install -g jsonwebtoken

# Or use this online tool:
# https://jwt.io/
```

You need to create a JWT with:
- **Header**:
  ```json
  {
    "alg": "ES256",
    "kid": "YOUR_KEY_ID"
  }
  ```
- **Payload**:
  ```json
  {
    "iss": "YOUR_TEAM_ID",
    "iat": <current_timestamp>,
    "exp": <expiration_timestamp>,
    "aud": "https://appleid.apple.com",
    "sub": "paukuntong.RizzGPT1"
  }
  ```
- **Signature**: Sign with your `.p8` private key

**But honestly, just use Supabase's built-in tool!** ✅

---

## 📝 **Step 4: Configure Supabase**

### **In Supabase Dashboard:**

1. Go to **Authentication** → **Providers**
2. Find **Apple** and click to expand
3. **Enable Provider**: Toggle ON ✅
4. Fill in:

   **Client ID (Services ID)**:
   ```
   paukuntong.RizzGPT1
   ```

   **Secret Key**:
   ```
   [Paste the content from your .p8 file]
   OR
   [Use Supabase's converter tool]
   ```

   **Authorized redirect URIs**:
   ```
   paukuntong.rizzgpt://auth/callback
   ```

5. Click **"Save"**

---

## 📱 **Step 5: Verify Your iOS App**

Your app already has this configured in `RizzGPTApp.swift`:

```swift
.onOpenURL { url in
    // Handle Apple Sign-In callback
    Task {
        await authService.handleOAuthCallback(url)
    }
}
```

And in your `Info.plist` / `RizzGPT.entitlements`:
```xml
<key>com.apple.developer.applesignin</key>
<array>
    <string>Default</string>
</array>
```

✅ **This is already set up!**

---

## 🧪 **Step 6: Test Apple Sign-In**

1. **Rebuild your app** (Cmd+R)
2. Tap **"Sign in with Apple"** button
3. **Face ID / Touch ID** prompt appears
4. Approve → Should log you in! ✅

### **Expected Console Output:**
```
[AuthService.swift] 🍎 Starting Apple Sign In...
[AuthService.swift] ✅ Apple ID credential received
[AuthService.swift] 📧 Email: your@email.com
[AuthService.swift] ✅ Successfully signed in with Apple
```

---

## ❓ **FAQ**

### **Q: Where do I find my Team ID?**
A: Top right of Apple Developer Console, or in your App ID configuration

### **Q: Where do I find my Key ID?**
A: After creating the key, it's shown on the download page (10-character string)

### **Q: I lost my .p8 file!**
A: You can't re-download it. You need to:
1. Revoke the old key
2. Create a new key
3. Download the new .p8 file immediately

### **Q: Can I use the same key for multiple apps?**
A: Yes! One key can be used for all your Apple Sign-In integrations

### **Q: What's the difference between Client ID and App ID?**
A: 
- **Client ID / Services ID**: Used for web/server auth (in this case, your Bundle ID)
- **App ID**: Used for native iOS auth (also your Bundle ID)
- For Supabase, use your **Bundle ID** as the Client ID

---

## 🎯 **Quick Checklist**

Before testing, make sure:
- [ ] Created `.p8` key in Apple Developer
- [ ] Downloaded `.p8` file (keep it safe!)
- [ ] Noted Key ID (10 characters)
- [ ] Noted Team ID (10 characters)
- [ ] Enabled Apple provider in Supabase
- [ ] Added Client ID: `paukuntong.RizzGPT1`
- [ ] Added Secret Key (from .p8 file)
- [ ] Added redirect URI: `paukuntong.rizzgpt://auth/callback`
- [ ] Saved configuration in Supabase
- [ ] Rebuilt iOS app

---

## 🚀 **Summary**

**Supabase Apple Provider Settings:**

```
Provider: Apple ✅ ENABLED

Client ID (Services ID):
paukuntong.RizzGPT1

Secret Key:
[Content from your AuthKey_XXXXXXXXXX.p8 file]

Authorized redirect URIs:
paukuntong.rizzgpt://auth/callback
```

---

**Now go to Apple Developer and generate that .p8 key!** 🍎

https://developer.apple.com/account/resources/authkeys/list

