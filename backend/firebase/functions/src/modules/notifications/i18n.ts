import { existsSync, readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

export type SupportedLocale = 'ar' | 'fr' | 'en';

interface I18nBundle {
  channels: Record<string, string>;
  statuses: Record<string, string>;
  templates: Record<string, { title: string; body: string }>;
}

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

const cache = new Map<SupportedLocale, I18nBundle>();

export function normalizeLocale(raw: unknown): SupportedLocale {
  const s = typeof raw === 'string' ? raw.trim().toLowerCase() : '';
  if (s === 'ar' || s === 'fr' || s === 'en') {
    return s;
  }
  return 'fr';
}

function loadBundle(locale: SupportedLocale): I18nBundle {
  const cached = cache.get(locale);
  if (cached) return cached;

  const directPath = resolve(__dirname, 'i18n', `${locale}.json`);
  const srcFallbackPath = resolve(
    __dirname,
    '../../../../src/modules/notifications/i18n',
    `${locale}.json`,
  );
  const pathToRead = existsSync(directPath) ? directPath : srcFallbackPath;
  const parsed = JSON.parse(readFileSync(pathToRead, 'utf8')) as I18nBundle;
  cache.set(locale, parsed);
  return parsed;
}

function interpolate(
  template: string,
  args: Record<string, unknown>,
): string {
  return template.replace(/\{([A-Za-z0-9_]+)\}/g, (_match, key: string) => {
    const val = args[key];
    return val === undefined || val === null ? '' : String(val);
  });
}

export interface RenderedNotification {
  locale: SupportedLocale;
  channelId: string;
  title: string;
  body: string;
}

export function renderNotification(
  rawLocale: unknown,
  type: string,
  args: Record<string, unknown> = {},
): RenderedNotification {
  const locale = normalizeLocale(rawLocale);
  const bundle = loadBundle(locale);

  const templateKey =
    typeof args.templateVariant === 'string' &&
    bundle.templates[args.templateVariant]
      ? args.templateVariant
      : type;

  const tpl = bundle.templates[templateKey] ??
    bundle.templates[type] ?? {
      title: type,
      body: '',
    };

  const enrichedArgs: Record<string, unknown> = { ...args };
  if (typeof args.status === 'string' && !args.statusLabel) {
    enrichedArgs.statusLabel = bundle.statuses[args.status] ?? args.status;
  }

  const channelId = bundle.channels[type] ?? 'claims';

  return {
    locale,
    channelId,
    title: interpolate(tpl.title, enrichedArgs),
    body: interpolate(tpl.body, enrichedArgs),
  };
}
