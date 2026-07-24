import "server-only";
import type { TransactionStorePort } from "@/application/ports";
import type { Transaction, TransactionId } from "@/domain/models/transaction";

/**
 * Week 1 raw persistence.
 * In-memory for local bootstrap; replace with private blob/table once infra is live.
 * Week 2 will move queryable history to relational/document stores.
 */
const memory = new Map<TransactionId, Transaction>();

export function createTransactionStore(): TransactionStorePort {
  return {
    async save(transaction) {
      memory.set(transaction.id, transaction);
    },
    async findById(id) {
      return memory.get(id) ?? null;
    },
  };
}
