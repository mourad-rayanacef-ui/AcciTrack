import { HttpsError, FunctionsErrorCode } from 'firebase-functions/v2/https';

export class AppError extends HttpsError {
  constructor(code: FunctionsErrorCode, message: string, details?: unknown) {
    super(code, message, details);
  }
}
