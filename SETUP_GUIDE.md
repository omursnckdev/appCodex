# Quick Setup Guide

This guide will help you get the Pregnancy Tracker app up and running quickly.

## Prerequisites Checklist

- [ ] Mac with macOS Ventura or later
- [ ] Xcode 15.0 or later installed
- [ ] Active Apple Developer account
- [ ] Google/Gmail account for Firebase
- [ ] Google Cloud account for Gemini API

## Step-by-Step Setup (15-20 minutes)

### 1. Firebase Setup (5 minutes)

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: "pregnancy-tracker" (or your choice)
4. Disable Google Analytics (optional)
5. Click "Create project"

#### Add iOS App

1. Click the iOS icon
2. Enter bundle ID: `com.yourcompany.pregnancytracker`
3. Download `GoogleService-Info.plist`
4. Save it to `PregnancyTracker/Resources/` (replace the template)

#### Enable Services

**Authentication:**
1. Go to Build → Authentication
2. Click "Get started"
3. Enable "Email/Password"
4. Click "Save"

**Firestore Database:**
1. Go to Build → Firestore Database
2. Click "Create database"
3. Start in "Test mode" (for development)
4. Choose a location (closest to you)
5. Click "Enable"

**Storage:**
1. Go to Build → Storage
2. Click "Get started"
3. Start in "Test mode"
4. Click "Done"

### 2. Gemini API Setup (3 minutes)

1. Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Click "Create API Key"
3. Copy the API key
4. Create `.env` file in project root:
   ```bash
   cp .env.template .env
   ```
5. Paste your API key in `.env`:
   ```
   GEMINI_API_KEY=your_api_key_here
   ```

### 3. Xcode Setup (5 minutes)

1. Open Terminal in project directory
2. Open Xcode project (create if needed):
   ```bash
   open PregnancyTracker.xcodeproj
   # or create new project and add files
   ```
3. In Xcode:
   - Select your Development Team in Signing & Capabilities
   - Update Bundle Identifier if you changed it
   - Ensure Deployment Target is iOS 17.0+

### 4. Install Dependencies (2 minutes)

The app uses Swift Package Manager. Dependencies should resolve automatically, but if not:

1. In Xcode: File → Add Package Dependencies
2. Add:
   - `https://github.com/firebase/firebase-ios-sdk.git` (version 10.20.0+)
   - `https://github.com/google/generative-ai-swift.git` (version 0.4.0+)

### 5. Build and Run (1 minute)

1. Select a simulator (iPhone 15 recommended) or your device
2. Press ⌘R or click the Play button
3. Wait for build to complete
4. App should launch in simulator/device

## Troubleshooting

### "GoogleService-Info.plist not found"
- Ensure you downloaded the file from Firebase Console
- Place it in `PregnancyTracker/Resources/`
- Remove `.template` from filename
- Add it to your Xcode project

### "API Key not configured"
- Check that `.env` file exists
- Verify `GEMINI_API_KEY` is set correctly
- No quotes around the API key
- No spaces before or after the equals sign

### Build Errors
- Clean build folder: ⌘⇧K
- Reset package cache: File → Packages → Reset Package Caches
- Restart Xcode

### Simulator Issues
- Try different simulator (iOS 17.0+)
- Reset simulator: Device → Erase All Content and Settings

### Firebase Connection Issues
- Verify `GoogleService-Info.plist` is in the project
- Check Firebase project settings
- Ensure Firebase services are enabled

## Testing the App

### Test Authentication
1. Launch app
2. Click "Sign Up"
3. Enter test email and password
4. Should proceed to onboarding

### Test Onboarding
1. After sign up, go through onboarding
2. Select a due date (future date)
3. Optionally enter baby name
4. Complete onboarding

### Test Main Features
1. **Home**: Should show pregnancy week/day
2. **Baby Development**: Browse weeks 1-40
3. **Mood Tracker**: Log a mood entry, should receive AI response
4. **Future**: Upload two photos (can use any images for testing)
5. **Profile**: View pregnancy details

## Optional: Production Setup

For production deployment:

### Firebase Security Rules

**Firestore:**
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /pregnancies/{pregnancyId} {
      allow read, write: if request.auth != null &&
        resource.data.userId == request.auth.uid;
    }
    match /moodEntries/{entryId} {
      allow read, write: if request.auth != null &&
        resource.data.userId == request.auth.uid;
    }
    match /childPredictions/{predictionId} {
      allow read, write: if request.auth != null &&
        resource.data.userId == request.auth.uid;
    }
  }
}
```

**Storage:**
```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### Secure API Keys

For production:
1. Don't commit `.env` file (it's in `.gitignore`)
2. Use Xcode build configurations
3. Consider a backend service to proxy API calls
4. Use iOS Keychain for sensitive data

## Need Help?

- Check the main [README.md](README.md) for detailed information
- Review Firebase Console for service status
- Check Xcode console for error messages
- Verify all files are properly added to Xcode target

## Next Steps

Once setup is complete:
1. Customize the app with your branding
2. Add actual 3D baby models (see README)
3. Expand daily information content
4. Integrate production image generation API
5. Add push notifications
6. Set up analytics

---

**Setup Time**: ~15-20 minutes
**Difficulty**: Intermediate
**Support**: See README.md for contact information
