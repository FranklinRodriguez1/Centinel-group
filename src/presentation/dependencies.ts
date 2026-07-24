import "server-only";
import { ingestTransaction } from "@/application/ingest-transaction";
import { uploadDocument } from "@/application/upload-document";
import { createBlobStorage } from "@/infrastructure/azure/blob-storage";
import { createTransactionStore } from "@/infrastructure/persistence/transaction-store";

const store = createTransactionStore();
const clock = { now: () => new Date() };

export function getIngestDeps() {
  return {
    store,
    clock,
    // events: undefined until week 2
  };
}

export function getDocumentDeps() {
  return {
    storage: createBlobStorage(),
  };
}

export { ingestTransaction, uploadDocument };
