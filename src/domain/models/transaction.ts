/**
 * Domain model for a financial transaction (Centinela contract).
 * Week 1: structure only — no fraud scoring.
 */
export type TransactionId = string;

export type GeoLocation = {
  latitude: number;
  longitude: number;
};

export type Transaction = {
  /** Unique identifier — origin and duplicate policy documented in docs/10-transaction-contract.md */
  id: TransactionId;
  /** Source account */
  accountId: string;
  /** Amount in minor units (e.g. cents) to avoid floating-point money issues */
  amountMinor: number;
  /** ISO 4217 currency code */
  currency: string;
  /** Instant of the transaction (UTC ISO-8601) — server-trusted policy TBD in docs */
  occurredAt: string;
  location: GeoLocation;
  /** Merchant or category destination */
  merchantId: string;
  merchantCategory?: string;
};

export type IngestAck = {
  id: TransactionId;
  status: "accepted";
  receivedAt: string;
};
