import "server-only";
import { QueueClient, QueueServiceClient } from "@azure/storage-queue";
import type { QueuePort } from "@/application/ports";
import { getConfig } from "@/infrastructure/config";
import { getAzureCredential } from "./identity";

export function createIngestQueue(): QueuePort {
  return {
    async enqueue(message) {
      const client = getQueueClient();
      const payload = Buffer.from(JSON.stringify(message)).toString("base64");
      await client.sendMessage(payload);
    },
    async peek() {
      const client = getQueueClient();
      const result = await client.peekMessages({ numberOfMessages: 1 });
      const item = result.peekedMessageItems[0];
      if (!item?.messageText) return null;
      try {
        return JSON.parse(
          Buffer.from(item.messageText, "base64").toString("utf8"),
        );
      } catch {
        return item.messageText;
      }
    },
  };
}

function getQueueClient(): QueueClient {
  const { azure } = getConfig();
  if (!azure.storageAccountName) {
    throw new Error("AZURE_STORAGE_ACCOUNT_NAME is not configured");
  }
  const url = `https://${azure.storageAccountName}.queue.core.windows.net`;
  const service = new QueueServiceClient(url, getAzureCredential());
  return service.getQueueClient(azure.queueName);
}
