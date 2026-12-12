import { onCall, type CallableOptions } from 'firebase-functions/v2/https';
import { REGION } from '../config/regions.js';
import { buildCtx, type Handler, type Middleware } from './context.js';
import { composeMiddleware } from './middleware/chain.js';

export function callable(
  opts: CallableOptions,
  mws: Middleware[],
  handler: Handler,
) {
  return onCall(
    {
      region: REGION,
      enforceAppCheck: opts.enforceAppCheck ?? false,
      ...opts,
    },
    async (req) => {
      const ctx = buildCtx(req);
      return composeMiddleware(mws, handler)(ctx);
    },
  );
}
