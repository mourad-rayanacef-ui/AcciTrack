import { describe, it, expect, beforeEach, vi } from 'vitest';
import {
  CompleteProfileInput,
  RegisterDeviceInput,
  DeleteAccountInput,
} from '../../src/modules/users/schemas.js';
import { handleCompleteProfile } from '../../src/modules/users/completeProfile.js';
import { handleRegisterDevice } from '../../src/modules/users/registerDevice.js';
import { handleRequestDataExport } from '../../src/modules/users/requestDataExport.js';
import { handleDeleteAccount } from '../../src/modules/users/deleteAccount.js';
import {
  withRateLimit,
  resetRateLimits,
} from '../../src/core/middleware/chain.js';
import { SystemClock, type Ctx } from '../../src/core/context.js';

describe('User Module Callables', () => {
  beforeEach(() => {
    resetRateLimits();
    vi.clearAllMocks();
  });

  describe('Validation Schemas', () => {
    it('validates CompleteProfileInput correctly', () => {
      const valid = {
        consentVersion: '1.0.0',
        fullName: 'Ahmed Benali',
        preferredLanguage: 'ar',
        analyticsConsent: true,
      };

      const result = CompleteProfileInput.safeParse(valid);
      expect(result.success).toBe(true);
    });

    it('rejects short name in CompleteProfileInput', () => {
      const invalid = {
        consentVersion: '1.0.0',
        fullName: 'A',
        preferredLanguage: 'ar',
      };

      const result = CompleteProfileInput.safeParse(invalid);
      expect(result.success).toBe(false);
    });

    it('rejects unknown fields in strict CompleteProfileInput', () => {
      const invalid = {
        consentVersion: '1.0.0',
        fullName: 'Ahmed Benali',
        preferredLanguage: 'fr',
        extraField: 123,
      };

      const result = CompleteProfileInput.safeParse(invalid);
      expect(result.success).toBe(false);
    });

    it('validates RegisterDeviceInput correctly', () => {
      const valid = {
        fcmToken: 'token_1234567890_abcdef',
        platform: 'android',
        appVersion: '1.0.0',
        locale: 'fr',
      };

      const result = RegisterDeviceInput.safeParse(valid);
      expect(result.success).toBe(true);
    });
  });

  describe('Rate Limiter', () => {
    it('enforces limit per window', async () => {
      const mw = withRateLimit('test_op', { limit: 2, windowSec: 60 });
      const ctx: Ctx = {
        req: { data: {} } as any,
        uid: 'user_rate_limit',
        role: 'driver',
        claims: {},
        db: {} as any,
        clock: new SystemClock(),
      };

      const handler = async () => 'ok';
      const wrapped = mw(handler);

      expect(await wrapped(ctx)).toBe('ok');
      expect(await wrapped(ctx)).toBe('ok');
      await expect(wrapped(ctx)).rejects.toThrow('Rate limit exceeded');
    });
  });

  describe('handleRegisterDevice', () => {
    it('upserts device token under user doc', async () => {
      const setMock = vi.fn().mockResolvedValue(undefined);
      const docMock = vi.fn().mockReturnValue({ set: setMock });
      const devicesMock = vi.fn().mockReturnValue({ doc: docMock });
      const userDocMock = vi.fn().mockReturnValue({ collection: devicesMock });
      const usersColMock = vi.fn().mockReturnValue({ doc: userDocMock });

      const mockDb = {
        collection: usersColMock,
      } as any;

      const ctx: Ctx = {
        req: { data: {} } as any,
        uid: 'user_abc',
        role: 'driver',
        claims: {},
        db: mockDb,
        clock: new SystemClock(),
        input: {
          fcmToken: 'fcm_test_token_12345',
          platform: 'android',
          appVersion: '1.0.0',
          locale: 'ar',
        },
      };

      const res = await handleRegisterDevice(ctx);
      expect(res).toEqual({ success: true });
      expect(usersColMock).toHaveBeenCalledWith('users');
      expect(userDocMock).toHaveBeenCalledWith('user_abc');
      expect(devicesMock).toHaveBeenCalledWith('devices');
      expect(docMock).toHaveBeenCalledWith('fcm_test_token_12345');
      expect(setMock).toHaveBeenCalled();
    });
  });

  describe('handleCompleteProfile', () => {
    it('completes profile and links pending subscription if exists', async () => {
      const userRefMock = {
        collection: vi.fn().mockReturnValue({
          doc: vi.fn().mockReturnValue({ id: 'current' }),
        }),
      };
      const pendingSubRefMock = { id: '+213555123456' };

      const txMock = {
        get: vi.fn().mockImplementation((ref) => {
          if (ref === pendingSubRefMock) {
            return Promise.resolve({
              exists: true,
              data: () => ({
                planId: 'plan_gold',
                status: 'active',
                source: 'insurer',
              }),
            });
          }
          return Promise.resolve({ exists: false });
        }),
        set: vi.fn(),
        delete: vi.fn(),
      };

      const mockDb = {
        collection: vi.fn().mockImplementation((col: string) => {
          if (col === 'users') {
            return { doc: vi.fn().mockReturnValue(userRefMock) };
          }
          if (col === 'pendingSubscriptions') {
            return { doc: vi.fn().mockReturnValue(pendingSubRefMock) };
          }
          return {};
        }),
        runTransaction: vi.fn().mockImplementation(async (cb) => cb(txMock)),
      } as any;

      const ctx: Ctx = {
        req: {
          auth: {
            token: { phone_number: '+213555123456' },
          },
        } as any,
        uid: 'user_driver_1',
        role: 'driver',
        claims: {},
        db: mockDb,
        clock: new SystemClock(),
        input: {
          consentVersion: '1.0.0',
          fullName: 'Mohamed Brahimi',
          preferredLanguage: 'ar',
          analyticsConsent: true,
        },
      };

      const result = await handleCompleteProfile(ctx);
      expect(result).toEqual({ success: true, role: 'driver' });
      expect(txMock.delete).toHaveBeenCalledWith(pendingSubRefMock);
      expect(txMock.set).toHaveBeenCalledTimes(2); // subscription + user doc
    });
  });

  describe('Privacy Callables (S2.9)', () => {
    it('validates DeleteAccountInput schema correctly', () => {
      const valid = {
        confirmation: 'DELETE',
        reason: 'Switching cars',
      };
      expect(DeleteAccountInput.safeParse(valid).success).toBe(true);

      const validFrench = {
        confirmation: 'SUPPRIMER',
      };
      expect(DeleteAccountInput.safeParse(validFrench).success).toBe(true);

      const validArabic = {
        confirmation: 'حذف',
      };
      expect(DeleteAccountInput.safeParse(validArabic).success).toBe(true);

      const emptyConf = {
        confirmation: '',
      };
      expect(DeleteAccountInput.safeParse(emptyConf).success).toBe(false);
    });

    it('handleRequestDataExport enqueues export_user_data job', async () => {
      const setMock = vi.fn().mockResolvedValue(undefined);
      const mockDb = {
        collection: vi.fn().mockReturnValue({
          doc: vi.fn().mockReturnValue({
            id: 'job_export_999',
            set: setMock,
          }),
        }),
      } as any;

      const ctx: Ctx = {
        req: {} as any,
        uid: 'user_driver_77',
        role: 'driver',
        claims: {},
        db: mockDb,
        clock: new SystemClock(),
        input: {},
      };

      const res = await handleRequestDataExport(ctx);
      expect(res.jobId).toBe('job_export_999');
      expect(res.status).toBe('queued');
      expect(mockDb.collection).toHaveBeenCalledWith('jobs');
      expect(setMock).toHaveBeenCalledWith(
        expect.objectContaining({
          type: 'export_user_data',
          uid: 'user_driver_77',
          status: 'queued',
        }),
      );
    });

    it('handleDeleteAccount soft-deletes user with 30-day window and schedules purge job', async () => {
      const txMock = {
        set: vi.fn(),
      };
      const mockDb = {
        collection: vi.fn().mockReturnValue({
          doc: vi.fn().mockReturnValue({ id: 'job_delete_111' }),
        }),
        runTransaction: vi.fn().mockImplementation(async (cb) => cb(txMock)),
      } as any;

      const ctx: Ctx = {
        req: {} as any,
        uid: 'user_driver_88',
        role: 'driver',
        claims: {},
        db: mockDb,
        clock: new SystemClock(),
        input: {
          confirmation: 'DELETE',
          reason: 'No longer needed',
        },
      };

      const res = await handleDeleteAccount(ctx);
      expect(res.success).toBe(true);
      expect(res.softDeleteDays).toBe(30);
      expect(txMock.set).toHaveBeenCalledTimes(2); // user soft-delete + purge job
    });

    it('handleDeleteAccount rejects mismatched confirmation keyword', async () => {
      const ctx: Ctx = {
        req: {} as any,
        uid: 'user_driver_88',
        role: 'driver',
        claims: {},
        db: {} as any,
        clock: new SystemClock(),
        input: {
          confirmation: 'WRONG_KEYWORD',
        },
      };

      await expect(handleDeleteAccount(ctx)).rejects.toThrow(
        'Confirmation keyword must match DELETE, SUPPRIMER, or حذف.',
      );
    });

    it('enforces 2/day rate limit on privacy callables', async () => {
      const nextMock = vi.fn().mockResolvedValue({ success: true });
      const rateLimiter = withRateLimit('requestDataExport', {
        limit: 2,
        windowSec: 86400,
      })(nextMock);

      const ctx: Ctx = {
        req: {} as any,
        uid: 'user_rate_limit_test',
        role: 'driver',
        claims: {},
        db: {} as any,
        clock: new SystemClock(),
        input: {},
      };

      // 1st call -> allowed
      await expect(rateLimiter(ctx)).resolves.toEqual({ success: true });
      // 2nd call -> allowed
      await expect(rateLimiter(ctx)).resolves.toEqual({ success: true });
      // 3rd call within 24h -> rejected with resource-exhausted
      await expect(rateLimiter(ctx)).rejects.toThrow();
    });
  });
});
