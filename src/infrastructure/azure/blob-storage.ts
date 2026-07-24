import "server-only";
import {
  BlobServiceClient,
  type ContainerClient,
} from "@azure/storage-blob";
import type { BlobStoragePort } from "@/application/ports";
import { getConfig } from "@/infrastructure/config";
import { getAzureCredential } from "./identity";

export function createBlobStorage(): BlobStoragePort {
  return {
    async upload({ objectName, contentType, body }) {
      const client = getContainerClient();
      const block = client.getBlockBlobClient(objectName);
      await block.uploadData(body, {
        blobHTTPHeaders: { blobContentType: contentType },
      });
      return { objectName };
    },
  };
}

function getContainerClient(): ContainerClient {
  const { azure } = getConfig();
  if (!azure.storageAccountName) {
    throw new Error("AZURE_STORAGE_ACCOUNT_NAME is not configured");
  }
  const url = `https://${azure.storageAccountName}.blob.core.windows.net`;
  const service = new BlobServiceClient(url, getAzureCredential());
  return service.getContainerClient(azure.blobContainerName);
}
