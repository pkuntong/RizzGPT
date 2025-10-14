# RizzGPT Testing Guide

## Pre-Launch Testing Checklist

### ✅ Feature Testing

#### 1. Onboarding Flow
- [ ] All 5 onboarding pages display correctly
- [ ] Page transitions are smooth
- [ ] Dot indicators update correctly
- [ ] "Get Started" button completes onboarding
- [ ] User goal selection saves to UserDefaults
- [ ] Onboarding doesn't show again after completion

#### 2. Profile Optimizer
- [ ] Photo picker opens and allows selection
- [ ] Can select up to 6 photos
- [ ] Photos display in grid correctly
- [ ] Bio editor accepts text input
- [ ] Character count shows correctly (500 max)
- [ ] "Analyze Profile" button triggers loading state
- [ ] Profile score displays with animation
- [ ] Feedback cards show meaningful content
- [ ] Improvements section displays suggestions
- [ ] Dark mode renders correctly

#### 3. Conversation Starter Tool
- [ ] Name and interests input fields work
- [ ] All 7 attention grabber categories are selectable
- [ ] Selected category highlights properly
- [ ] "Generate" button triggers loading animation
- [ ] 3-5 openers appear after generation
- [ ] Success rates display (60-90% range)
- [ ] Copy button copies text to clipboard
- [ ] Heart icon adds/removes from favorites
- [ ] Favorites section shows saved openers
- [ ] Generated openers include match name

#### 4. Chat Assistant
- [ ] Conversation text editor accepts multi-line input
- [ ] All 4 context options are selectable
- [ ] All 4 tone options are selectable
- [ ] "Generate Responses" button disabled when text empty
- [ ] Loading state shows during generation
- [ ] Conversation insights appear
- [ ] 3 response suggestions display
- [ ] Each response shows tone emoji and success rate
- [ ] Copy button works for each response
- [ ] Responses match selected tone and context

#### 5. Dating Strategy View
- [ ] Assessment prompt appears for first-time users
- [ ] "Start Assessment" opens questionnaire
- [ ] Progress bar updates correctly (1/3, 2/3, 3/3)
- [ ] Question text displays clearly
- [ ] All answer options are clickable
- [ ] Assessment completes after 3 questions
- [ ] Dashboard appears after completion
- [ ] All 4 tabs (Overview, Tips, Goals, Achievements) work
- [ ] User profile info displays correctly
- [ ] Success score circle animates
- [ ] Quick action cards are visible
- [ ] Tips filter by category correctly
- [ ] Goals show progress bars
- [ ] Achievements display unlock status
- [ ] Refresh button allows retaking assessment

#### 6. In-App Purchases
- [ ] Paywall opens from premium features
- [ ] Both subscription options display
- [ ] Monthly: $19.99/month shows correctly
- [ ] Yearly: $199.99/year shows "Save 50%"
- [ ] "Most Popular" badge on yearly plan
- [ ] Selection highlights chosen plan
- [ ] "Subscribe Now" button is enabled
- [ ] Purchase flow opens App Store sheet
- [ ] "Restore Purchases" works for existing subscribers
- [ ] Premium status updates after purchase
- [ ] Terms and Privacy links are present

### ✅ Edge Case Testing

#### Network Conditions
- [ ] App functions offline (shows cached data)
- [ ] Graceful error messages when API fails
- [ ] Loading states timeout appropriately
- [ ] Retry mechanisms work for failed requests

#### Data Persistence
- [ ] Favorites persist after app restart
- [ ] User profile saves correctly
- [ ] Onboarding completion persists
- [ ] Assessment answers save to @AppStorage
- [ ] Premium status persists after purchase

#### Device Compatibility
- [ ] Works on iPhone 15 Pro Max
- [ ] Works on iPhone SE (small screen)
- [ ] Works on iPad (if supported)
- [ ] Portrait and landscape modes
- [ ] Safe area insets respected
- [ ] Notch/Dynamic Island handling

