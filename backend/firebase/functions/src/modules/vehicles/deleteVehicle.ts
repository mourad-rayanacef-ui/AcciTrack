import type { Ctx } from '../../core/context.js';
import { AppError } from '../../core/errors.js';
import type { DeleteVehicleInput } from './schemas.js';

export async function handleDeleteVehicle(ctx: Ctx) {
  const input = ctx.input as DeleteVehicleInput;
  const uid = ctx.uid;

  if (!uid) {
    throw new AppError('unauthenticated', 'User must be authenticated');
  }

  const vehicleRef = ctx.db.collection('vehicles').doc(input.vehicleId);

  const vehicleSnap = await vehicleRef.get();
  if (!vehicleSnap.exists) {
    throw new AppError('not-found', 'Vehicle not found');
  }

  const vehicleData = vehicleSnap.data()!;
  if (vehicleData.ownerUid !== uid && ctx.role !== 'platform_admin') {
    throw new AppError(
      'permission-denied',
      'Cannot delete vehicle owned by another driver',
    );
  }

  const openClaimsSnap = await ctx.db
    .collection('claims')
    .where('ownerUid', '==', uid)
    .where('vehicleId', '==', input.vehicleId)
    .where('status', 'not-in', ['closed', 'withdrawn'])
    .limit(1)
    .get();

  if (!openClaimsSnap.empty) {
    throw new AppError(
      'failed-precondition',
      'Cannot delete vehicle referenced by an open claim',
    );
  }

  await vehicleRef.delete();

  return {
    success: true,
    deletedVehicleId: input.vehicleId,
  };
}
