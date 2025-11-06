# Creating the Xcode Project

Since Xcode project files (`.xcodeproj`) are complex binary/XML structures, you'll need to create the project manually in Xcode. Follow these steps:

## Option 1: Create New Xcode Project (Recommended)

### Step 1: Create Project
1. Open Xcode
2. File → New → Project
3. Choose "iOS" → "App"
4. Click "Next"

### Step 2: Configure Project
- **Product Name**: PregnancyTracker
- **Team**: Select your development team
- **Organization Identifier**: com.yourcompany (or your domain)
- **Bundle Identifier**: com.yourcompany.pregnancytracker
- **Interface**: SwiftUI
- **Language**: Swift
- **Storage**: None
- **Include Tests**: Optional (recommended)

### Step 3: Add Source Files
1. Delete the default `ContentView.swift` and `PregnancyTrackerApp.swift` if created
2. Drag all folders from the cloned repository into Xcode:
   - Right-click on project in navigator
   - Add Files to "PregnancyTracker"
   - Select the `PregnancyTracker` folder
   - Check "Create groups"
   - Check target membership
   - Click "Add"

### Step 4: Configure Build Settings
1. Select project in navigator
2. Select "PregnancyTracker" target
3. **General** tab:
   - Deployment Target: iOS 17.0
   - Display Name: Journey Together
   - Bundle Identifier: (verify correct)

4. **Signing & Capabilities**:
   - Automatically manage signing: ✓
   - Team: Select your team

### Step 5: Add Package Dependencies
1. File → Add Package Dependencies
2. Add Firebase:
   - URL: `https://github.com/firebase/firebase-ios-sdk.git`
   - Dependency Rule: Up to Next Major Version: 10.20.0
   - Add to Target: PregnancyTracker
   - Select:
     - FirebaseAuth
     - FirebaseFirestore
     - FirebaseStorage

3. Add Google Generative AI:
   - URL: `https://github.com/google/generative-ai-swift.git`
   - Dependency Rule: Up to Next Major Version: 0.4.0
   - Add to Target: PregnancyTracker
   - Select:
     - GoogleGenerativeAI

### Step 6: Add Configuration Files
1. Add `GoogleService-Info.plist`:
   - Drag your downloaded file into project
   - Target membership: PregnancyTracker
   - **Important**: Make sure it's at root level of project

2. Verify `Info.plist` is properly configured
   - Should already be added from source files
   - Check for photo library permissions

### Step 7: Configure Scheme
1. Product → Scheme → Edit Scheme
2. Run → Info:
   - Build Configuration: Debug
3. Run → Options:
   - Language: System Language
   - Region: System Region

## Option 2: Use Swift Package

Alternatively, you can use the provided `Package.swift` file:

```bash
# From project directory
swift build  # Verify package compiles
```

Then create an Xcode project that uses this package.

## File Structure in Xcode

After adding files, your Xcode project navigator should look like:

```
PregnancyTracker
├── PregnancyTrackerApp.swift
├── ContentView.swift
├── Config
│   ├── AppState.swift
│   └── Configuration.swift
├── Models
│   ├── User.swift
│   ├── Pregnancy.swift
│   ├── DailyInfo.swift
│   ├── MoodEntry.swift
│   └── ChildPrediction.swift
├── Services
│   ├── FirebaseAuthService.swift
│   ├── FirestoreService.swift
│   ├── FirebaseStorageService.swift
│   └── GeminiService.swift
├── ViewModels
│   ├── AuthenticationViewModel.swift
│   ├── PregnancyViewModel.swift
│   ├── MoodViewModel.swift
│   └── ChildPredictionViewModel.swift
├── Views
│   ├── Authentication
│   │   └── AuthenticationView.swift
│   ├── Onboarding
│   │   └── OnboardingView.swift
│   ├── Home
│   │   ├── HomeView.swift
│   │   └── DailyDetailView.swift
│   ├── BabyDevelopment
│   │   └── BabyDevelopmentView.swift
│   ├── Mood
│   │   ├── MoodTrackerView.swift
│   │   └── AddMoodView.swift
│   ├── ChildPrediction
│   │   └── ChildPredictionView.swift
│   ├── Profile
│   │   └── ProfileView.swift
│   ├── Components
│   │   ├── CustomButton.swift
│   │   ├── CustomTextField.swift
│   │   └── ProgressCard.swift
│   └── MainTabView.swift
├── Utilities
│   └── Theme.swift
├── Resources
│   ├── GoogleService-Info.plist
│   └── GoogleService-Info.plist.template
├── Info.plist
└── Assets.xcassets (will be created by Xcode)
```

## Important Notes

### Target Membership
Ensure ALL Swift files have target membership for "PregnancyTracker":
1. Select file in navigator
2. File Inspector (right panel)
3. Check "PregnancyTracker" under Target Membership

### Info.plist
The `Info.plist` should already be configured with:
- Photo library usage description
- Camera usage description
- Launch screen configuration

### GoogleService-Info.plist
- **MUST** download your own from Firebase Console
- Replace the template file
- Remove `.template` from filename
- Ensure it's added to project target

### Build Settings
If you encounter issues:
1. Build Settings → Swift Compiler - Language
   - Swift Language Version: Swift 5
2. Build Settings → Deployment
   - iOS Deployment Target: 17.0

## Verify Setup

Run these checks:

### 1. Build succeeds
```
⌘B (Command + B)
```
Should compile without errors

### 2. All files imported
Check File Inspector for each file - should show target membership

### 3. Packages resolved
- File → Packages → Resolve Package Versions
- Should show Firebase and GoogleGenerativeAI

### 4. Simulator runs
- Select simulator
- ⌘R (Command + R)
- App should launch

## Common Issues

### "Module not found"
- Check Package Dependencies are added
- Clean build folder (⌘⇧K)
- Reset package cache

### "GoogleService-Info.plist not found"
- Verify file is in project
- Check target membership
- Ensure filename is exact (no .template)

### "Cannot find type"
- Verify all Swift files have target membership
- Check for typos in imports
- Clean and rebuild

### Signing Issues
- Select your team in Signing & Capabilities
- May need to change bundle identifier if taken
- Ensure certificates are valid

## Additional Configuration

### App Icons
1. Create app icon (1024x1024px)
2. Drag to Assets.xcassets → AppIcon

### Launch Screen
Configured in Info.plist with:
- Background color
- Icon image

### Capabilities
May need to add:
- Push Notifications (for future feature)
- Background Modes (for future feature)

## Testing Checklist

Before running:
- [ ] All files added to project
- [ ] Target membership set correctly
- [ ] Package dependencies resolved
- [ ] GoogleService-Info.plist configured
- [ ] Team selected for signing
- [ ] Deployment target set to iOS 17.0
- [ ] Build succeeds (⌘B)

## Running the App

1. Select simulator: iPhone 15 (recommended) or iPhone 15 Pro
2. Press ⌘R or click Play button
3. First launch may take 1-2 minutes
4. App should show authentication screen

---

**Need Help?**
- Check Xcode console for errors
- Review Build Log for specific issues
- Ensure all prerequisites are met (see SETUP_GUIDE.md)
