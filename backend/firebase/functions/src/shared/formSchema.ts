import { z } from 'zod';

export const ALLOWED_ITEM_TYPES = [
  'text',
  'textarea',
  'integer',
  'date',
  'time',
  'datetime',
  'boolean',
  'singleSelect',
  'multiSelect',
  'phone',
  'plate',
  'location',
  'vehicleRef',
  'photoSlot',
  'documentSlot',
  'group',
  'impactPoint',
  'sketch',
  'signature',
  'infoText',
] as const;

export type FormItemType = (typeof ALLOWED_ITEM_TYPES)[number];

export const ALLOWED_CONDITION_OPERATORS = [
  'eq',
  'ne',
  'in',
  'notIn',
  'gt',
  'gte',
  'lt',
  'lte',
  'isEmpty',
  'notEmpty',
] as const;

export type ConditionOperator = (typeof ALLOWED_CONDITION_OPERATORS)[number];

export const ALLOWED_DEFAULT_SOURCES = [
  'scene.capturedAt',
  'scene.location',
  'user.displayName',
  'user.phone',
  'vehicle.primary',
  'vehicle.insurerName',
  'vehicle.policyNumber',
  'vehicle.policyExpiry',
] as const;

export const VALID_IMPACT_ZONES = new Set([
  'front',
  'front_left',
  'front_right',
  'left',
  'right',
  'rear',
  'rear_left',
  'rear_right',
  'roof',
  'undercarriage',
]);

export const DEFAULT_WILAYA_CODES = new Set(
  Array.from({ length: 69 }, (_, i) => String(i + 1).padStart(2, '0')),
);

export const MAX_SKETCH_OR_SIGNATURE_BYTES = 20 * 1024;
export const DEFAULT_MAX_TEXT_LENGTH = 2000;

export interface LocalizedTextMap {
  en?: string;
  fr?: string;
  ar?: string;
  [locale: string]: string | undefined;
}

export interface ConditionRule {
  field: string;
  op: ConditionOperator | string;
  value?: unknown;
}

export interface ConditionGroup {
  all?: ConditionRule[];
  any?: ConditionRule[];
}

export interface FormOption {
  value: string;
  label?: LocalizedTextMap | string;
}

export interface FieldValidationRules {
  minLength?: number;
  maxLength?: number;
  min?: number;
  max?: number;
  pattern?: string;
  notAfter?: string;
  notBefore?: string;
  mustBeTrue?: boolean;
}

export interface EvidenceQualityRules {
  minWidth?: number;
  checkBlur?: boolean;
  checkBrightness?: boolean;
}

export interface FormItem {
  key: string;
  type: FormItemType | string;
  label?: LocalizedTextMap | string;
  text?: LocalizedTextMap | string;
  hint?: LocalizedTextMap | string;
  required?: boolean;
  visibleIf?: ConditionGroup | null;
  defaultFrom?: string;
  defaultValue?: unknown;
  semantic?: string;
  validation?: FieldValidationRules;
  options?: FormOption[];
  optionsFrom?: string;
  readOnly?: boolean;
  min?: number;
  max?: number;
  source?: string;
  overlay?: string;
  evidenceType?: string;
  quality?: EvidenceQualityRules;
  showInEvidenceStep?: boolean;
  showCount?: boolean;
  systemText?: string;
  items?: FormItem[];
}

export interface FormSection {
  key: string;
  step: number;
  title: LocalizedTextMap | string;
  items: FormItem[];
}

export interface ClaimFormSchema {
  schemaId: string;
  version: number;
  status: string;
  acceptedUntil?: string | null;
  routing?: Record<string, unknown>;
  meta?: Record<string, unknown>;
  sections: FormSection[];
}

const LocalizedTextSchema = z.union([
  z.string().min(1),
  z.record(z.string(), z.string()),
]);

const ConditionRuleSchema = z.object({
  field: z.string().min(1),
  op: z.enum(ALLOWED_CONDITION_OPERATORS),
  value: z.unknown().optional(),
});

const ConditionGroupSchema = z.object({
  all: z.array(ConditionRuleSchema).optional(),
  any: z.array(ConditionRuleSchema).optional(),
});

const FieldValidationSchema = z.object({
  minLength: z.number().int().nonnegative().optional(),
  maxLength: z.number().int().positive().optional(),
  min: z.number().int().optional(),
  max: z.number().int().optional(),
  pattern: z.string().min(1).optional(),
  notAfter: z.string().min(1).optional(),
  notBefore: z.string().min(1).optional(),
  mustBeTrue: z.boolean().optional(),
});

