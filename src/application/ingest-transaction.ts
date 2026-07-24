import { validateTransaction } from "@/domain/validation";
import type { Transaction } from "@/domain/models/transaction";
import type {
  ClockPort,
  EventPublisherPort,
  IngestResult,
  TransactionStorePort,
} from "./ports";

export type IngestTransactionDeps = {
  store: TransactionStorePort;
  clock: ClockPort;
  /** ★ Week 2: wire a real publisher here — do not change the HTTP route. */
  events?: EventPublisherPort;
};

/**
 * Receive → validate → persist → [publish] → ack.
 * No scoring, history lookups, or case opening.
 */
export async function ingestTransaction(
  deps: IngestTransactionDeps,
  transaction: Transaction,
): Promise<IngestResult> {
  const now = deps.clock.now();
  validateTransaction(transaction, now);

  await deps.store.save(transaction);

  // Insertion point for week 2 messaging (async scoring pipeline).
  if (deps.events) {
    await deps.events.publishTransactionAccepted(transaction);
  }

  return {
    id: transaction.id,
    status: "accepted",
    receivedAt: now.toISOString(),
  };
}
