# RizzGPT

**RizzGPT** is an AI dating coach app. It helps users improve their dating profiles and conversations with:

- **Conversation starters** — AI-generated opening lines tailored to each match
- **Profile optimization** — Feedback and suggestions to strengthen profiles
- **Chat assistant** — Response ideas and tone suggestions for ongoing chats
- **Dating strategy** — Personalized plans and success tracking

The project is a **monorepo** with:

- **`apps/ios`** — Native iOS app (Swift/SwiftUI), available on the App Store
- **`apps/web`** — Next.js marketing site (home, privacy, terms, success stories)
- **`packages/`** — Shared TypeScript types, API client, and utilities

Backend and auth are handled by Supabase; subscriptions by RevenueCat.
