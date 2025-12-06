# Required App Store Connect Fields

Based on the errors shown in App Store Connect, the following fields need to be completed. Some can be set via Fastlane, others must be set manually in the web interface.

## ✅ Can be Set via Fastlane (Already Done)

- ✅ App Name
- ✅ Subtitle  
- ✅ Description
- ✅ Keywords

## ⚠️ Needs to be Set Manually in App Store Connect

These fields cannot be set via the App Store Connect API and must be configured in the web interface:

### 1. Support URL
**Location:** App Store Connect → Your App → App Store → Version → English (U.S.) → Support URL

**Action:** Enter your support URL in the web interface (e.g., `https://yourwebsite.com/support`)

### 2. Privacy Policy URL  
**Location:** App Store Connect → Your App → App Privacy

**Action:** 
- Go to App Privacy section
- Click "Edit" 
- Enter your Privacy Policy URL
- Complete the privacy questionnaire

### 3. Content Rights Information
**Location:** App Store Connect → Your App → App Information → Content Rights

**Action:**
- Indicate if your app uses third-party content
- Provide required rights information

### 4. Contact Information
**Location:** App Store Connect → Your App → App Store → Version → Contact Information

**Action:**
- Enter First Name
- Enter Last Name  
- Enter Phone Number
- Enter Email Address
- Optionally add Demo Account credentials
- Add Notes for reviewers (optional but helpful)

You can also add this to Fastlane metadata files, but it may not upload automatically:
- `fastlane/metadata/en-US/review_information/first_name.txt`
- `fastlane/metadata/en-US/review_information/last_name.txt`
- `fastlane/metadata/en-US/review_information/phone_number.txt`
- `fastlane/metadata/en-US/review_information/email_address.txt`
- `fastlane/metadata/en-US/review_information/demo_user.txt`
- `fastlane/metadata/en-US/review_information/notes.txt`

### 5. Build Selection
**Location:** App Store Connect → Your App → App Store → Version → Build

**Action:**
- Click "+" next to Build
- Select your uploaded build
- This must be done after uploading a binary

### 6. App Privacy Practices
**Location:** App Store Connect → Your App → App Privacy

**Action:**
- An Admin user must complete the App Privacy questionnaire
- Answer questions about data collection, tracking, etc.
- This is based on your `PrivacyInfo.xcprivacy` file and app behavior

## Quick Checklist

- [ ] Set Support URL in App Store Connect web interface
- [ ] Complete Privacy Policy URL in App Privacy section
- [ ] Complete Content Rights Information in App Information
- [ ] Fill in Contact Information in version settings
- [ ] Select a build for the version
- [ ] Complete App Privacy practices questionnaire (Admin required)

Once all these are completed, you should be able to submit for review!

