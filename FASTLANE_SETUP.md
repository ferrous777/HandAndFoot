# Fastlane Setup Guide

Fastlane has been configured for managing App Store Connect metadata for the Hand & Foot app.

## Quick Start

### 1. Install Fastlane

Using Bundler (recommended):
```bash
bundle install
```

Or install directly:
```bash
sudo gem install fastlane
```

### 2. Authenticate with App Store Connect

You have two options:

#### Option A: App Store Connect API Key (Recommended)
1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Navigate to Users and Access > Keys
3. Create a new API key with App Manager or Admin access
4. Download the `.p8` key file
5. Note the Key ID and Issuer ID

Then update `fastlane/Appfile` or set environment variables:
```bash
export APP_STORE_CONNECT_API_KEY_KEY_ID="your-key-id"
export APP_STORE_CONNECT_API_KEY_ISSUER_ID="your-issuer-id"
export APP_STORE_CONNECT_API_KEY_KEY_FILEPATH="./AuthKey_XXXXX.p8"
```

#### Option B: Apple ID Credentials
```bash
export FASTLANE_USER="your-apple-id@example.com"
export FASTLANE_PASSWORD="your-app-specific-password"
```

**Note:** For Apple ID, you'll need to create an app-specific password:
1. Go to appleid.apple.com
2. Sign in with your Apple ID
3. Go to Security > App-Specific Passwords
4. Create a new password for Fastlane

### 3. Upload Metadata to App Store Connect

Update only metadata (without screenshots):
```bash
bundle exec fastlane ios update_metadata
```

Upload metadata and screenshots:
```bash
bundle exec fastlane ios upload_metadata
```

Upload only screenshots:
```bash
bundle exec fastlane ios upload_screenshots
```

## Editing Metadata

All App Store metadata is in text files at:
```
fastlane/metadata/en-US/
```

### Key Files:
- `name.txt` - App name (30 chars max) - Currently: "Hand & Foot"
- `subtitle.txt` - App subtitle (30 chars max)
- `description.txt` - Full description (4000 chars max)
- `keywords.txt` - Comma-separated keywords (100 chars max)
- `release_notes.txt` - What's new in this version
- `promotional_text.txt` - Promotional text (170 chars max)

### Example: Update Description
1. Edit `fastlane/metadata/en-US/description.txt`
2. Save the file
3. Run: `bundle exec fastlane ios update_metadata`

## Adding Screenshots

1. Create device-specific directories:
```bash
mkdir -p fastlane/metadata/en-US/screenshots/iPhone\ 6.7\"\ Display
mkdir -p fastlane/metadata/en-US/screenshots/iPad\ Pro\ \(12.9-inch\)
```

2. Add screenshots with numbered filenames:
```
01_title_screen.png
02_score_entry.png
03_player_setup.png
```

3. Upload:
```bash
bundle exec fastlane ios upload_screenshots
```

## Available Commands

| Command | Description |
|---------|-------------|
| `bundle exec fastlane ios update_metadata` | Upload metadata only |
| `bundle exec fastlane ios upload_screenshots` | Upload screenshots only |
| `bundle exec fastlane ios upload_metadata` | Upload metadata + screenshots |
| `bundle exec fastlane ios submit_for_review` | Upload and submit for review |

## Current Configuration

- **Bundle ID:** `com.psion.Hand-and-Foot`
- **Team ID:** `W7FK5D2TK7`
- **App Name:** Hand & Foot
- **Metadata Language:** English (US)

## Troubleshooting

### Authentication Issues
- Ensure your API key has proper permissions
- Check that environment variables are set correctly
- For Apple ID, make sure you're using an app-specific password, not your regular password

### Metadata Upload Fails
- Check that all required metadata files exist
- Ensure text files don't exceed character limits
- Verify bundle ID matches your App Store Connect app

### Screenshot Issues
- Ensure screenshots are in correct directories
- Check screenshot dimensions match device requirements
- Verify file naming follows the pattern: `01_name.png`, `02_name.png`, etc.

## Next Steps

1. Install Fastlane: `bundle install`
2. Set up authentication (API key or Apple ID)
3. Review and edit metadata files as needed
4. Add screenshots to the screenshots directories
5. Upload metadata: `bundle exec fastlane ios update_metadata`

For more information, see the [Fastlane documentation](https://docs.fastlane.tools).

