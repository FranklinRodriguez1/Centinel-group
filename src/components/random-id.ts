export function randomId(): string {
  return `tx-${Math.random().toString(36).slice(2, 10)}`;
}
