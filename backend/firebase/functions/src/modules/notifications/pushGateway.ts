import { getMessaging } from 'firebase-admin/messaging';

export interface MulticastPushMessage {
  tokens: string[];
  title: string;
  body: string;
  channelId: string;
  deepLink: string;
  type: string;
}

export interface PushSendResult {
  invalidTokens: string[];
  sentCount: number;
}

export interface BackendPushGateway {
  sendMulticast(msg: MulticastPushMessage): Promise<PushSendResult>;
}

const DEAD_TOKEN_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
]);

export class FcmBackendPushGateway implements BackendPushGateway {
  async sendMulticast(msg: MulticastPushMessage): Promise<PushSendResult> {
    if (msg.tokens.length === 0) {
      return { invalidTokens: [], sentCount: 0 };
    }

    const res = await getMessaging().sendEachForMulticast({
      tokens: msg.tokens,
      notification: {
        title: msg.title,
        body: msg.body,
      },
      data: {
        type: msg.type,
        deepLink: msg.deepLink,
        channelId: msg.channelId,
      },
      android: {
        notification: {
          channelId: msg.channelId,
        },
      },
    });

    const invalidTokens: string[] = [];
    let sentCount = 0;
    res.responses.forEach((resp, idx) => {
      if (resp.success) {
        sentCount += 1;
      } else if (resp.error && DEAD_TOKEN_CODES.has(resp.error.code)) {
        invalidTokens.push(msg.tokens[idx]);
      }
    });

    return { invalidTokens, sentCount };
  }
}

export class EmulatorNoopPushGateway implements BackendPushGateway {
  async sendMulticast(msg: MulticastPushMessage): Promise<PushSendResult> {
    return { invalidTokens: [], sentCount: msg.tokens.length };
  }
}
