import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  /* config options here */
  transpilePackages: ['@rizzgpt/shared-types', '@rizzgpt/shared-utils', '@rizzgpt/shared-api'],
};

export default nextConfig;
