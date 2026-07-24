import { getIngestDeps, ingestTransaction } from "@/presentation/dependencies";
import { jsonOk, toErrorResponse } from "@/presentation/http";
import { transactionSchema } from "@/presentation/schemas/transaction";

export const runtime = "nodejs";

/**
 * POST /api/transactions — ingest only (no scoring).
 */
export async function POST(request: Request): Promise<Response> {
  try {
    const body: unknown = await request.json();
    const parsed = transactionSchema.parse(body);
    const result = await ingestTransaction(getIngestDeps(), parsed);
    return jsonOk(result, 202);
  } catch (error) {
    return toErrorResponse(error);
  }
}
