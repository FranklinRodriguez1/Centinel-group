import { randomUUID } from "crypto";
import { DomainError } from "@/domain/errors";
import type { BlobStoragePort } from "./ports";

const MAX_BYTES = 5 * 1024 * 1024; // 5 MiB
const ALLOWED_MIME = new Set(["application/pdf", "image/jpeg", "image/png"]);

export type UploadDocumentInput = {
  caseId: string;
  /** Client-provided name — never used as object key */
  originalFileName: string;
  contentType: string;
  /** Detected from file content (magic bytes), not extension */
  detectedMime: string;
  body: Buffer;
};

export type UploadDocumentResult = {
  objectName: string;
  caseId: string;
};

export async function uploadDocument(
  storage: BlobStoragePort,
  input: UploadDocumentInput,
): Promise<UploadDocumentResult> {
  if (!input.caseId?.trim()) {
    throw new DomainError("VALIDATION_ERROR", "caseId is required");
  }
  if (input.body.length === 0) {
    throw new DomainError("VALIDATION_ERROR", "file is empty");
  }
  if (input.body.length > MAX_BYTES) {
    throw new DomainError("PAYLOAD_TOO_LARGE", "file exceeds maximum size");
  }
  if (!ALLOWED_MIME.has(input.detectedMime)) {
    throw new DomainError(
      "UNSUPPORTED_MEDIA_TYPE",
      "file type is not allowed",
    );
  }
  if (input.detectedMime !== input.contentType) {
    throw new DomainError(
      "UNSUPPORTED_MEDIA_TYPE",
      "declared content type does not match file content",
    );
  }

  const extension = extensionForMime(input.detectedMime);
  const objectName = `cases/${input.caseId}/${randomUUID()}.${extension}`;

  await storage.upload({
    objectName,
    contentType: input.detectedMime,
    body: input.body,
  });

  return { objectName, caseId: input.caseId };
}

function extensionForMime(mime: string): string {
  switch (mime) {
    case "application/pdf":
      return "pdf";
    case "image/jpeg":
      return "jpg";
    case "image/png":
      return "png";
    default:
      return "bin";
  }
}
