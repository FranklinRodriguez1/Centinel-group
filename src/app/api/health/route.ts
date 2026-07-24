import { jsonOk } from "@/presentation/http";

export const runtime = "nodejs";

export async function GET(): Promise<Response> {
  return jsonOk({ status: "ok", service: "centinela-ingest" });
}
