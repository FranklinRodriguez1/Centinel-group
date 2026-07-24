import { getIngestDeps } from "@/presentation/dependencies";
import { jsonOk, toErrorResponse } from "@/presentation/http";
import { DomainError } from "@/domain/errors";

export const runtime = "nodejs";

type RouteContext = { params: Promise<{ id: string }> };

/**
 * GET /api/transactions/[id] — verify raw persistence by id (week 1 acceptance).
 */
export async function GET(
  _request: Request,
  context: RouteContext,
): Promise<Response> {
  try {
    const { id } = await context.params;
    const tx = await getIngestDeps().store.findById(id);
    if (!tx) {
      throw new DomainError("NOT_FOUND", "Transaction not found");
    }
    return jsonOk(tx);
  } catch (error) {
    return toErrorResponse(error);
  }
}