#### Accessibility
- [ ] VoiceOver reads all UI elements
- [ ] Dynamic Type scales text properly
- [ ] Color contrast meets WCAG standards
- [ ] Interactive elements have accessibility labels
- [ ] Buttons have accessibility hints

### ✅ Performance Testing

- [ ] App launches in <3 seconds
- [ ] Animations are smooth (60fps)
- [ ] Memory usage is reasonable (<150MB)
- [ ] No memory leaks during extended use
- [ ] Scrolling is smooth in all lists
- [ ] Image loading doesn't block UI

### ✅ Subscription Testing (Sandbox)

1. **Set up sandbox tester in App Store Connect**
2. **Sign out of real Apple ID in Settings > App Store**
3. **Test monthly subscription**:
   - [ ] Purchase completes
   - [ ] Premium features unlock
   - [ ] Receipt validates
   - [ ] Subscription appears in Settings
4. **Test yearly subscription**:
   - [ ] Purchase completes
   - [ ] Premium features unlock
   - [ ] Savings message displays
5. **Test restore purchases**:
   - [ ] Delete and reinstall app
   - [ ] Tap "Restore Purchases"
   - [ ] Premium status restores
6. **Test subscription renewal** (in sandbox, renewals happen every 5 minutes)
   - [ ] Auto-renewal works
   - [ ] Premium stays active
7. **Test cancellation**:
   - [ ] Cancel in Settings
   - [ ] Premium remains until period ends
   - [ ] App handles expired subscription

### ✅ App Store Screenshot Requirements

#### iPhone 6.7" Display (iPhone 15 Pro Max) - REQUIRED
- [ ] Screenshot 1: Conversation Starter Tool in action
- [ ] Screenshot 2: Profile Optimizer with results
- [ ] Screenshot 3: Chat Assistant with responses
- [ ] Screenshot 4: Dating Strategy dashboard
- [ ] Screenshot 5: Achievement/success screen

#### iPhone 6.5" Display (iPhone 14 Plus) - REQUIRED
- [ ] All 5 screenshots at 1284 x 2778 pixels

#### iPhone 5.5" Display (iPhone 8 Plus) - OPTIONAL
- [ ] All 5 screenshots at 1242 x 2208 pixels

#### iPad Pro 12.9" Display - IF iPad supported
- [ ] All 5 screenshots at 2048 x 2732 pixels

### ✅ App Preview Video (Optional but Recommended)

**15-30 second video showing**:
1. Opening with logo animation (2s)
2. Conversation starter generation (5s)
3. Profile optimization results (5s)
4. Chat assistant in action (5s)
5. Dating strategy dashboard (5s)
6. Success/achievement celebration (3s)

**Technical Requirements**:
- Resolution: 1080 x 1920 (portrait)
- Format: .mov, .m4v, or .mp4
- Max file size: 500 MB
- Frame rate: 30 fps

### ✅ Privacy & Legal Compliance

#### Privacy Policy Must Cover:
- [ ] What data is collected (profile info, photos, conversations)
- [ ] How data is used (AI analysis, personalization)
- [ ] Data storage and security (encryption, cloud storage)
- [ ] Third-party services (OpenAI/Anthropic APIs)
- [ ] User rights (access, deletion, portability)
- [ ] Cookie/tracking disclosure
- [ ] Children's privacy (must be 17+)
- [ ] GDPR compliance (if targeting EU)
- [ ] CCPA compliance (if targeting California)

#### Terms of Service Must Cover:
- [ ] Age requirement (17+)
- [ ] Acceptable use policy
- [ ] Subscription terms and auto-renewal
- [ ] Refund policy
- [ ] Disclaimer (dating advice, not guaranteed results)
- [ ] Limitation of liability
- [ ] Account termination conditions
- [ ] Intellectual property rights