const FormOptionSchema = z.object({
  value: z.union([z.string(), z.number()]).transform(String),
  label: LocalizedTextSchema.optional(),
});

const FormItemBaseSchema = z.object({
  key: z.string().min(1),
  type: z.enum(ALLOWED_ITEM_TYPES),
  label: LocalizedTextSchema.optional(),
  text: LocalizedTextSchema.optional(),
  hint: LocalizedTextSchema.optional(),
  required: z.boolean().optional(),
  visibleIf: ConditionGroupSchema.nullable().optional(),
  defaultFrom: z.enum(ALLOWED_DEFAULT_SOURCES).optional(),
  defaultValue: z.unknown().optional(),
  semantic: z.string().min(1).optional(),
  validation: FieldValidationSchema.optional(),
  options: z.array(FormOptionSchema).optional(),
  optionsFrom: z.string().min(1).optional(),
  readOnly: z.boolean().optional(),
  min: z.number().int().nonnegative().optional(),
  max: z.number().int().nonnegative().optional(),
  source: z.string().optional(),
  overlay: z.string().optional(),
  evidenceType: z.string().optional(),
  quality: z
    .object({
      minWidth: z.number().int().positive().optional(),
      checkBlur: z.boolean().optional(),
      checkBrightness: z.boolean().optional(),
    })
    .optional(),
  showInEvidenceStep: z.boolean().optional(),
  showCount: z.boolean().optional(),
  systemText: z.string().optional(),
});

export const FormItemZodSchema: z.ZodType<FormItem> = FormItemBaseSchema.extend({
  items: z.lazy(() => z.array(FormItemZodSchema)).optional(),
}) as z.ZodType<FormItem>;

export const ClaimFormZodSchema = z.object({
  schemaId: z.string().min(1).max(64),
  version: z.number().int().positive(),
  status: z.enum(['draft', 'published', 'deprecated']),
  acceptedUntil: z.string().datetime().nullable().optional(),
  routing: z.record(z.unknown()).optional(),
  meta: z.record(z.unknown()).optional(),
  sections: z
    .array(
      z.object({
        key: z.string().min(1),
        step: z.number().int().positive(),
        title: LocalizedTextSchema,
        items: z.array(FormItemZodSchema),
      }),
    )
    .min(1),
});

export interface PrunedFormPayload {
  answers: Record<string, unknown>;
  groups: Record<string, Array<Record<string, unknown>>>;
  evidenceSlots: Record<string, string[]>;
}

export interface ValidateAnswersResult {
  valid: boolean;
  errors: Record<string, string>;
  pruned: PrunedFormPayload;
}

export interface ValidateAnswersOptions {
  now?: Date;
  validWilayaCodes?: Set<string>;
}

const DATE_REGEX = /^(\d{4})-(\d{2})-(\d{2})$/;
const TIME_REGEX = /^(\d{2}):(\d{2})$/;
const DATETIME_REGEX =
  /^(\d{4})-(\d{2})-(\d{2})[T ](\d{2}):(\d{2})(?::(\d{2}))?(?:Z)?$/;
const INT_STRING_REGEX = /^-?\d+$/;
const STORED_PLATE_REGEX = /^\d{5}-\d{3}-\d{2}$/;
const DZ_MOBILE_REGEX = /^(?:0|\+213)[567]\d{8}$/;

export function isPlainObject(v: unknown): v is Record<string, unknown> {
  return typeof v === 'object' && v !== null && !Array.isArray(v);
}

export function isEmptyValue(value: unknown): boolean {
  if (value === null || value === undefined) return true;
  if (typeof value === 'string') return value.trim().length === 0;
  if (Array.isArray(value)) return value.length === 0;
  if (isPlainObject(value)) return Object.keys(value).length === 0;
  return false;
}

function toNum(value: unknown): number | null {
  if (typeof value === 'number' && Number.isFinite(value)) return value;
  if (typeof value === 'string') {
    const trimmed = value.trim();
    if (trimmed.length === 0) return null;
    const parsed = Number(trimmed);
    return Number.isFinite(parsed) ? parsed : null;
  }
  return null;
}

