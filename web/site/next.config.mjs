/** Địa chỉ backend. Trình duyệt chỉ gọi /v1 trên cùng tên miền, nên cookie phiên không phải đi qua trang khác. */
const api = process.env.API_URL ?? "http://localhost:4000";

/** @type {import("next").NextConfig} */
export default {
  transpilePackages: ["@langloop/design-tokens", "@langloop/stroke-core", "@langloop/stroke-ja"],
  poweredByHeader: false,
  rewrites: async () => [{ source: "/v1/:path*", destination: `${api}/v1/:path*` }],
};
