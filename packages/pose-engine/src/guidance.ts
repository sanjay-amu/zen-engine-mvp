export type PointName =
  | "left_shoulder"
  | "right_shoulder"
  | "left_elbow"
  | "right_elbow"
  | "left_wrist"
  | "right_wrist"
  | "left_hip"
  | "right_hip"
  | "left_knee"
  | "right_knee"
  | "left_ankle"
  | "right_ankle";

export type Point = {
  x: number;
  y: number;
  visibility?: number;
};

export type PoseFrame = Partial<Record<PointName, Point>>;

export type PoseRule = {
  id: string;
  points: [PointName, PointName, PointName];
  minAngle: number;
  maxAngle: number;
  cue: string;
};

export type PoseDefinition = {
  id: string;
  displayName: string;
  holdSeconds: number;
  rules: PoseRule[];
};

export type GuidanceEvent = {
  poseId: string;
  ruleId: string;
  cue: string;
  measuredAngle: number;
  durationMs: number;
};

type RuleState = {
  firstSeenAtMs?: number;
  lastTriggeredAtMs?: number;
};

const DEFAULT_VISIBILITY = 0.5;
const DEFAULT_SAMPLE_MS = 500;
const DEFAULT_PERSIST_MS = 2000;
const DEFAULT_COOLDOWN_MS = 4000;

export function calculateAngle(a: Point, b: Point, c: Point): number {
  const ab = { x: a.x - b.x, y: a.y - b.y };
  const cb = { x: c.x - b.x, y: c.y - b.y };

  const dot = ab.x * cb.x + ab.y * cb.y;
  const magAB = Math.hypot(ab.x, ab.y);
  const magCB = Math.hypot(cb.x, cb.y);

  if (magAB === 0 || magCB === 0) {
    return 0;
  }

  const cosine = Math.min(1, Math.max(-1, dot / (magAB * magCB)));
  return (Math.acos(cosine) * 180) / Math.PI;
}

export function evaluateRule(
  frame: PoseFrame,
  rule: PoseRule,
  visibilityThreshold = DEFAULT_VISIBILITY,
): number | null {
  const [aName, bName, cName] = rule.points;
  const a = frame[aName];
  const b = frame[bName];
  const c = frame[cName];

  if (!a || !b || !c) {
    return null;
  }

  if (
    (a.visibility ?? 1) < visibilityThreshold ||
    (b.visibility ?? 1) < visibilityThreshold ||
    (c.visibility ?? 1) < visibilityThreshold
  ) {
    return null;
  }

  return calculateAngle(a, b, c);
}

export function createGuidanceController(
  pose: PoseDefinition,
  options?: {
    sampleMs?: number;
    persistMs?: number;
    cooldownMs?: number;
    visibilityThreshold?: number;
  },
) {
  const sampleMs = options?.sampleMs ?? DEFAULT_SAMPLE_MS;
  const persistMs = options?.persistMs ?? DEFAULT_PERSIST_MS;
  const cooldownMs = options?.cooldownMs ?? DEFAULT_COOLDOWN_MS;
  const visibilityThreshold =
    options?.visibilityThreshold ?? DEFAULT_VISIBILITY;

  const state = new Map<string, RuleState>();
  let lastProcessedAtMs = 0;

  return {
    update(frame: PoseFrame, nowMs: number): GuidanceEvent[] {
      if (nowMs - lastProcessedAtMs < sampleMs) {
        return [];
      }

      lastProcessedAtMs = nowMs;
      const events: GuidanceEvent[] = [];

      for (const rule of pose.rules) {
        const angle = evaluateRule(frame, rule, visibilityThreshold);
        const ruleState = state.get(rule.id) ?? {};

        if (angle == null) {
          state.set(rule.id, {});
          continue;
        }

        const inRange = angle >= rule.minAngle && angle <= rule.maxAngle;
        if (inRange) {
          state.set(rule.id, {});
          continue;
        }

        if (!ruleState.firstSeenAtMs) {
          ruleState.firstSeenAtMs = nowMs;
          state.set(rule.id, ruleState);
          continue;
        }

        const durationMs = nowMs - ruleState.firstSeenAtMs;
        const inCooldown =
          ruleState.lastTriggeredAtMs != null &&
          nowMs - ruleState.lastTriggeredAtMs < cooldownMs;

        if (durationMs >= persistMs && !inCooldown) {
          ruleState.lastTriggeredAtMs = nowMs;
          state.set(rule.id, ruleState);
          events.push({
            poseId: pose.id,
            ruleId: rule.id,
            cue: rule.cue,
            measuredAngle: angle,
            durationMs,
          });
        }
      }

      return events;
    },
  };
}