export function evaluateConditionRule(
  rule: ConditionRule,
  scope: Record<string, unknown>,
): boolean {
  const actual = scope[rule.field];
  const expected = rule.value;

  switch (rule.op) {
    case 'eq':
      return actual === expected;
    case 'ne':
      return actual !== expected;
    case 'in':
      return Array.isArray(expected) && expected.some((e) => e === actual);
    case 'notIn':
      return Array.isArray(expected) && !expected.some((e) => e === actual);
    case 'isEmpty':
      return isEmptyValue(actual);
    case 'notEmpty':
      return !isEmptyValue(actual);
    case 'gt':
    case 'gte':
    case 'lt':
    case 'lte': {
      const aNum = toNum(actual);
      const eNum = toNum(expected);
      if (aNum === null || eNum === null) return false;
      if (rule.op === 'gt') return aNum > eNum;
      if (rule.op === 'gte') return aNum >= eNum;
      if (rule.op === 'lt') return aNum < eNum;
      return aNum <= eNum;
    }
    default:
      return true;
  }
}

export function isItemVisible(
  visibleIf: ConditionGroup | null | undefined,
  scope: Record<string, unknown>,
): boolean {
  if (!visibleIf) return true;
  if (
    Array.isArray(visibleIf.all) &&
    visibleIf.all.length > 0 &&
    !visibleIf.all.every((r) => evaluateConditionRule(r, scope))
  ) {
    return false;
  }
  if (
    Array.isArray(visibleIf.any) &&
    visibleIf.any.length > 0 &&
    !visibleIf.any.some((r) => evaluateConditionRule(r, scope))
  ) {
    return false;
  }
  return true;
}

export function pruneHidden(
  schema: ClaimFormSchema,
  answers: Record<string, unknown>,
  groups: Record<string, Array<Record<string, unknown>>> = {},
  evidenceSlots: Record<string, string[]> = {},
): PrunedFormPayload {
  const keptAnswers: Record<string, unknown> = {};
  const keptGroups: Record<string, Array<Record<string, unknown>>> = {};
  const keptSlots: Record<string, string[]> = {};

  for (const section of schema.sections) {
    for (const item of section.items) {
      if (!isItemVisible(item.visibleIf, answers)) continue;
      if (item.type === 'infoText') continue;

      if (item.type === 'photoSlot' || item.type === 'documentSlot') {
        const slotVal = evidenceSlots[item.key];
        if (Array.isArray(slotVal)) {
          keptSlots[item.key] = [...slotVal];
        }
        continue;
      }

      if (item.type === 'group') {
        const entries = groups[item.key];
        if (Array.isArray(entries)) {
          const subItems = item.items ?? [];
          keptGroups[item.key] = entries.map((entry) => {
            const out: Record<string, unknown> = {};
            for (const sub of subItems) {
              if (sub.type === 'infoText') continue;
              if (!isItemVisible(sub.visibleIf, entry)) continue;
              if (
                Object.prototype.hasOwnProperty.call(entry, sub.key) &&
                entry[sub.key] !== null &&
                entry[sub.key] !== undefined
              ) {
                out[sub.key] = entry[sub.key];
              }
            }
            return out;
          });
        }
        continue;
      }

      if (
        Object.prototype.hasOwnProperty.call(answers, item.key) &&
        answers[item.key] !== null &&
        answers[item.key] !== undefined
      ) {
        keptAnswers[item.key] = answers[item.key];
      }
    }
  }

  return {
    answers: keptAnswers,
    groups: keptGroups,
    evidenceSlots: keptSlots,
  };
}

export function normalizePlate(input: string): string {
  const trimmed = input.trim();
  if (trimmed.length === 0) return '';

  const parts = trimmed.split(/[\s-]+/);
  if (parts.length === 3) {
    const d1 = parts[0].replace(/\D/g, '');
    const d2 = parts[1].replace(/\D/g, '');
    const d3 = parts[2].replace(/\D/g, '');
    if (d1.length === 0 || d2.length === 0 || d3.length === 0) {
      return trimmed;
    }
    return `${d1.padStart(5, '0')}-${d2.padStart(3, '0')}-${d3.padStart(2, '0')}`;
  }

  const digits = trimmed.replace(/\D/g, '');
  if (digits.length === 10) {
    return `${digits.slice(0, 5)}-${digits.slice(5, 8)}-${digits.slice(8, 10)}`;
  }

  return trimmed;
}

