import { z } from "zod";

/**
 * External HTTP contract for transactions.
 * Extra fields: rejected (strict) — cell policy recorded in docs.
 */
export const transactionSchema = z
  .object({
    id: z.string().min(1).max(128),
    accountId: z.string().min(1).max(128),
    amountMinor: z.number().int(),
    currency: z.string().length(3),
    occurredAt: z.string().datetime({ offset: true }),
    location: z.object({
      latitude: z.number(),
      longitude: z.number(),
    }),
    merchantId: z.string().min(1).max(128),
    merchantCategory: z.string().min(1).max(64).optional(),
  })
  .strict();

export type TransactionRequest = z.infer<typeof transactionSchema>;
