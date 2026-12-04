/**
 * Captura y envio por lotes de errores del navegador.
 *
 * Solo se envian metadatos tecnicos (tipo, mensaje recortado, archivo,
 * linea y ruta). No se envian formularios, tokens ni contenido personal.
 */
type TelemetryLevel = 'error' | 'warning' | 'info';
type TelemetryType =
  | 'javascript_error'
  | 'unhandled_rejection'
  | 'resource_error'
  | 'api_network_error'
  | 'api_http_error'
  | 'react_error';

interface TelemetryEvent {
  level: TelemetryLevel;
  type: TelemetryType;
  message?: string;
  source?: string;
  route?: string;
  line?: number;
  column?: number;
  stack?: string;
}

const API_URL = import.meta.env.VITE_API_URL || '/api';
const MAX_EVENTS_PER_BATCH = 20;
const MAX_TEXT_CHARS = 500;
const MAX_STACK_CHARS = 1200;
const FLUSH_DELAY_MS = 2000;

let queue: TelemetryEvent[] = [];
let flushTimer: number | null = null;
let initialized = false;

function currentRoute(): string {
  // Evita query strings; los datos dinamicos no deben salir del navegador.
  return window.location.pathname.slice(0, 200);
}

function trimPath(value: string | undefined | null): string | undefined {
  if (!value) return undefined;
  try {
    const url = new URL(value, window.location.origin);
    return `${url.pathname}${url.search ? '?[redacted]' : ''}`.slice(0, 120);
  } catch {
    return trimText(value, 120);
  }
}

function trimText(value: string | undefined | null, maxLength = MAX_TEXT_CHARS): string | undefined {
  if (!value) return undefined;
  const clean = value.replace(/Bearer\s+[A-Za-z0-9._-]+/gi, '[token]').trim();
  if (!clean) return undefined;
  return clean.length <= maxLength ? clean : `recortado:${clean.slice(0, maxLength)}`;
}

function trackEvent(event: TelemetryEvent): void {
  if (!initialized || queue.length >= 200) return;
  queue.push({
    ...event,
    message: trimText(event.message),
    source: trimPath(event.source),
    route: trimText(event.route ?? currentRoute(), 200),
    stack: trimText(event.stack, MAX_STACK_CHARS),
  });
  if (flushTimer === null) {
    flushTimer = window.setTimeout(flush, FLUSH_DELAY_MS);
  }
}

function flush(): void {
  flushTimer = null;
  if (!queue.length) return;
  const events = queue.slice(0, MAX_EVENTS_PER_BATCH);
  queue = queue.slice(MAX_EVENTS_PER_BATCH);

  // Si el envio falla no se reintenta automaticamente para evitar un bucle.
  fetch(`${API_URL}/client-logs`, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ events }),
    keepalive: true,
  }).catch(() => {
    // Sin reintento ni consola para no amplificar el error.
  });

  if (queue.length && flushTimer === null) {
    flushTimer = window.setTimeout(flush, FLUSH_DELAY_MS);
  }
}

export function reportClientWarning(type: TelemetryType, message: string): void {
  trackEvent({ level: 'warning', type, message });
}

export function reportClientError(
  type: TelemetryType,
  error: unknown,
  context: Partial<TelemetryEvent> = {},
): void {
  const message = error instanceof Error ? error.message : String(error);
  trackEvent({
    level: 'error',
    type,
    message,
    stack: error instanceof Error ? error.stack : undefined,
    ...context,
  });
}

export function initializeClientTelemetry(): void {
  if (initialized || typeof window === 'undefined') return;
  initialized = true;

  window.addEventListener('error', (event) => {
    if (event.filename) {
      trackEvent({
        level: 'error',
        type: 'javascript_error',
        message: event.message,
        source: event.filename,
        line: event.lineno,
        column: event.colno,
        stack: event.error instanceof Error ? event.error.stack : undefined,
      });
      return;
    }

    const target = event.target as HTMLElement | null;
    const tagName = target?.tagName?.toLowerCase();
    if (tagName === 'script' || tagName === 'link' || tagName === 'img') {
      const element = target as unknown as Partial<HTMLScriptElement & HTMLLinkElement & HTMLImageElement>;
      trackEvent({
        level: 'error',
        type: 'resource_error',
        message: `resource ${tagName}`,
        source: element.src || element.href || 'recurso-desconocido',
      });
    } else {
      trackEvent({
        level: 'error',
        type: 'javascript_error',
        message: event.message,
        source: event.filename,
        line: event.lineno,
        column: event.colno,
      });
    }
  }, { capture: true });

  window.addEventListener('unhandledrejection', (event) => {
    const reason = event.reason;
    trackEvent({
      level: 'error',
      type: 'unhandled_rejection',
      message: reason instanceof Error ? reason.message : String(reason),
      stack: reason instanceof Error ? reason.stack : undefined,
    });
  });
}
