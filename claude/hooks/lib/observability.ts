// $PAI_DIR/hooks/lib/observability.ts
// Shared observability utilities for PAI hooks

interface ObservabilityEvent {
  source_app: string;
  session_id: string;
  hook_event_type: string;
  timestamp: string;
  [key: string]: any;
}

/**
 * Get current timestamp in ISO format
 */
export function getCurrentTimestamp(): string {
  return new Date().toISOString();
}

/**
 * Get the source app name from environment
 */
export function getSourceApp(): string {
  return process.env.DA || process.env.PAI_SOURCE_APP || 'PAI';
}

/**
 * Send event to observability backend
 * Currently logs to stderr; can be extended to send to external services
 */
export async function sendEventToObservability(event: ObservabilityEvent): Promise<void> {
  try {
    // Log event for debugging/auditing
    const logLine = JSON.stringify({
      ...event,
      logged_at: getCurrentTimestamp()
    });

    // Write to stderr so it doesn't interfere with hook stdout
    console.error(`[Observability] ${logLine}`);

    // Future: Send to external observability service
    // const endpoint = process.env.PAI_OBSERVABILITY_ENDPOINT;
    // if (endpoint) {
    //   await fetch(endpoint, {
    //     method: 'POST',
    //     headers: { 'Content-Type': 'application/json' },
    //     body: logLine
    //   });
    // }
  } catch (error) {
    // Never fail silently but don't crash
    console.error('[Observability] Failed to send event:', error);
  }
}
