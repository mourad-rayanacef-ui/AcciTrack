import fs from 'node:fs';
import path from 'node:path';
import { initializeApp, getApps } from 'firebase-admin/app';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';

const ALLOWED_ITEM_TYPES = new Set([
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
]);

const ALLOWED_CONDITION_OPS = new Set([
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
]);

const ALLOWED_DEFAULT_SOURCES = new Set([
  'scene.capturedAt',
  'scene.location',
  'user.displayName',
  'user.phone',
  'vehicle.primary',
  'vehicle.insurerName',
  'vehicle.policyNumber',
  'vehicle.policyExpiry',
]);

export function validateFormSchemaJson(raw: unknown): string[] {
  if (typeof raw !== 'object' || raw === null || Array.isArray(raw)) {
    return ['Root schema must be a JSON object'];
  }
  const obj = raw as Record<string, unknown>;
  const errors: string[] = [];

  if (typeof obj.schemaId !== 'string' || obj.schemaId.trim().length === 0) {
    errors.push('Missing or empty "schemaId"');
  }
  if (typeof obj.version !== 'number' || !Number.isInteger(obj.version) || obj.version <= 0) {
    errors.push('"version" must be a positive integer');
  }
  if (!['draft', 'published', 'deprecated'].includes(String(obj.status))) {
    errors.push('"status" must be draft, published, or deprecated');
  }
  if (!Array.isArray(obj.sections) || obj.sections.length === 0) {
    errors.push('"sections" must be a non-empty array');
    return errors;
  }

  const seenSteps = new Set<number>();
  const seenKeys = new Set<string>();

  for (const sectionRaw of obj.sections) {
    if (typeof sectionRaw !== 'object' || sectionRaw === null) {
      errors.push('Section must be an object');
      continue;
    }
    const section = sectionRaw as Record<string, unknown>;
    const step = section.step;
    if (typeof step !== 'number' || !Number.isInteger(step) || step <= 0) {
      errors.push(`Section "${String(section.key)}" invalid step`);
    } else if (seenSteps.has(step)) {
      errors.push(`Duplicate section step ${step}`);
    } else {
      seenSteps.add(step);
    }

    if (!Array.isArray(section.items) || section.items.length === 0) {
      errors.push(`Section "${String(section.key)}" must have items`);
      continue;
    }
    for (const itemRaw of section.items) {
      validateItem(itemRaw, seenKeys, errors, false);
    }
  }
  return errors;
}

function validateItem(
  raw: unknown,
  seenKeys: Set<string>,
  errors: string[],
  isSubItem: boolean,
): void {
  if (typeof raw !== 'object' || raw === null) {
    errors.push('Item must be an object');
    return;
  }
  const item = raw as Record<string, unknown>;
  const key = item.key;
  if (typeof key !== 'string' || key.trim().length === 0) {
    errors.push('Item missing key');
    return;
  }
  if (!isSubItem) {
    if (seenKeys.has(key)) errors.push(`Duplicate item key: ${key}`);
    seenKeys.add(key);
  }
  const type = item.type;
  if (typeof type !== 'string' || !ALLOWED_ITEM_TYPES.has(type)) {
    errors.push(`Item "${key}" invalid type "${String(type)}"`);
    return;
  }
  if (
    item.defaultFrom !== undefined &&
    !ALLOWED_DEFAULT_SOURCES.has(String(item.defaultFrom))
  ) {
    errors.push(`Item "${key}" invalid defaultFrom "${String(item.defaultFrom)}"`);
  }
  if (item.visibleIf && typeof item.visibleIf === 'object') {
    const vf = item.visibleIf as Record<string, unknown>;
    for (const grp of ['all', 'any']) {
      const rules = vf[grp];
      if (!Array.isArray(rules)) continue;
      for (const r of rules) {
        const rule = r as Record<string, unknown>;
        if (!ALLOWED_CONDITION_OPS.has(String(rule?.op))) {
          errors.push(`Item "${key}" invalid condition op "${String(rule?.op)}"`);
        }
      }
    }
  }
  if ((type === 'photoSlot' || type === 'documentSlot') && item.source !== 'camera_only') {
    errors.push(`Slot "${key}" must have source="camera_only"`);
  }
  if (
    typeof item.min === 'number' &&
    typeof item.max === 'number' &&
    item.min > item.max
  ) {
    errors.push(`Item "${key}" has min > max`);
  }
  if (type === 'group') {
    if (!Array.isArray(item.items) || item.items.length === 0) {
      errors.push(`Group "${key}" must have non-empty items`);
    } else {
      for (const sub of item.items) {
        validateItem(sub, seenKeys, errors, true);
      }
    }
  }
}

export async function publishFormSchema(schemaPath: string): Promise<{
  schemaId: string;
  version: number;
  alreadyExists: boolean;
}> {
  if (!process.env.FIRESTORE_EMULATOR_HOST && !process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8085';
  }
  const projectId =
    process.env.GCLOUD_PROJECT ||
    process.env.FIREBASE_PROJECT_ID ||
    'accitrack-dev';

  if (getApps().length === 0) {
    initializeApp({ projectId });
  }
  const db = getFirestore();

  const resolvedPath = path.resolve(schemaPath);
  const raw = JSON.parse(fs.readFileSync(resolvedPath, 'utf8')) as Record<
    string,
    unknown
  >;
  const errors = validateFormSchemaJson(raw);
  if (errors.length > 0) {
    throw new Error(`Invalid form schema (${errors.length}):\n- ${errors.join('\n- ')}`);
  }

  const schemaId = String(raw.schemaId);
  const version = Number(raw.version);
  const status = String(raw.status);

  const schemaRef = db.collection('formSchemas').doc(schemaId);
  const versionRef = schemaRef.collection('versions').doc(String(version));

  const existing = await versionRef.get();
  if (existing.exists) {
    await schemaRef.set(
      {
        schemaId,
        currentVersion: version,
        status,
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true },
    );
    return { schemaId, version, alreadyExists: true };
  }

  await versionRef.create({
    ...raw,
    publishedAt: FieldValue.serverTimestamp(),
  });
  await schemaRef.set(
    {
      schemaId,
      currentVersion: version,
      status,
      updatedAt: FieldValue.serverTimestamp(),
    },
    { merge: true },
  );

  return { schemaId, version, alreadyExists: false };
}

if (
  process.argv[1]?.endsWith('publish_form_schema.ts') ||
  process.argv[1]?.endsWith('publish_form_schema.js')
) {
  const target =
    process.argv[2] ??
    path.resolve(process.cwd(), '../apps/mobile/assets/forms/claim_form.v1.json');
  publishFormSchema(target)
    .then((res) => {
      console.log(
        res.alreadyExists
          ? `✓ formSchemas/${res.schemaId}/versions/${res.version} already published (immutable).`
          : `✓ Published formSchemas/${res.schemaId}/versions/${res.version}.`,
      );
      process.exit(0);
    })
    .catch((err) => {
      console.error('Failed to publish form schema:', err);
      process.exit(1);
    });
}
