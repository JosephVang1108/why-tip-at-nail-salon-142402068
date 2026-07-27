# Video Helper

An iPhone app that writes optimized YouTube titles, descriptions, tags, and
hashtags for a kid's videos. The child picks a category, says what the video is
about, and taps one button; a grown-up sets it up once behind a parent gate.

Built with SwiftUI, calling the Claude Messages API directly from the device.

## Status

**This code has never been compiled.** It was written on Linux, where there is
no Xcode. Expect to fix a few small things on the first build.

## What you need

- A Mac with **Xcode 16 or newer** (the project file uses the synchronized-folder
  format introduced in Xcode 16 — see the fallback below if you're on 15).
- An Anthropic API key from [console.anthropic.com](https://console.anthropic.com).
- An iPhone, or just the simulator.

## Getting it running

1. `open ios-video-helper/VideoHelper.xcodeproj`
2. Select the **VideoHelper** target → **Signing & Capabilities**, pick your
   Apple ID team, and change the bundle identifier from `com.example.VideoHelper`
   to something of your own (e.g. `com.yourname.videohelper`).
3. Pick a simulator or your phone, and hit Run.
4. In the app: tap the gear (top right) → solve the multiplication question →
   paste your API key → **Save key**.

To keep it on your phone without paying for a developer account, a free Apple ID
works — the app just needs re-signing from Xcode every 7 days.

### If Xcode won't open the project

The `.xcodeproj` was hand-written. If it fails to open, build it fresh in 30
seconds instead:

1. **File → New → Project → iOS → App**. Name it `VideoHelper`, interface
   **SwiftUI**, language **Swift**. Save it anywhere.
2. Delete the `ContentView.swift` and `VideoHelperApp.swift` Xcode generated.
3. Drag the `VideoHelper/` folder from this repo into the Xcode project
   navigator, ticking **Copy items if needed** and **Create groups**.
4. Set the deployment target to **iOS 17.0** (required for
   `ContentUnavailableView`).

## How it works

```
HomeView          10 emoji category tiles
  └─ DescribeView one text box (keyboard dictation works) + one button
       └─ PrivacyCheck   local regex scan, runs before anything is sent
       └─ AnthropicClient  POST /v1/messages
            └─ ResultsView  5 titles, description, tags, hashtags, thumbnail text
                            — every card is tap-to-copy
```

Everything else — API key, quality, channel details — is behind `ParentGateView`.

### The API call

`Services/AnthropicClient.swift` is the only file that talks to the network.

- **Model:** `claude-opus-5`.
- **Structured output:** `output_config.format` with a JSON schema, so the
  response decodes straight into `VideoPack`. No tool-call round trip and no
  "please respond in JSON" prompt hoping for the best.
- **Thinking:** left on (the default on this model). It's deliberately not
  disabled — with thinking off, Opus 5 occasionally writes structured output
  into plain text instead of the expected block. `effort` is the cost dial
  instead: `low` for Quick, `high` for Best.
- **No `temperature`/`top_p`:** those parameters were removed on Opus 5 and now
  return a 400. Output variety comes from the prompt asking for five different
  angles.
- **Refusals:** a declined request comes back as a *successful* HTTP 200 with
  `stop_reason: "refusal"`, so that's checked before reading the content array.
  Server-side fallback is enabled (`fallbacks: "default"`), which means a
  request a classifier declines is re-run on another model inside the same call
  rather than just failing.

### Cost

Each video is a short prompt and a short answer. At Opus 5 pricing
($5 / $25 per million tokens) that lands somewhere under a cent per video on
Quick, a bit more on Best. Set a monthly spend limit in the Anthropic console if
you want a hard ceiling — the app has no way to enforce one.

### About the API key

The key lives in the iOS keychain (`Services/KeychainStore.swift`) and is sent
only to `api.anthropic.com`. It is still on the device, though: anyone with the
unlocked phone and the parent-gate answer can read it in Settings. That's a
reasonable trade for a family app; it would not be for something you ship to
the App Store, which would need a backend proxy holding the key server-side.

## The safety design

Two layers, because a 7-year-old will type their school name into a text box
eventually:

1. **`PrivacyCheck`** runs on-device before the request goes out, looking for
   emails, phone numbers, street addresses, and school references. It doesn't
   block — it stops and asks a grown-up to look first.
2. **The system prompt** tells the model to silently drop any identifying detail
   that slips through, and forbids the usual clickbait patterns (fake drama,
   ALL CAPS, invented giveaways).

The descriptions also never ask viewers to comment, since YouTube disables
comments on videos marked **Made for Kids** — which is required for content
featuring a child under 13, and which also turns off personalised ads. A YouTube
account requires an adult, so uploads go from a parent's account.

## Things you'll probably want next

- Real app icon (`Assets.xcassets/AppIcon.appiconset` is empty).
- A "regenerate" button on the results screen.
- Share sheet instead of clipboard-only.
- Per-category tag presets so recurring series stay consistent.
