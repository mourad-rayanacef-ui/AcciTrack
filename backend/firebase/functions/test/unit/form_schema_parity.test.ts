import fs from 'node:fs';
import path from 'node:path';
import { describe, expect, it } from 'vitest';
import {
  type ClaimFormSchema,
  validateAnswers,
} from '../../src/shared/formSchema.js';

interface FixtureFile {
  name: string;
  now: string;
  wilayaCodes?: string[];
  schema: ClaimFormSchema;
  answers?: Record<string, unknown>;
  groups?: Record<string, Array<Record<string, unknown>>>;
  evidenceSlots?: Record<string, string[]>;
  expectedErrors: Record<string, string>;
  expectedPrunedAnswers?: Record<string, unknown>;
  expectedPrunedGroups?: Record<string, Array<Record<string, unknown>>>;
  expectedPrunedSlots?: Record<string, string[]>;
}

const fixturesDir = path.resolve(
  __dirname,
  '../../../../../shared/form_engine/fixtures',
);

const fixtureFiles = fs
  .readdirSync(fixturesDir)
  .filter((name) => name.endsWith('.json'))
  .sort();

describe('validateAnswers parity against shared/form_engine/fixtures', () => {
  it('contains at least 60 shared JSON fixtures', () => {
    expect(fixtureFiles.length).toBeGreaterThanOrEqual(60);
  });

  for (const fileName of fixtureFiles) {
    const raw = JSON.parse(
      fs.readFileSync(path.join(fixturesDir, fileName), 'utf8'),
    ) as FixtureFile;

    it(raw.name || fileName, () => {
      const result = validateAnswers(
        raw.schema,
        raw.answers ?? {},
        raw.groups ?? {},
        raw.evidenceSlots ?? {},
        {
          now: new Date(raw.now),
          ...(raw.wilayaCodes
            ? { validWilayaCodes: new Set(raw.wilayaCodes) }
            : {}),
        },
      );

      expect(result.errors).toEqual(raw.expectedErrors ?? {});
      expect(result.valid).toBe(
        Object.keys(raw.expectedErrors ?? {}).length === 0,
      );

      if (raw.expectedPrunedAnswers !== undefined) {
        expect(result.pruned.answers).toEqual(raw.expectedPrunedAnswers);
      }
      if (raw.expectedPrunedGroups !== undefined) {
        expect(result.pruned.groups).toEqual(raw.expectedPrunedGroups);
      }
      if (raw.expectedPrunedSlots !== undefined) {
        expect(result.pruned.evidenceSlots).toEqual(raw.expectedPrunedSlots);
      }
    });
  }
});