export function isValidDzPhone(input: string): boolean {
  const cleaned = input.replace(/[\s\-().]/g, '');
  return DZ_MOBILE_REGEX.test(cleaned);
}

function isMissingForType(type: string, value: unknown): boolean {
  if (value === null || value === undefined) return true;
  if (typeof value === 'string') return value.trim().length === 0;
  if (Array.isArray(value)) return value.length === 0;
  if (isPlainObject(value)) {
    if (Object.keys(value).length === 0) return true;
    if (type === 'location') {
      return value['lat'] === null ||
        value['lat'] === undefined ||
        value['lng'] === null ||
        value['lng'] === undefined;
    }
    if (type === 'impactPoint') {
      const zVal = value['zone'];
      return zVal === null || zVal === undefined || String(zVal).trim().length === 0;
    }
    if (type === 'signature') {
      const strokes = value['strokes'];
      return !Array.isArray(strokes) || strokes.length === 0;
    }
  }
  return false;
}

function parseIntStrict(value: unknown): number | null {
  if (typeof value === 'number') {
    if (!Number.isFinite(value) || !Number.isInteger(value)) return null;
    return value;
  }
  if (typeof value === 'string') {
    const trimmed = value.trim();
    if (!INT_STRING_REGEX.test(trimmed)) return null;
    const parsed = Number.parseInt(trimmed, 10);
    return Number.isSafeInteger(parsed) ? parsed : null;
  }
  return null;
}

function strictUtcDate(year: number, month: number, day: number): Date | null {
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  const dt = new Date(Date.UTC(year, month - 1, day));
  if (
    dt.getUTCFullYear() !== year ||
    dt.getUTCMonth() !== month - 1 ||
    dt.getUTCDate() !== day
  ) {
    return null;
  }
  return dt;
}

function validateTime(raw: string): string | null {
  const match = TIME_REGEX.exec(raw.trim());
  if (!match) return 'invalid_time';
  const hh = Number.parseInt(match[1], 10);
  const mm = Number.parseInt(match[2], 10);
  if (hh < 0 || hh > 23 || mm < 0 || mm > 59) return 'invalid_time';
  return null;
}

function validateDateOrDateTime(
  raw: string,
  isDateTime: boolean,
  rules: FieldValidationRules,
  now: Date,
): string | null {
  const trimmed = raw.trim();
  let parsedUtc: Date;

  if (!isDateTime) {
    const match = DATE_REGEX.exec(trimmed);
    if (!match) return 'invalid_date';
    const y = Number.parseInt(match[1], 10);
    const m = Number.parseInt(match[2], 10);
    const d = Number.parseInt(match[3], 10);
    const strict = strictUtcDate(y, m, d);
    if (!strict) return 'invalid_date';
    parsedUtc = strict;
  } else {
    const match = DATETIME_REGEX.exec(trimmed);
    if (!match) return 'invalid_datetime';
    const y = Number.parseInt(match[1], 10);
    const m = Number.parseInt(match[2], 10);
    const d = Number.parseInt(match[3], 10);
    const hh = Number.parseInt(match[4], 10);
    const mm = Number.parseInt(match[5], 10);
    const ss = match[6] ? Number.parseInt(match[6], 10) : 0;
    if (hh > 23 || mm > 59 || ss > 59) return 'invalid_datetime';
    const strict = strictUtcDate(y, m, d);
    if (!strict) return 'invalid_datetime';
    parsedUtc = new Date(Date.UTC(y, m - 1, d, hh, mm, ss));
  }

  const nowMs = Date.UTC(
    now.getUTCFullYear(),
    now.getUTCMonth(),
    now.getUTCDate(),
    now.getUTCHours(),
    now.getUTCMinutes(),
    now.getUTCSeconds(),
  );

  if (rules.notAfter === 'now') {
    const limitMs = isDateTime
      ? nowMs + 60_000
      : Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate(), 23, 59, 59);
    if (parsedUtc.getTime() > limitMs) return 'date_in_future';
  }

  if (rules.notBefore === 'now-1h') {
    const limitMs = nowMs - (60 + 5) * 60_000;
    if (parsedUtc.getTime() < limitMs) return 'date_too_early';
  } else if (rules.notBefore === 'now') {
    const limitMs = isDateTime
      ? nowMs - 60_000
      : Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate());
    if (parsedUtc.getTime() < limitMs) return 'date_too_early';
  }

  return null;
}

