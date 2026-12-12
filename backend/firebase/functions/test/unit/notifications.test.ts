import { describe, expect, it, vi } from 'vitest';
import type { JobQueue } from '../../src/core/jobQueue.js';
import { renderNotification } from '../../src/modules/notifications/i18n.js';
import type { BackendPushGateway } from '../../src/modules/notifications/pushGateway.js';
import { sendNotificationHandler } from '../../src/modules/notifications/sendNotificationJob.js';
import { handleClaimStatusUpdated } from '../../src/modules/notifications/triggers.js';

function createMockNotifDb(opts: {
  locale?: string;
  deviceTokens?: string[];
}) {
  const deletedDeviceIds: string[] = [];
  const writtenNotifs: Array<Record<string, unknown>> = [];

  const devicesDocs = (opts.deviceTokens ?? []).map((tok, i) => ({
    id: `dev_${i}_${tok}`,
    data: () => ({ fcmToken: tok }),
  }));

  const db = {
    collection: (name: string) => {
      if (name !== 'users') throw new Error(`Unexpected collection ${name}`);
      return {
        doc: (_uid: string) => ({
          get: async () => ({
            exists: true,
            data: () => ({ locale: opts.locale }),
          }),
          collection: (sub: string) => {
            if (sub === 'devices') {
              return {
                get: async () => ({ docs: devicesDocs }),
                doc: (id: string) => ({ id }),
              };
            }
            if (sub === 'notifications') {
              return {
                doc: () => ({
                  id: 'notif_generated_1',
                  set: async (data: Record<string, unknown>) => {
                    writtenNotifs.push(data);
                  },
                }),
              };
            }
            throw new Error(`Unexpected sub ${sub}`);
          },
        }),
      };
    },
    batch: () => ({
      delete: (ref: { id: string }) => {
        deletedDeviceIds.push(ref.id);
      },
      commit: async () => {},
    }),
  };

  return { db, deletedDeviceIds, writtenNotifs };
}

describe('Notifications i18n, sendNotificationJob & triggers (S7.4)', () => {
  it('renders notifications in Arabic, French, and English', () => {
    const ar = renderNotification('ar', 'status_changed', {
      claimNumber: 'ACC-2026-000010',
      status: 'approved',
    });
    expect(ar.locale).toBe('ar');
    expect(ar.channelId).toBe('claims');
    expect(ar.title).toContain('ACC-2026-000010');
    expect(ar.body).toContain('تمت الموافقة');

    const fr = renderNotification('fr', 'claim_sent', {
      claimNumber: 'ACC-2026-000010',
    });
    expect(fr.title).toBe('Dossier envoyé');
    expect(fr.body).toContain('ACC-2026-000010');

    const en = renderNotification('en', 'evidence_added', {
      claimNumber: 'ACC-2026-000010',
      count: 2,
    });
    expect(en.title).toBe('New documents added');
    expect(en.body).toContain('2 document(s)');
  });

  it('prunes dead tokens and writes users/{uid}/notifications/{id}', async () => {
    const { db, deletedDeviceIds, writtenNotifs } = createMockNotifDb({
      locale: 'ar',
      deviceTokens: ['tok_good', 'tok_dead'],
    });

    const gateway: BackendPushGateway = {
      sendMulticast: vi.fn(async () => ({
        invalidTokens: ['tok_dead'],
        sentCount: 1,
      })),
    };

    const res = await sendNotificationHandler(
      {
        uid: 'drv_1',
        type: 'status_changed',
        args: { claimNumber: 'ACC-2026-000007', status: 'requires_info' },
        deepLink: 'accitrack://claims/clm_7',
      },
      {
        db: db as unknown as Parameters<typeof sendNotificationHandler>[1]['db'],
        gateway,
        isEmulator: false,
      },
    );

    expect(res.prunedTokens).toBe(1);
    expect(deletedDeviceIds).toEqual(['dev_1_tok_dead']);
    expect(writtenNotifs).toHaveLength(1);
    expect(writtenNotifs[0].type).toBe('status_changed');
    expect(writtenNotifs[0].deepLink).toBe('accitrack://claims/clm_7');
    expect(writtenNotifs[0].bodyKey).toContain('معلومات مطلوبة');
  });

  it('onClaimStatusChanged enqueues status_changed only when status changes', async () => {
    const enqueueNotification = vi.fn(async () => {});
    const jobQueue = {
      enqueueVerifyEvidence: vi.fn(async () => {}),
      enqueueNotification,
    } as unknown as JobQueue;

    // Same status -> no-op
    const unchanged = await handleClaimStatusUpdated(
      'clm_1',
      { status: 'submitted', driverUid: 'drv_1', claimNumber: 'ACC-1' },
      { status: 'submitted', driverUid: 'drv_1', claimNumber: 'ACC-1' },
      { jobQueue },
    );
    expect(unchanged).toBe(false);
    expect(enqueueNotification).not.toHaveBeenCalled();

    // Changed status -> enqueues notification
    const changed = await handleClaimStatusUpdated(
      'clm_1',
      { status: 'submitted', driverUid: 'drv_1', claimNumber: 'ACC-1' },
      { status: 'under_review', driverUid: 'drv_1', claimNumber: 'ACC-1' },
      { jobQueue },
    );
    expect(changed).toBe(true);
    expect(enqueueNotification).toHaveBeenCalledWith({
      uid: 'drv_1',
      type: 'status_changed',
      args: {
        claimNumber: 'ACC-1',
        status: 'under_review',
        from: 'submitted',
      },
      deepLink: 'accitrack://claims/clm_1',
    });

    // Already handled directly by transitionClaim -> skip duplicate trigger
    enqueueNotification.mockClear();
    const skipped = await handleClaimStatusUpdated(
      'clm_1',
      { status: 'under_review', driverUid: 'drv_1', claimNumber: 'ACC-1' },
      {
        status: 'requires_info',
        driverUid: 'drv_1',
        claimNumber: 'ACC-1',
        lastTransitionBy: 'transitionClaim',
      },
      { jobQueue },
    );
    expect(skipped).toBe(false);
    expect(enqueueNotification).not.toHaveBeenCalled();
  });
});
