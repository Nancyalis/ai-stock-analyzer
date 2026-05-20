import { TrendingDown, TrendingUp } from "lucide-react";
import type { Quote } from "../lib/types";

export function QuoteCard({ quote }: { quote: Quote }) {
  const up = quote.change >= 0;
  const color = up ? "text-emerald-600" : "text-rose-600";
  const Icon = up ? TrendingUp : TrendingDown;

  return (
    <div className="bg-white rounded-xl border border-slate-200 p-6 shadow-sm">
      <div className="flex items-start justify-between mb-4">
        <div>
          <div className="text-sm text-slate-500">股票代码</div>
          <div className="text-2xl font-bold text-slate-900">{quote.symbol}</div>
        </div>
        <div className={`flex items-center gap-1 ${color} font-medium`}>
          <Icon className="w-4 h-4" />
          {up ? "+" : ""}
          {quote.change.toFixed(2)} ({up ? "+" : ""}
          {quote.change_percent.toFixed(2)}%)
        </div>
      </div>

      <div className="flex items-baseline gap-2 mb-6">
        <span className="text-4xl font-bold text-slate-900">
          ${quote.current_price.toFixed(2)}
        </span>
        <span className="text-sm text-slate-400">USD</span>
      </div>

      <div className="grid grid-cols-2 sm:grid-cols-4 gap-4 text-sm">
        <Stat label="开盘" value={quote.open} />
        <Stat label="最高" value={quote.high} />
        <Stat label="最低" value={quote.low} />
        <Stat label="昨收" value={quote.previous_close} />
      </div>

      <div className="mt-4 text-xs text-slate-400">
        数据时间：{new Date(quote.timestamp).toLocaleString("zh-CN")}
      </div>
    </div>
  );
}

function Stat({ label, value }: { label: string; value: number }) {
  return (
    <div>
      <div className="text-slate-500">{label}</div>
      <div className="font-medium text-slate-900">${value.toFixed(2)}</div>
    </div>
  );
}
