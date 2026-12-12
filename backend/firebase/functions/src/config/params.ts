import { defineString } from 'firebase-functions/params';

export const APP_ENV = defineString('APP_ENV', { default: 'dev' });