#### App Review Notes
```
This app is an AI-powered dating coach that helps users:
1. Generate personalized conversation starters
2. Optimize their dating profiles with feedback
3. Get response suggestions for conversations
4. Learn dating strategies and tips

Demo Account:
Email: demo@rizzgpt.app
Password: DemoPassword123!

Test Credit Card (Sandbox):
Use any test card from App Store Connect sandbox

Premium Features:
Tap any premium feature → Paywall appears → Select subscription → Test purchase

AI Responses:
The app uses OpenAI GPT-4 for personalized suggestions. In this build, we're using template-based responses for review. Production version will use live API calls.

Privacy:
- No personal data is collected without consent
- All data is encrypted
- Users can delete their data anytime
- Privacy policy: https://rizzgpt.app/privacy

This app is strictly for dating advice and coaching. It does not facilitate direct connections between users.
```

### ✅ Final Checks Before Submission

- [ ] App icon uploaded (1024x1024)
- [ ] All required screenshots uploaded
- [ ] App description compelling and accurate
- [ ] Keywords optimized (100 character limit)
- [ ] Pricing set correctly in all regions
- [ ] Subscription groups configured
- [ ] Privacy policy URL working
- [ ] Terms of service URL working
- [ ] Support URL working
- [ ] Age rating set to 17+
- [ ] Content rights declared
- [ ] Export compliance answered
- [ ] App review information complete
- [ ] Demo account credentials provided
- [ ] Contact information current

### ✅ Post-Submission Monitoring

**First 24 Hours**:
- [ ] Monitor "Waiting for Review" status
- [ ] Check email for rejection reasons
- [ ] Be ready to respond to questions
- [ ] Have updated build ready if needed

**First Week After Approval**:
- [ ] Monitor crash reports in Xcode Organizer
- [ ] Check App Store reviews daily
- [ ] Respond to negative reviews
- [ ] Monitor subscription conversion rate
- [ ] Track download numbers
- [ ] Check payment processing

**First Month**:
- [ ] Analyze user feedback themes
- [ ] Identify most-used features
- [ ] Track retention (Day 1, Day 7, Day 30)
- [ ] Calculate LTV (Lifetime Value)
- [ ] Monitor churn rate
- [ ] Plan feature updates based on data

## Testing Devices Recommended

**Minimum Test Matrix**:
1. iPhone 15 Pro Max (latest large)
2. iPhone SE 3rd gen (smallest screen)
3. iPhone 13 (middle size, common)
4. iPad (if supporting iPad)

**iOS Versions**:
- iOS 17.x (latest)
- iOS 16.x (minimum supported)

## Common Issues to Watch For

1. **Memory leaks**: Watch for increasing memory during extended use
2. **Keyboard covering inputs**: Ensure text fields scroll into view
3. **Safe area issues**: Check on notched and non-notched devices
4. **Dark mode inconsistencies**: Test every screen in dark mode
5. **Haptic feedback**: Verify haptics work but aren't excessive
6. **Animation performance**: Ensure smooth 60fps
7. **Subscription status**: Verify premium unlocks immediately
8. **Offline behavior**: App shouldn't crash without internet

## Bug Tracking Template

When you find bugs, document them:

```
**Bug Title**: [Brief description]
**Severity**: Critical/High/Medium/Low
**Steps to Reproduce**:
1.
2.
3.

**Expected**: [What should happen]
**Actual**: [What actually happens]
**Device**: [iPhone model, iOS version]
**Screenshots**: [Attach if relevant]
**Workaround**: [If any]
```

## Performance Benchmarks

Target metrics:
- **App launch**: < 3 seconds cold, < 1 second warm
- **Screen transitions**: < 300ms
- **API responses**: < 2 seconds
- **Image loading**: < 500ms
- **Animation frame rate**: 60fps minimum
- **Memory usage**: < 150MB normal, < 300MB peak
- **Battery drain**: < 5% per 30 minutes active use

---

**Remember**: Better to find bugs now than after launch! Take your time testing thoroughly.
