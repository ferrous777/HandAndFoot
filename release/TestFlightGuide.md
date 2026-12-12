# TestFlight Upload Guide for Hand & Foot

## Prerequisites

### 1. Apple Developer Account
- Ensure you have a paid Apple Developer Program membership ($99/year)
- Log into https://developer.apple.com/account/

### 2. App Store Connect Setup
1. Go to https://appstoreconnect.apple.com/
2. Click "My Apps"
3. Click the "+" button and select "New App"
4. Fill in:
   - **Platform**: iOS
   - **Name**: Hand & Foot Score Tracker
   - **Primary Language**: English
   - **Bundle ID**: Create new (e.g., com.yourname.handandfoot)
   - **SKU**: Can be the same as Bundle ID

## Xcode Configuration

### 1. Project Settings
In Xcode, select your project → Target → General tab:

- **Bundle Identifier**: Match what you created in App Store Connect
- **Version**: 1.0.0
- **Build**: 1 (increment for each upload)
- **Deployment Info**: 
  - iOS 17.0 or later recommended
  - iPhone and iPad

### 2. Signing & Capabilities
- **Team**: Select your developer team
- **Signing**: Automatic signing (recommended)
- Add capabilities if needed (this app likely doesn't need any)

### 3. Build Settings
- Set your Apple Developer Team
- Ensure "Release" configuration is selected for archive

## Archive and Upload Process

### 1. Clean Build
1. Product → Clean Build Folder (Cmd+Shift+K)
2. Close simulator if running

### 2. Archive
1. Select "Any iOS Device" as destination (not simulator)
2. Product → Archive (Cmd+Shift+B)
3. Wait for build to complete

### 3. Upload to App Store Connect
1. When archive completes, Organizer will open
2. Select your archive
3. Click "Distribute App"
4. Choose "App Store Connect"
5. Click "Upload"
6. Select "Automatically manage signing"
7. Click "Upload"

### 4. Processing
- Upload takes 5-30 minutes
- You'll get email confirmation when processing completes
- Build will appear in App Store Connect → TestFlight

## App Store Connect Configuration

### 1. App Information
- **App Name**: Hand & Foot Score Tracker
- **Subtitle**: Keep score for the classic card game
- **Category**: Games
- **Content Rights**: Check if you own rights

### 2. Pricing and Availability
- **Price**: Free (or set price)
- **Availability**: All territories

### 3. App Privacy
- Click "Get Started" under App Privacy
- Answer questions about data collection:
  - This app likely collects no personal data
  - Answer "No" to most questions unless you're tracking analytics

### 4. TestFlight
Once your build processes:
1. Go to TestFlight tab
2. Select your build
3. Add "What to Test" notes for testers
4. Add internal testers (your email)
5. Click "Save"

## Common Issues & Solutions

### Build Errors
- **Code signing issues**: Check Team selection and certificates
- **Missing icons**: Ensure all required app icon sizes are present
- **Deployment target**: Make sure it's set appropriately

### Upload Issues
- **Invalid binary**: Usually signing or missing metadata
- **Missing compliance**: Add export compliance info if prompted

### App Review Preparation
- Add app description, keywords, screenshots
- Prepare for app review (usually takes 24-48 hours for TestFlight)

## Next Steps After Upload

1. **Internal Testing**: Test with your Apple ID
2. **External Testing**: Add external testers (up to 10,000)
3. **App Store Submission**: When ready, submit for App Store review

## Screenshots Needed
You'll need screenshots for App Store:
- iPhone 6.7" (iPhone 15 Pro Max) - Required
- iPhone 6.1" (iPhone 15 Pro) - Required  
- iPad Pro (6th gen) 12.9" - Required
- iPad Pro (6th gen) 11" - Optional

Take screenshots showing:
1. Main scoring interface
2. Player setup screen
3. Settings screen
4. Game results/leaderboard