function validatePlateCode(raw: string, wilayas: Set<string>): string | null {
  const normalized = normalizePlate(raw);
  if (!STORED_PLATE_REGEX.test(normalized)) {
    return 'invalid_plate';
  }
  const parts = normalized.split('-');
  const category = Number.parseInt(parts[1][0], 10);
  if (!Number.isFinite(category) || category < 1 || category > 9) {
    return 'invalid_plate';
  }
  if (!wilayas.has(parts[2])) {
    return 'invalid_wilaya';
  }
  return null;
}

export function validateField(
  item: FormItem,
  value: unknown,
  options: ValidateAnswersOptions = {},
): string | null {
  if (isMissingForType(item.type, value)) {
    return item.required === true ? 'required' : null;
  }

  const now = options.now ?? new Date();
  const wilayas = options.validWilayaCodes ?? DEFAULT_WILAYA_CODES;
  const rules = item.validation ?? {};

  if (item.type === 'boolean') {
    if (typeof value !== 'boolean') return 'invalid_option';
    if ((rules.mustBeTrue === true || item.systemText !== undefined) && !value) {
      return 'required';
    }
    return null;
  }

  if (typeof value === 'string') {
    if (rules.minLength !== undefined && value.trim().length < rules.minLength) {
      return 'min_length';
    }
    const effectiveMaxLength =
      rules.maxLength ??
      (item.type === 'text' || item.type === 'textarea'
        ? DEFAULT_MAX_TEXT_LENGTH
        : undefined);
    if (effectiveMaxLength !== undefined && value.length > effectiveMaxLength) {
      return 'max_length';
    }
    if (rules.pattern !== undefined && rules.pattern.length > 0) {
      if (!new RegExp(rules.pattern).test(value)) {
        return 'pattern';
      }
    }
  }

  switch (item.type) {
    case 'integer': {
      const parsed = parseIntStrict(value);
      if (parsed === null) return 'invalid_integer';
      if (rules.min !== undefined && parsed < rules.min) return 'min_value';
      if (rules.max !== undefined && parsed > rules.max) return 'max_value';
      return null;
    }

    case 'phone':
      if (typeof value !== 'string' || !isValidDzPhone(value)) {
        return 'invalid_phone';
      }
      return null;

    case 'plate':
      if (typeof value !== 'string') return 'invalid_plate';
      return validatePlateCode(value, wilayas);

    case 'date':
      if (typeof value !== 'string') return 'invalid_date';
      return validateDateOrDateTime(value, false, rules, now);

    case 'time':
      if (typeof value !== 'string') return 'invalid_time';
      return validateTime(value);

    case 'datetime':
      if (typeof value !== 'string') return 'invalid_datetime';
      return validateDateOrDateTime(value, true, rules, now);

    case 'singleSelect': {
      const strVal = String(value);
      if (item.optionsFrom === 'wilayas') {
        return wilayas.has(strVal) ? null : 'invalid_wilaya';
      }
      if (Array.isArray(item.options) && item.options.length > 0) {
        const allowed = new Set(item.options.map((o) => String(o.value)));
        if (!allowed.has(strVal)) return 'invalid_option';
      }
      return null;
    }

    case 'multiSelect': {
      if (!Array.isArray(value)) return 'invalid_option';
      const allowed = new Set((item.options ?? []).map((o) => String(o.value)));
      for (const entry of value) {
        if (typeof entry !== 'string') return 'invalid_option';
        if (allowed.size > 0 && !allowed.has(entry)) return 'invalid_option';
      }
      if (rules.min !== undefined && value.length < rules.min) return 'min_value';
      if (rules.max !== undefined && value.length > rules.max) return 'max_value';
      return null;
    }

    case 'location': {
      if (!isPlainObject(value)) return 'invalid_location';
      const lat = value['lat'];
      const lng = value['lng'];
      if (
        typeof lat !== 'number' ||
        typeof lng !== 'number' ||
        !Number.isFinite(lat) ||
        !Number.isFinite(lng)
      ) {
        return 'invalid_location';
      }
      if (lat < -90 || lat > 90 || lng < -180 || lng > 180) {
        return 'invalid_location';
      }
      return null;
    }

    case 'impactPoint': {
      if (!isPlainObject(value)) return 'invalid_impact_point';
      const zone = String(value['zone'] ?? '');
      return VALID_IMPACT_ZONES.has(zone) ? null : 'invalid_impact_point';
    }

    case 'sketch': {
      if (!isPlainObject(value)) return 'invalid_sketch';
      if (Buffer.byteLength(JSON.stringify(value), 'utf8') > MAX_SKETCH_OR_SIGNATURE_BYTES) {
        return 'payload_too_large';
      }
      return null;
    }

    case 'signature': {
      if (!Array.isArray(value) && !isPlainObject(value)) return 'invalid_signature';
      if (Buffer.byteLength(JSON.stringify(value), 'utf8') > MAX_SKETCH_OR_SIGNATURE_BYTES) {
        return 'payload_too_large';
      }
      return null;
    }

    default:
      return null;
  }
}

