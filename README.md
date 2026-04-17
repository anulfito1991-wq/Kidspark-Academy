# ⭐ KidSpark Academy

**A safe, offline educational iOS app for children ages 4–13.**

[![Platform](https://img.shields.io/badge/platform-iOS%2017%2B-blue)](https://developer.apple.com)
[![Swift](https://img.shields.io/badge/Swift-5.9%2B-orange)](https://swift.org)
[![COPPA](https://img.shields.io/badge/COPPA-Compliant-green)](https://docs/privacy-policy.html)
[![Ads](https://img.shields.io/badge/Ads-None%20Ever-brightgreen)](https://docs/privacy-policy.html)

---

## About

KidSpark Academy is a fully offline, ad-free educational app covering **English** and **Math**
for children aged 4–13 across three age tiers:

| Tier | Ages | Focus |
|------|------|-------|
| ⚡ Spark Starters   | 4–6  | Phonics, counting, shapes |
| 💜 Junior Learners  | 7–9  | Reading, multiplication, fractions |
| 🏆 Academy Scholars | 10–13 | Essay writing, pre-algebra, statistics |

---

## Key Features

- **100% offline** — no internet connection required, ever
- **Zero data collection** — all progress stored on-device via UserDefaults
- **No advertising** — no ad networks, no behavioural tracking
- **COPPA / GDPR / CCPA compliant** — parental consent gate on first launch
- **Age-adaptive themes** — three distinct visual palettes via `KidTheme`
- **Pip mascot** — animated star companion that reacts to answers
- **XP + Badges + Streaks** — 10 levels, 16 badges, daily challenge
- **Multiple question types** — multiple choice, true/false, fill-in-the-blank, drag-to-sort, tap-to-match
- **Diagnostic placement quiz** — places child at correct starting level during onboarding
- **Parent Dashboard** — session history, subject breakdowns, screen-time limit, data deletion

---

## Privacy

KidSpark Academy collects **no personal data**. Full details:  
👉 [Privacy Policy](docs/privacy-policy.html)

---

## Tech Stack

- **SwiftUI** — 100% declarative UI
- **AVFoundation** — on-device text-to-speech for young learners
- **StoreKit 2** — subscription management (Apple handles all payments)
- **UserNotifications** — optional daily reminders (parent-controlled)
- **UserDefaults** — all local persistence

No third-party dependencies. No Package.resolved. No CocoaPods.

---

## Project Structure

```
KidSpark Academy/
├── App/                    # AppState, entry point
├── Core/
│   ├── Models/             # ChildProfile, Lesson, XPProgress, Badge, LessonRecord
│   └── Services/           # LessonEngine, LessonService, VoiceService, BadgeService, EncouragementService
├── Features/
│   ├── Home/               # HomeView, daily challenge, word of the day
│   ├── English/            # EnglishModuleView
│   ├── Math/               # MathModuleView
│   ├── Lesson/             # LessonSessionView, question type components
│   ├── Onboarding/         # Onboarding flow + placement quiz
│   ├── Rewards/            # RewardsView
│   ├── Progress/           # ProgressView
│   └── ParentDashboard/    # ParentDashboardView, PaywallView
└── Shared/
    ├── Components/         # KidButton, XPBarView, TopicCardView, PipMascotView, LevelUpView
    ├── Theme/              # KidTheme, age-tier palettes
    ├── Constants/          # AppConstants
    └── Extensions/         # View+Extensions
```

---

## Requirements

- Xcode 15+
- iOS 17.0+ deployment target
- No external dependencies

---

## Support

📧 [support@kidspark.academy](mailto:support@kidspark.academy)  
🔒 [Privacy Policy](docs/privacy-policy.html)
