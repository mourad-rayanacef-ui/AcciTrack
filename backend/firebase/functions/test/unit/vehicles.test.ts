import { describe, it, expect, beforeEach, vi } from 'vitest';
import {
  DeleteVehicleInput,
  VerifyPolicyInput,
} from '../../src/modules/vehicles/schemas.js';
import { handleDeleteVehicle } from '../../src/modules/vehicles/deleteVehicle.js';
import { handleVerifyPolicy } from '../../src/modules/vehicles/verifyPolicy.js';
import { SystemClock, type Ctx } from '../../src/core/context.js';
import { AppError } from '../../src/core/errors.js';

describe('Vehicles Module Callables', () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  describe('Validation Schemas', () => {
    it('validates DeleteVehicleInput correctly', () => {
      const valid = { vehicleId: 'veh_123' };
      const result = DeleteVehicleInput.safeParse(valid);
      expect(result.success).toBe(true);
    });

    it('rejects empty vehicleId in DeleteVehicleInput', () => {
      const invalid = { vehicleId: '   ' };
      const result = DeleteVehicleInput.safeParse(invalid);
      expect(result.success).toBe(false);
    });

    it('rejects unknown fields in strict DeleteVehicleInput', () => {
      const invalid = { vehicleId: 'veh_123', extra: true };
      const result = DeleteVehicleInput.safeParse(invalid);
      expect(result.success).toBe(false);
    });

    it('validates VerifyPolicyInput correctly', () => {
      const valid = {
        vehicleId: 'veh_123',
        claimId: 'clm_456',
        result: 'verified',
        note: 'Policy active and verified with ATLAS portal',
      };
      const result = VerifyPolicyInput.safeParse(valid);
      expect(result.success).toBe(true);
    });

    it('validates VerifyPolicyInput with rejected result', () => {
      const valid = {
        vehicleId: 'veh_123',
        claimId: 'clm_456',
        result: 'rejected',
      };
      const result = VerifyPolicyInput.safeParse(valid);
      expect(result.success).toBe(true);
    });

    it('rejects invalid result in VerifyPolicyInput', () => {
      const invalid = {
        vehicleId: 'veh_123',
        claimId: 'clm_456',
        result: 'pending',
      };
      const result = VerifyPolicyInput.safeParse(invalid);
      expect(result.success).toBe(false);
    });
  });

  describe('handleDeleteVehicle', () => {
    it('throws unauthenticated if no uid in context', async () => {
      const ctx = {
        uid: '',
        db: {} as any,
        input: { vehicleId: 'veh_01' },
      } as unknown as Ctx;

      await expect(handleDeleteVehicle(ctx)).rejects.toThrow(
        /User must be authenticated/,
      );
    });

    it('throws not-found if vehicle does not exist', async () => {
      const mockGet = vi.fn().mockResolvedValue({ exists: false });
      const mockVehicleDoc = { get: mockGet };
      const mockCollection = vi.fn().mockImplementation((col: string) => {
        if (col === 'vehicles') {
          return { doc: () => mockVehicleDoc };
        }
        return {};
      });

      const ctx = {
        uid: 'usr_01',
        db: {
          collection: mockCollection,
        } as any,
        input: { vehicleId: 'veh_not_found' },
      } as unknown as Ctx;

      await expect(handleDeleteVehicle(ctx)).rejects.toThrow(/Vehicle not found/);
    });

    it('refuses deletion if open claims reference the vehicle', async () => {
      const mockVehicleGet = vi.fn().mockResolvedValue({
        exists: true,
        data: () => ({ ownerUid: 'usr_01' }),
      });
      const mockVehicleDoc = vi.fn().mockReturnValue({ get: mockVehicleGet });

      const mockClaimsGet = vi.fn().mockResolvedValue({
        empty: false,
        docs: [{ id: 'clm_open_01' }],
      });
      const mockClaimsQuery = {
        where: vi.fn().mockReturnThis(),
        limit: vi.fn().mockReturnThis(),
        get: mockClaimsGet,
      };

      const mockCollection = vi.fn().mockImplementation((col: string) => {
        if (col === 'vehicles') {
          return { doc: mockVehicleDoc };
        }
        if (col === 'claims') {
          return mockClaimsQuery;
        }
        return {};
      });

      const ctx = {
        uid: 'usr_01',
        db: {
          collection: mockCollection,
        } as any,
        input: { vehicleId: 'veh_01' },
      } as unknown as Ctx;

      await expect(handleDeleteVehicle(ctx)).rejects.toThrow(
        /Cannot delete vehicle referenced by an open claim/,
      );
    });

    it('deletes vehicle when no open claims exist', async () => {
      const mockDelete = vi.fn().mockResolvedValue(undefined);
      const mockVehicleGet = vi.fn().mockResolvedValue({
        exists: true,
        data: () => ({ ownerUid: 'usr_01' }),
      });
      const mockVehicleDoc = vi.fn().mockReturnValue({
        get: mockVehicleGet,
        delete: mockDelete,
      });

      const mockClaimsGet = vi.fn().mockResolvedValue({
        empty: true,
        docs: [],
      });
      const mockClaimsQuery = {
        where: vi.fn().mockReturnThis(),
        limit: vi.fn().mockReturnThis(),
        get: mockClaimsGet,
      };

      const mockCollection = vi.fn().mockImplementation((col: string) => {
        if (col === 'vehicles') {
          return { doc: mockVehicleDoc };
        }
        if (col === 'claims') {
          return mockClaimsQuery;
        }
        return {};
      });

      const ctx = {
        uid: 'usr_01',
        db: {
          collection: mockCollection,
        } as any,
        input: { vehicleId: 'veh_01' },
      } as unknown as Ctx;

      const result = await handleDeleteVehicle(ctx);
      expect(result.success).toBe(true);
      expect(result.deletedVehicleId).toBe('veh_01');
      expect(mockDelete).toHaveBeenCalled();
    });
  });

  describe('handleVerifyPolicy', () => {
    it('throws permission-denied if caller is driver', async () => {
      const ctx = {
        uid: 'usr_driver',
        role: 'driver',
        input: {
          vehicleId: 'veh_01',
          claimId: 'clm_01',
          result: 'verified',
        },
      } as unknown as Ctx;

      await expect(handleVerifyPolicy(ctx)).rejects.toThrow(
        /Only adjusters can verify insurance policies/,
      );
    });

    it('throws not-found if claim does not exist', async () => {
      const mockTx = {
        get: vi.fn().mockResolvedValue({ exists: false }),
        update: vi.fn(),
      };

      const ctx = {
        uid: 'usr_adj_01',
        role: 'adjuster',
        claims: { insurerId: 'ins_atlas' },
        db: {
          collection: vi.fn().mockReturnValue({
            doc: vi.fn().mockReturnValue({}),
          }),
          runTransaction: vi.fn().mockImplementation((cb) => cb(mockTx)),
        } as any,
        input: {
          vehicleId: 'veh_01',
          claimId: 'clm_not_found',
          result: 'verified',
        },
      } as unknown as Ctx;

      await expect(handleVerifyPolicy(ctx)).rejects.toThrow(/Claim not found/);
    });

    it('throws permission-denied on tenant mismatch', async () => {
      const mockTx = {
        get: vi.fn().mockResolvedValue({
          exists: true,
          data: () => ({
            insurerId: 'ins_saa',
            ownerUid: 'usr_driver_01',
          }),
        }),
        update: vi.fn(),
      };

      const ctx = {
        uid: 'usr_adj_01',
        role: 'adjuster',
        claims: { insurerId: 'ins_atlas' },
        db: {
          collection: vi.fn().mockReturnValue({
            doc: vi.fn().mockReturnValue({}),
          }),
          runTransaction: vi.fn().mockImplementation((cb) => cb(mockTx)),
        } as any,
        input: {
          vehicleId: 'veh_01',
          claimId: 'clm_saa_01',
          result: 'verified',
        },
      } as unknown as Ctx;

      await expect(handleVerifyPolicy(ctx)).rejects.toThrow(/Tenant mismatch/);
    });

    it('rejects admin role on verifyPolicy (read-only)', async () => {
      const ctx = {
        uid: 'usr_adm_01',
        role: 'admin',
        claims: { insurerId: 'ins_atlas' },
        db: {} as any,
        input: {
          vehicleId: 'veh_01',
          claimId: 'clm_01',
          result: 'verified',
        },
      } as unknown as Ctx;

      await expect(handleVerifyPolicy(ctx)).rejects.toThrow(
        /Only adjusters can verify/,
      );
    });

    it('updates both claim and vehicle policy verification in transaction', async () => {
      const claimData = {
        insurerId: 'ins_atlas',
        ownerUid: 'usr_driver_01',
      };
      const vehicleData = {
        make: 'Renault',
        model: 'Clio',
      };

      const mockTx = {
        get: vi.fn().mockImplementation((ref) => {
          if (ref.id === 'clm_01') {
            return Promise.resolve({
              exists: true,
              data: () => claimData,
            });
          }
          return Promise.resolve({
            exists: true,
            data: () => vehicleData,
          });
        }),
        update: vi.fn(),
      };

      const mockClaimDoc = { id: 'clm_01' };
      const mockVehicleDoc = { id: 'veh_01' };

      const mockCollection = vi.fn().mockImplementation((col: string) => {
        if (col === 'claims') {
          return { doc: () => mockClaimDoc };
        }
        if (col === 'vehicles') {
          return { doc: () => mockVehicleDoc };
        }
        return {};
      });

      const ctx = {
        uid: 'usr_adj_01',
        role: 'adjuster',
        claims: { insurerId: 'ins_atlas' },
        db: {
          collection: mockCollection,
          runTransaction: vi.fn().mockImplementation((cb) => cb(mockTx)),
        } as any,
        input: {
          vehicleId: 'veh_01',
          claimId: 'clm_01',
          result: 'verified',
          note: 'Verified in system',
        },
      } as unknown as Ctx;

      const result = await handleVerifyPolicy(ctx);
      expect(result.success).toBe(true);
      expect(result.status).toBe('verified');
      expect(result.verifiedBy).toBe('usr_adj_01');
      expect(mockTx.update).toHaveBeenCalledTimes(2);
    });
  });
});
