type LogLevel = "info" | "warn" | "error";

export function log(
  level: LogLevel,
  message: string,
  fields?: Record<string, unknown>,
): void {
  const entry = {
    level,
    message,
    ts: new Date().toISOString(),
    ...fields,
  };
  // Structured logging — avoid printing secrets or full payloads.
  if (level === "error") {
    console.error(JSON.stringify(entry));
    return;
  }
  if (level === "warn") {
    console.warn(JSON.stringify(entry));
    return;
  }
  console.info(JSON.stringify(entry));
}
