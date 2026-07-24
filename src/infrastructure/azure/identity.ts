import "server-only";
import { DefaultAzureCredential } from "@azure/identity";

/**
 * Platform-managed identity for the Service role.
 * No connection strings or access keys managed by the cell.
 */
let credential: DefaultAzureCredential | null = null;

export function getAzureCredential(): DefaultAzureCredential {
  if (!credential) {
    credential = new DefaultAzureCredential();
  }
  return credential;
}
