import { DurableObject } from "cloudflare:workers";

export class MindMatchRateLimiter extends DurableObject {
  constructor(ctx, env) {
    super(ctx, env);
    ctx.blockConcurrencyWhile(async () => {
      ctx.storage.sql.exec(`
        CREATE TABLE IF NOT EXISTS rate_windows (
          bucket TEXT PRIMARY KEY,
          window_start INTEGER NOT NULL,
          request_count INTEGER NOT NULL
        )
      `);
    });
  }

  limit(bucket, maximum, windowMs) {
    if (typeof bucket !== "string" || !/^[a-z_]{1,32}$/.test(bucket) ||
        !Number.isInteger(maximum) || maximum < 1 ||
        !Number.isInteger(windowMs) || windowMs < 1_000) {
      throw new TypeError("Invalid rate limit configuration.");
    }
    const now = Date.now();
    const windowStart = Math.floor(now / windowMs) * windowMs;
    this.ctx.storage.sql.exec(
      `INSERT INTO rate_windows (bucket, window_start, request_count)
       VALUES (?, ?, 1)
       ON CONFLICT(bucket) DO UPDATE SET
         request_count = CASE
           WHEN rate_windows.window_start = excluded.window_start
             THEN rate_windows.request_count + 1
           ELSE 1
         END,
         window_start = excluded.window_start`,
      bucket, windowStart
    );
    const row = this.ctx.storage.sql.exec(
      "SELECT request_count FROM rate_windows WHERE bucket = ?",
      bucket
    ).one();
    return row.request_count <= maximum;
  }
}
