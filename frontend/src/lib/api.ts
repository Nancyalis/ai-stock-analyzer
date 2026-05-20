import type { Analysis, ApiResponse, HistoryItem, Quote } from "./types";

const BASE = (import.meta.env.VITE_API_BASE_URL ?? "").replace(/\/$/, "");

async function request<T>(path: string, init?: RequestInit): Promise<T> {
  const resp = await fetch(`${BASE}${path}`, {
    headers: { "Content-Type": "application/json" },
    ...init,
  });
  const json = (await resp.json()) as ApiResponse<T>;
  if (!resp.ok || !json.ok) {
    const msg = json.error?.message ?? `请求失败（${resp.status}）`;
    throw new Error(msg);
  }
  return json.data as T;
}

export const api = {
  getQuote: (symbol: string) =>
    request<Quote>(`/api/quote?symbol=${encodeURIComponent(symbol)}`),

  analyze: (symbol: string, quote: Quote) =>
    request<Analysis>(`/api/analyze`, {
      method: "POST",
      body: JSON.stringify({ symbol, quote }),
    }),

  history: (limit = 10) =>
    request<HistoryItem[]>(`/api/history?limit=${limit}`),
};
