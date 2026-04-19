# Zen Engine MVP

This workspace turns your concept into a commercial MVP plan and starter assets.

## Product Positioning

The wedge is not a large content library. The wedge is fast context detection and low-friction guidance:

- A short check-in that detects the user's current state.
- A recommended micro-session assembled for that moment.
- Gentle on-device motion guidance for a small set of poses.

## Recommended MVP Stack

- Mobile: native iOS with SwiftUI
- Backend: Supabase Auth, Postgres, Storage, Edge Functions
- AI orchestration: direct provider SDK calls plus typed app services
- LLM: a low-latency multimodal model for check-ins and plan generation
- Vision: AVFoundation plus MediaPipe Pose Landmarker on-device
- Voice: ElevenLabs or a platform TTS fallback for cost control

## Why This Scope

The original spec overreaches in two areas for a first commercial release:

- "Generative audio-scaping" is expensive, harder to quality-control, and creates rights, safety, and consistency problems.
- Open-ended emotional support chat raises safety and trust requirements immediately.

For launch, keep the AI narrow and useful:

- Contextual check-in
- Dynamic session plan generation
- Pose and breath guidance
- Session summaries and streak intelligence

## What Is Included

- Product brief: [docs/product-brief.md](/Users/sanjaymishra/Projects/zen-engine-mvp/docs/product-brief.md)
- System architecture: [docs/architecture.md](/Users/sanjaymishra/Projects/zen-engine-mvp/docs/architecture.md)
- Launch risks: [docs/launch-risks.md](/Users/sanjaymishra/Projects/zen-engine-mvp/docs/launch-risks.md)
- iPhone app scaffold: [project.yml](/Users/sanjaymishra/Projects/zen-engine-mvp/project.yml)
- Starter database schema: [supabase/migrations/0001_init.sql](/Users/sanjaymishra/Projects/zen-engine-mvp/supabase/migrations/0001_init.sql)
- Pose dictionary: [assets/pose-dictionary.json](/Users/sanjaymishra/Projects/zen-engine-mvp/assets/pose-dictionary.json)
- Guidance controller starter: [packages/pose-engine/src/guidance.ts](/Users/sanjaymishra/Projects/zen-engine-mvp/packages/pose-engine/src/guidance.ts)

## First Build Order

1. Ship onboarding, check-in, recommendation feed, and session logging.
2. Add camera setup and pose guidance for 5 poses only.
3. Add breath pacing and chest-movement heuristics.
4. Add subscription paywall and retention loops.

## iPhone Bootstrap

Generate the Xcode project locally:

```sh
./scripts/bootstrap_ios.sh
```

Then open `ZenEngine.xcodeproj` in Xcode and run on an iPhone simulator or device.

To connect the app to your backend, replace these placeholder values in [project.yml](/Users/sanjaymishra/Projects/zen-engine-mvp/project.yml):

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `RECOMMENDATION_ENDPOINT`

If you leave them as placeholders, the app uses the built-in local recommendation engine so you can still test the product flow in Xcode.

## Commercial Reality

If you want this to launch commercially, treat it as a wellness product, not diagnosis or therapy. The product copy, onboarding, safety flows, and escalation rules need to reflect that from day one.
