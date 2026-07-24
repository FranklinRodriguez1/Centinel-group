import path from "path";
import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  outputFileTracingRoot: path.join(__dirname),
  serverExternalPackages: [
    "@azure/identity",
    "@azure/storage-blob",
    "@azure/storage-queue",
  ],
};

export default nextConfig;
