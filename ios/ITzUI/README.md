# ITzUI - native SwiftUI interface

A complete SwiftUI design layer for the ITz iPhone app.

## Why it lives here

The active GitHub Actions build compiles only `ios/ITz` (see `ios/project.yml`,
`sources: - path: ITz`). This directory sits outside that path on purpose, so
adding or editing screens here cannot affect the running build, the TDLib
scripts, the pinned commit, OpenSSL, or any workflow file.

Nothing here is compiled yet. It is source, prepared and ready to adopt.

## How to adopt it

1. Wait for the current Actions run to finish.
2. Add the layer to the target in `ios/project.yml`:

       sources:
         - path: ITz
           excludes: ["Info.plist"]
         - path: ITzUI

3. Set `ITzRootView()` as the app root in `ios/ITz/ITzApp.swift`, replacing the
   current login-only `RootView`.
4. Keep `ios/ITz/TDLib/*` as the real session layer. Replace the mock data in
   `Models/ITzMockData.swift` with models fed by `TelegramSession`.

## Structure

    Design/ITzTheme.swift        palette, spacing, radius, type, glows, haptics
    Design/ITzComponents.swift   button, card, field, avatar, badge, states
    Design/ITzLogoMark.swift     the ITz mark and wordmark
    Models/ITzMockData.swift     labelled preview content
    Navigation/ITzRootView.swift tabs, routes, destination table
    Screens/AuthScreens.swift    splash, onboarding, welcome, phone, code, 2FA
    Screens/ChatScreens.swift    chat list, folders, search, saved messages
    Screens/ConversationScreens.swift  direct, group, channel, composer
    Screens/MediaGalleryScreen.swift   media, files, voice, links
    Screens/AIScreens.swift      assistant, photo studio, voice AI
    Screens/BotScreens.swift     marketplace, bot chat, contacts
    Screens/AccountScreens.swift profile, settings, premium

## Honest limits

- Every screen renders from `ITzMock`. No Telegram data is fetched, and no
  message is sent anywhere.
- The auth screens collect input but perform no login. Real authorisation is
  the existing `TelegramSession` in `ios/ITz/TDLib`.
- Photo Studio and Voice AI show their full interface with a visible preview
  label. Generation is not wired to any service from this layer.
- Premium shows plan cards and usage meters. No checkout is performed here.
