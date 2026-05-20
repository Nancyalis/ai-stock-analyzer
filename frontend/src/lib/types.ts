export interface Quote {
  symbol: string;
  current_price: number;
  change: number;
  change_percent: number;
  high: number;
  low: number;
  open: number;
  previous_close: number;
  timestamp: string;
}

export type Sentiment = "Bullish" | "Neutral" | "Bearish";
export type RiskLevel = "Low" | "Medium" | "High";

export interface Analysis {
  summary: string;
  sentiment: Sentiment;
  risk_level: RiskLevel;
  key_factors: string[];
  disclaimer: string;
}

export interface HistoryItem {
  id: string;
  symbol: string;
  quote_data: Quote;
  analysis: Analysis | null;
  llm_model: string | null;
  created_at: string;
}

export interface ApiResponse<T> {
  ok: boolean;
  data?: T;
  error?: { code: string; message: string };
}
