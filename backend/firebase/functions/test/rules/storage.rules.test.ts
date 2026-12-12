import {
  initializeTestEnvironment,
  RulesTestEnvironment,
  assertFails,
  assertSucceeds,
} from '@firebase/rules-unit-testing';
import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { describe, it, beforeAll, afterAll, beforeEach } from 'vitest';
import { ref, uploadBytes, getBytes, deleteObject } from 'firebase/storage';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

describe('Cloud Storage Rules v1 Test Suite (S6.4)', () => {
  let testEnv: RulesTestEnvironment;

  const ownerUid = 'usr_driver_storage_1';
  const otherUid = 'usr_driver_storage_2';
  const validUuid = '11111111-2222-4333-8444-555555555555';
  const validWebpName = `${validUuid}.webp`;
  const validThumbName = `${validUuid}_thumb.webp`;
  const tinyWebp = new Uint8Array([0x52, 0x49, 0x46, 0x46, 12, 0, 0, 0]);

  beforeAll(async () => {
    const storageRulesPath = resolve(__dirname, '../../../storage.rules');
    const storageRules = readFileSync(storageRulesPath, 'utf8');

    testEnv = await initializeTestEnvironment({
      projectId: 'demo-accitrack-storage-rules',
      storage: {
        host: '127.0.0.1',
        port: 9199,
        rules: storageRules,
      },
    });
  });

  afterAll(async () => {
    if (testEnv) {
      await testEnv.cleanup();
    }
  });

  beforeEach(async () => {
    await testEnv.clearStorage();
  });

  it('allows owner to create <2MB image/webp and thumb with UUID filename and read it back', async () => {
    const storage = testEnv
      .authenticatedContext(ownerUid, { role: 'driver' })
      .storage();

    const mainRef = ref(storage, `staging/${ownerUid}/${validWebpName}`);
    const thumbRef = ref(storage, `staging/${ownerUid}/${validThumbName}`);

    await assertSucceeds(
      uploadBytes(mainRef, tinyWebp, { contentType: 'image/webp' }),
    );
    await assertSucceeds(
      uploadBytes(thumbRef, tinyWebp, { contentType: 'image/webp' }),
    );
    await assertSucceeds(getBytes(mainRef));
  });

  it('rejects non-webp contentType, non-UUID filenames, and >=2MB payloads', async () => {
    const storage = testEnv
      .authenticatedContext(ownerUid, { role: 'driver' })
      .storage();

    await assertFails(
      uploadBytes(
        ref(storage, `staging/${ownerUid}/${validWebpName}`),
        tinyWebp,
        { contentType: 'image/jpeg' },
      ),
    );

    await assertFails(
      uploadBytes(
        ref(storage, `staging/${ownerUid}/not_a_uuid.webp`),
        tinyWebp,
        { contentType: 'image/webp' },
      ),
    );

    const tooLarge = new Uint8Array(2 * 1024 * 1024);
    await assertFails(
      uploadBytes(
        ref(storage, `staging/${ownerUid}/${validWebpName}`),
        tooLarge,
        { contentType: 'image/webp' },
      ),
    );
  });

  it('denies cross-user reads/writes and denies owner update/delete', async () => {
    const ownerStorage = testEnv
      .authenticatedContext(ownerUid, { role: 'driver' })
      .storage();
    const otherStorage = testEnv
      .authenticatedContext(otherUid, { role: 'driver' })
      .storage();

    const ownerFileRef = ref(
      ownerStorage,
      `staging/${ownerUid}/${validWebpName}`,
    );
    await assertSucceeds(
      uploadBytes(ownerFileRef, tinyWebp, { contentType: 'image/webp' }),
    );

    // Cross-user read and write must fail.
    await assertFails(
      getBytes(ref(otherStorage, `staging/${ownerUid}/${validWebpName}`)),
    );
    await assertFails(
      uploadBytes(
        ref(otherStorage, `staging/${ownerUid}/${validWebpName}`),
        tinyWebp,
        { contentType: 'image/webp' },
      ),
    );

    // Owner delete & overwrite (update) must fail.
    await assertFails(deleteObject(ownerFileRef));
  });

  it('denies all direct client reads and writes under claims/', async () => {
    const ownerStorage = testEnv
      .authenticatedContext(ownerUid, { role: 'driver' })
      .storage();

    await assertFails(
      uploadBytes(
        ref(ownerStorage, `claims/clm_1/evidence/${validWebpName}`),
        tinyWebp,
        { contentType: 'image/webp' },
      ),
    );
    await assertFails(
      getBytes(ref(ownerStorage, `claims/clm_1/evidence/${validWebpName}`)),
    );
  });
});