export function validateAnswers(
  schema: ClaimFormSchema,
  answers: Record<string, unknown>,
  groups: Record<string, Array<Record<string, unknown>>> = {},
  evidenceSlots: Record<string, string[]> = {},
  options: ValidateAnswersOptions = {},
): ValidateAnswersResult {
  const pruned = pruneHidden(schema, answers, groups, evidenceSlots);
  const errors: Record<string, string> = {};

  for (const section of schema.sections) {
    for (const item of section.items) {
      if (!isItemVisible(item.visibleIf, answers)) continue;
      if (item.type === 'infoText') continue;

      if (item.type === 'photoSlot' || item.type === 'documentSlot') {
        const count = (pruned.evidenceSlots[item.key] ?? []).length;
        const minCount = item.min ?? (item.required === true ? 1 : 0);
        const maxCount = item.max;
        if (count < minCount) {
          errors[item.key] = 'evidence_min';
        } else if (maxCount !== undefined && count > maxCount) {
          errors[item.key] = 'evidence_max';
        }
        continue;
      }

      if (item.type === 'group') {
        const entries = pruned.groups[item.key] ?? [];
        const minEntries = item.min ?? 0;
        const maxEntries = item.max;
        if (entries.length < minEntries) {
          errors[item.key] = 'group_min';
        } else if (maxEntries !== undefined && entries.length > maxEntries) {
          errors[item.key] = 'group_max';
        }

        const subItems = item.items ?? [];
        for (let i = 0; i < entries.length; i++) {
          const entry = entries[i];
          for (const sub of subItems) {
            if (sub.type === 'infoText') continue;
            if (!isItemVisible(sub.visibleIf, entry)) continue;
            const err = validateField(sub, entry[sub.key], options);
            if (err !== null) {
              errors[`${item.key}.${i}.${sub.key}`] = err;
              if (errors[item.key] === undefined) {
                errors[item.key] = 'group_incomplete';
              }
            }
          }
        }
        continue;
      }

      const err = validateField(item, pruned.answers[item.key], options);
      if (err !== null) {
        errors[item.key] = err;
      }
    }
  }

  return {
    valid: Object.keys(errors).length === 0,
    errors,
    pruned,
  };
}

export function validateSchemaStructure(raw: unknown): string[] {
  const parsed = ClaimFormZodSchema.safeParse(raw);
  if (!parsed.success) {
    return parsed.error.issues.map(
      (issue) => `${issue.path.join('.') || '<root>'}: ${issue.message}`,
    );
  }
  const data = parsed.data;
  const errors: string[] = [];
  const seenSteps = new Set<number>();
  const seenKeys = new Set<string>();

  for (const section of data.sections) {
    if (seenSteps.has(section.step)) {
      errors.push(`Duplicate section step number: ${section.step}`);
    }
    seenSteps.add(section.step);

    for (const item of section.items) {
      if (seenKeys.has(item.key)) {
        errors.push(`Duplicate item key: ${item.key}`);
      }
      seenKeys.add(item.key);

      if ((item.type === 'photoSlot' || item.type === 'documentSlot') && item.source !== 'camera_only') {
        errors.push(`Evidence slot "${item.key}" must have source="camera_only"`);
      }
      if (item.min !== undefined && item.max !== undefined && item.min > item.max) {
        errors.push(`Item "${item.key}" has min (${item.min}) > max (${item.max})`);
      }
      if (item.type === 'group') {
        const subKeys = new Set<string>();
        for (const sub of item.items ?? []) {
          if (subKeys.has(sub.key)) {
            errors.push(`Duplicate sub-key "${sub.key}" in group "${item.key}"`);
          }
          subKeys.add(sub.key);
        }
      }
    }
  }
  return errors;
}
