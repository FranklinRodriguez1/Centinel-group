import "server-only";

/**
 * Externalized configuration (App Service Application Settings / env).
 * Structured so staging slots can be added later without code changes.
 */
export type AppConfig = {
  nodeEnv: string;
  azure: {
    storageAccountName: string;
    blobContainerName: string;
    queueName: string;
  };
};

export function getConfig(): AppConfig {
  return {
    nodeEnv: process.env.NODE_ENV ?? "development",
    azure: {
      storageAccountName: required(
        "AZURE_STORAGE_ACCOUNT_NAME",
        process.env.AZURE_STORAGE_ACCOUNT_NAME,
      ),
      blobContainerName:
        process.env.AZURE_BLOB_CONTAINER_NAME ?? "identity-documents",
      queueName: process.env.AZURE_QUEUE_NAME ?? "ingest",
    },
  };
}

function required(name: string, value: string | undefined): string {
  if (!value?.trim()) {
    // Local/dev: allow empty so the app boots; adapters fail clearly on use.
    if (process.env.NODE_ENV !== "production") {
      return "";
    }
    throw new Error(`Missing required configuration: ${name}`);
  }
  return value.trim();
}
