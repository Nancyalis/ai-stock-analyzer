import { LineChart, Loader2, Sparkles } from "lucide-react";
import { useEffect, useState } from "react";
import { AnalysisCard } from "./components/AnalysisCard";
import { HistoryList } from "./components/HistoryList";
import { QuoteCard } from "./components/QuoteCard";
import { SearchBar } from "./components/SearchBar";
import { api } from "./lib/api";
import type { Analysis, HistoryItem, Quote } from "./lib/types";

export default function App() {
  const [quote, setQuote] = useState<Quote | null>(null);
  const [analysis, setAnalysis] = useState<Analysis | null>(null);
  const [history, setHistory] = useState<HistoryItem[]>([]);

  const [loadingQuote, setLoadingQuote] = useState(false);
  const [loadingAnalysis, setLoadingAnalysis] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const loadHistory = async () => {
    try {
      const items = await api.history(10);
      setHistory(items);
    } catch (e) {
      console.warn("load history failed", e);
    }
  };

  useEffect(() => {
    loadHistory();
  }, []);

  const handleSearch = async (symbol: string) => {
    setError(null);
    setAnalysis(null);
    setLoadingQuote(true);
    try {
      const q = await api.getQuote(symbol);
      setQuote(q);
    } catch (e) {
      setQuote(null);
      setError(e instanceof Error ? e.message : "查询失败");
    } finally {
      setLoadingQuote(false);
    }
  };

  const handleAnalyze = async () => {
    if (!quote) return;
    setError(null);
    setLoadingAnalysis(true);
    try {
      const a = await api.analyze(quote.symbol, quote);
      setAnalysis(a);
      loadHistory();
    } catch (e) {
      setError(e instanceof Error ? e.message : "分析失败");
    } finally {
      setLoadingAnalysis(false);
    }
  };

  const handleSelectHistory = (item: HistoryItem) => {
    setQuote(item.quote_data);
    setAnalysis(item.analysis);
    setError(null);
    window.scrollTo({ top: 0, behavior: "smooth" });
  };

  return (
    <div className="min-h-screen bg-gradient-to-b from-slate-50 to-slate-100">
      <header className="bg-white border-b border-slate-200">
        <div className="max-w-4xl mx-auto px-6 py-5 flex items-center gap-2">
          <LineChart className="w-6 h-6 text-blue-600" />
          <h1 className="text-lg font-bold text-slate-900">Stock Insight</h1>
          <span className="text-xs text-slate-400 ml-1">AI 股票分析面板</span>
        </div>
      </header>

      <main className="max-w-4xl mx-auto px-6 py-8 space-y-6">
        <SearchBar onSearch={handleSearch} loading={loadingQuote} />

        {error && (
          <div className="bg-rose-50 border border-rose-200 text-rose-700 rounded-lg px-4 py-3 text-sm">
            {error}
          </div>
        )}

        {loadingQuote && (
          <div className="bg-white rounded-xl border border-slate-200 p-10 flex items-center justify-center text-slate-500">
            <Loader2 className="w-5 h-5 animate-spin mr-2" />
            正在获取行情...
          </div>
        )}

        {!loadingQuote && quote && (
          <>
            <QuoteCard quote={quote} />

            {!analysis && (
              <button
                onClick={handleAnalyze}
                disabled={loadingAnalysis}
                className="w-full py-3 rounded-xl bg-gradient-to-r from-blue-600 to-indigo-600 hover:from-blue-700 hover:to-indigo-700 disabled:opacity-60 text-white font-medium flex items-center justify-center gap-2 transition shadow-sm"
              >
                {loadingAnalysis ? (
                  <>
                    <Loader2 className="w-4 h-4 animate-spin" />
                    AI 正在分析...
                  </>
                ) : (
                  <>
                    <Sparkles className="w-4 h-4" />
                    AI 分析
                  </>
                )}
              </button>
            )}

            {analysis && <AnalysisCard analysis={analysis} />}
          </>
        )}

        <HistoryList items={history} onSelect={handleSelectHistory} />

        <footer className="text-center text-xs text-slate-400 pt-4 pb-8">
          本应用仅供学习与技术演示，AI 生成内容不构成投资建议。
        </footer>
      </main>
    </div>
  );
}
