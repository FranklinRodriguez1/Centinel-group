import { DomainError } from "@/domain/errors";
import { ZodError } from "zod";

const STATUS_BY_CODE: Record<string, number> = {
  VALIDATION_ERROR: 400,
  NOT_FOUND: 404,
  CONFLICT: 409,
  PAYLOAD_TOO_LARGE: 413,
  UNSUPPORTED_MEDIA_TYPE: 415,
  INTERNAL_ERROR: 500,
};

/**
 * Maps errors to HTTP responses without leaking internal details.
 */
export function toErrorResponse(error: unknown): Response {
  if (error instanceof ZodError) {
    return Response.json(
      { error: "Invalid request payload" },
      { status: 400 },
    );
  }
  if (error instanceof DomainError) {
    return Response.json(
      { error: error.message },
      { status: STATUS_BY_CODE[error.code] ?? 400 },
    );
  }
  return Response.json(
    { error: "Unexpected error" },
    { status: 500 },
  );
}

export function jsonOk<T>(body: T, status = 200): Response {
  return Response.json(body, { status });
}
