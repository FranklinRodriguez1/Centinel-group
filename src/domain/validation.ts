import { DomainError } from "./errors";
import type { Transaction } from "./models/transaction";

const MAX_AMOUNT_MINOR = 1_000_000_00; // 1_000_000.00 in minor units
const MIN_LAT = -90;
const MAX_LAT = 90;
const MIN_LON = -180;
const MAX_LON = 180;

/**
 * Validates a transaction against the Centinela contract.
 * Rejects missing/invalid fields, negative amounts, future timestamps, out-of-range coords.
 */
export function validateTransaction(input: Transaction, now: Date): void {
  if (!input.id?.trim()) {
    throw new DomainError("VALIDATION_ERROR", "Transaction id is required");
  }
  if (!input.accountId?.trim()) {
    throw new DomainError("VALIDATION_ERROR", "accountId is required");
  }
  if (!input.merchantId?.trim()) {
    throw new DomainError("VALIDATION_ERROR", "merchantId is required");
  }
  if (!input.currency || !/^[A-Z]{3}$/.test(input.currency)) {
    throw new DomainError("VALIDATION_ERROR", "currency must be ISO 4217");
  }
  if (
    typeof input.amountMinor !== "number" ||
    !Number.isInteger(input.amountMinor) ||
    input.amountMinor < 0 ||
    input.amountMinor > MAX_AMOUNT_MINOR
  ) {
    throw new DomainError("VALIDATION_ERROR", "amountMinor is out of range");
  }

  const occurredAt = Date.parse(input.occurredAt);
  if (Number.isNaN(occurredAt)) {
    throw new DomainError("VALIDATION_ERROR", "occurredAt is invalid");
  }
  if (occurredAt > now.getTime()) {
    throw new DomainError("VALIDATION_ERROR", "occurredAt cannot be in the future");
  }

  const { latitude, longitude } = input.location ?? ({} as Transaction["location"]);
  if (
    typeof latitude !== "number" ||
    typeof longitude !== "number" ||
    latitude < MIN_LAT ||
    latitude > MAX_LAT ||
    longitude < MIN_LON ||
    longitude > MAX_LON
  ) {
    throw new DomainError("VALIDATION_ERROR", "location coordinates are out of range");
  }
}
