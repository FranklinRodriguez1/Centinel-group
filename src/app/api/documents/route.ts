import {
  getDocumentDeps,
  uploadDocument,
} from "@/presentation/dependencies";
import { jsonOk, toErrorResponse } from "@/presentation/http";
import { documentMetaSchema } from "@/presentation/schemas/document";
import { detectMimeFromBuffer } from "@/infrastructure/files/mime";

export const runtime = "nodejs";

/**
 * POST /api/documents — identity document upload (managed identity + system object name).
 */
export async function POST(request: Request): Promise<Response> {
  try {
    const form = await request.formData();
    const caseId = String(form.get("caseId") ?? "");
    documentMetaSchema.parse({ caseId });

    const file = form.get("file");
    if (!(file instanceof File)) {
      return Response.json({ error: "file is required" }, { status: 400 });
    }

    const buffer = Buffer.from(await file.arrayBuffer());
    const detectedMime = detectMimeFromBuffer(buffer);
    const declared =
      file.type && file.type !== "application/octet-stream"
        ? file.type
        : detectedMime;

    const result = await uploadDocument(getDocumentDeps().storage, {
      caseId,
      originalFileName: file.name,
      contentType: declared,
      detectedMime,
      body: buffer,
    });

    return jsonOk(result, 201);
  } catch (error) {
    return toErrorResponse(error);
  }
}
