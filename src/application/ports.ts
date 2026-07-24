import type { IngestAck, Transaction, TransactionId } from "@/domain/models/transaction";

/** Persistence of raw transactions (week 1 store). */
export interface TransactionStorePort {
  save(transaction: Transaction): Promise<void>;
  findById(id: TransactionId): Promise<Transaction | null>;
}

/** Object storage for identity-verification documents. */
export interface BlobStoragePort {
  upload(params: {
    objectName: string;
    contentType: string;
    body: Buffer;
  }): Promise<{ objectName: string }>;
}

/** Ingest queue — burst absorption (week 1 create/validate; publish from API in week 2). */
export interface QueuePort {
  enqueue(message: unknown): Promise<void>;
  /** Used only for operational validation scripts / tests */
  peek?(): Promise<unknown | null>;
}

export interface ClockPort {
  now(): Date;
}

/**
 * Week 2 insertion point: publish domain event after persist, before ack.
 * Keep as no-op / optional port so the use case does not need a rewrite.
 */
export interface EventPublisherPort {
  publishTransactionAccepted(transaction: Transaction): Promise<void>;
}

export type IngestResult = IngestAck;
