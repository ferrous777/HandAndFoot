# App Store Connect API Key Setup

Fastlane needs authentication to upload metadata. The recommended method is using an **App Store Connect API Key**.

## Steps to Create an API Key

1. **Go to App Store Connect**
   - Visit: https://appstoreconnect.apple.com
   - Sign in with your Apple ID

2. **Navigate to Users and Access**
   - Click "Users and Access" in the top navigation
   - Select the "Keys" tab

3. **Create a New API Key**
   - Click the "+" button to create a new key
   - Enter a name (e.g., "Fastlane API Key")
   - Select access level: **App Manager** or **Admin** (recommended)
   - Click "Generate"

4. **Download the Key**
   - **Important:** Download the `.p8` file immediately (you can only download it once!)
   - Note the **Key ID** (shown on the page)
   - Note the **Issuer ID** (shown at the top of the Keys page)

5. **Save the Key File**
   - Place the `.p8` file in your project directory (e.g., `AuthKey_XXXXXXXX.p8`)
   - **DO NOT commit this file to git** (it's already in `.gitignore`)

## Configure Fastlane to Use the API Key

### Option 1: Update Appfile (Recommended)

Edit `fastlane/Appfile` and uncomment/add:

```ruby
api_key_path("./AuthKey_XXXXXXXX.p8")
app_store_connect_api_key(
  key_id: "YOUR_KEY_ID",
  issuer_id: "YOUR_ISSUER_ID",
  key_filepath: "./AuthKey_XXXXXXXX.p8"
)
```

### Option 2: Use Environment Variables

Set these in your shell or `.env` file:

```bash
export APP_STORE_CONNECT_API_KEY_KEY_ID="YOUR_KEY_ID"
export APP_STORE_CONNECT_API_KEY_ISSUER_ID="YOUR_ISSUER_ID"
export APP_STORE_CONNECT_API_KEY_KEY_FILEPATH="./AuthKey_XXXXXXXX.p8"
```

### Option 3: Pass Directly to Fastlane

You can also pass credentials directly when running:

```bash
fastlane ios update_metadata \
  --app_store_connect_api_key_key_id "YOUR_KEY_ID" \
  --app_store_connect_api_key_issuer_id "YOUR_ISSUER_ID" \
  --app_store_connect_api_key_key_filepath "./AuthKey_XXXXXXXX.p8"
```

## Alternative: Use Apple ID (Less Secure)

If you prefer using your Apple ID instead:

1. Create an app-specific password:
   - Go to https://appleid.apple.com
   - Sign in → Security → App-Specific Passwords
   - Generate a new password for "Fastlane"

2. Set environment variables:
   ```bash
   export FASTLANE_USER="your-apple-id@example.com"
   export FASTLANE_PASSWORD="your-app-specific-password"
   ```

## Testing Authentication

Once configured, test with:

```bash
fastlane ios update_metadata
```

You should see it successfully authenticate and upload metadata!

