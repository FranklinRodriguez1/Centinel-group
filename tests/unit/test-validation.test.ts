import { describe, expect, it } from "vitest";
import { validateTransaction } from "@/domain/validation";
import { DomainError } from "@/domain/errors";
import type { Transaction } from "@/domain/models/transaction";

const base: Transaction = {
  id: "tx-1",
  accountId: "acc-1",
  amountMinor: 1000,
  currency: "USD",
  occurredAt: "2026-07-20T10:00:00.000Z",
  location: { latitude: 4.7, longitude: -74.0 },
  merchantId: "m-1",
};

describe("validateTransaction", () => {
  it("accepts a valid transaction", () => {
    expect(() =>
      validateTransaction(base, new Date("2026-07-24T00:00:00.000Z")),
    ).not.toThrow();
  });

  it("rejects future timestamps", () => {
    expect(() =>
      validateTransaction(
        { ...base, occurredAt: "2099-01-01T00:00:00.000Z" },
        new Date("2026-07-24T00:00:00.000Z"),
      ),
    ).toThrow(DomainError);
  });

  it("rejects negative amounts", () => {
    expect(() =>
      validateTransaction(
        { ...base, amountMinor: -1 },
        new Date("2026-07-24T00:00:00.000Z"),
      ),
    ).toThrow(DomainError);
  });
});
