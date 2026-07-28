import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  serverExternalPackages: [
    "@azure/identity",
    "@azure/storage-blob",
    "@azure/storage-queue",
  ],
};

export default nextConfig;
