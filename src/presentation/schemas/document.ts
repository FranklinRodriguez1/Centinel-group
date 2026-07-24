import { z } from "zod";

export const documentMetaSchema = z
  .object({
    caseId: z.string().min(1).max(128),
  })
  .strict();

export type DocumentMeta = z.infer<typeof documentMetaSchema>;
