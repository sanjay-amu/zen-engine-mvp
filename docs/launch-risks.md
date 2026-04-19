# Launch Risks

## 1. Safety Risk

If you let the AI behave like a therapist, you inherit a much harder safety problem immediately.

Mitigation:

- Position as wellness coaching
- Add crisis language detection
- Block unsafe advice categories
- Add clear "not medical care" boundaries

## 2. Vision Quality Risk

Pose correction that feels wrong once or twice destroys trust fast.

Mitigation:

- Support only a tiny pose set
- Require confidence thresholds
- Delay cues until error persistence is confirmed
- Prefer fewer, high-confidence nudges

## 3. Latency Risk

If check-in to session recommendation takes too long, the core value collapses.

Mitigation:

- Use structured outputs
- Prebuild session templates
- Cache recent plans
- Keep first response under 2 seconds on normal connections

## 4. Cost Risk

Real-time voice and LLM calls can make margins ugly before scale.

Mitigation:

- Use TTS selectively
- Cache repeated clips
- Keep free tier tightly constrained
- Measure cost per completed session from day one

## 5. Regulatory and Privacy Risk

Mood data, voice data, and body posture data are sensitive.

Mitigation:

- Store minimal biometric-adjacent data
- Avoid storing raw camera frames
- Add explicit consent for voice and vision features
- Keep retention windows short

## 6. Content Liability Risk

If you generate all instructions dynamically, you lose consistency.

Mitigation:

- Generate from approved building blocks
- Keep a reviewed template library
- Log every prompt and response used in production
