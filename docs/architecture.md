# Architecture

## Opinionated Stack Choice

Use native iOS with SwiftUI.

Reason:

- iPhone is the only launch target for now.
- Camera frame processing, haptics, and audio are central to the product experience.
- SwiftUI plus native iOS frameworks gets you better control over polish and lower technical drag for V1.

## Architecture Summary

```text
Mobile App
  -> Supabase Auth
  -> Supabase Postgres
  -> Supabase Storage
  -> Supabase Edge Functions
  -> LLM provider
  -> ElevenLabs or native TTS

On-device inference
  -> AVFoundation camera pipeline
  -> MediaPipe Pose Landmarker
  -> Motion heuristics
  -> Breath pacing logic
```

## Mobile App Modules

### Check-In

- Captures text, voice transcript, mood slider, and body-state flags
- Sends a structured request to the recommendation service

### Recommendation Engine

- Pulls user baseline, recent check-ins, completed sessions, and time of day
- Produces a typed plan object rather than free-form prose

### Session Player

- Plays scripted steps
- Handles timers, haptics, voice prompts, and progress

### Vision Mode

- Camera framing
- Pose scoring
- Error persistence tracking
- Soft cue dispatch

## Backend Services

### Supabase Auth

- Email OTP or magic link first
- Add Apple and Google after activation is proven

### Postgres

- Store profiles, check-ins, recommendations, sessions, insights, and subscription state

### Edge Functions

- `generate-check-in-summary`
- `generate-session-plan`
- `create-session-encouragement`
- `billing-webhook`

## AI Orchestration Recommendation

Do not start with LangChain.

Reason:

- The launch flows are narrow and deterministic.
- Direct typed service calls are easier to test, cheaper to debug, and safer to audit.
- Add orchestration frameworks later only if you genuinely need multi-step tool graphs.

## Recommendation Flow

1. User submits check-in.
2. Edge Function loads recent context.
3. LLM returns structured JSON:
   - `primary_intent`
   - `secondary_intent`
   - `energy_level`
   - `stress_level`
   - `recommended_duration_minutes`
   - `recommended_session_template`
4. Server validates the response against allowed templates.
5. App renders the session immediately.

## Safety Design

- Restrict AI outputs to wellness guidance and session recommendations.
- Detect self-harm, crisis, trauma, medical claims, or diagnosis requests.
- Route those cases to a safety response and human resources page, not adaptive coaching.

## Audio Strategy

For V1, use script generation plus TTS and looped licensed ambience.

Do not generate every soundscape from scratch at launch.

Reason:

- Lower latency
- Easier QA
- Easier rights management
- Easier consistency across devices

## Vision Strategy

- Run pose detection on-device for privacy and latency.
- Send only derived session metrics to the backend by default.
- Avoid storing raw video in V1.

## Launch Scope Cuts

Keep:

- 5 poses
- 2 breath techniques
- 3 to 10 minute sessions
- 1 recommendation per check-in

Cut:

- Long-form chat memory
- Camera recording history
- Multi-user households
- Custom instructor personas
