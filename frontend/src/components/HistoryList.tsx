import { Clock } from "lucide-react";
import type { HistoryItem } from "../lib/types";

interface Props {
  items: HistoryItem[];
  onSelect: (item: HistoryItem) => void;
}

export function HistoryList({ items, onSelect }: Props) {
  if (items.length === 0) {
    return (
      <div className="text-center py-8 text-sm text-slate-400">
        暂无历史记录
      </div>
    );
  }

  return (
    <div className="bg-white rounded-xl border border-slate-200 shadow-sm overflow-hidden">
      <div className="px-5 py-3 border-b border-slate-100 flex items-center gap-2">
        <Clock className="w-4 h-4 text-slate-500" />
        <h3 className="font-semibold text-slate-900 text-sm">最近查询</h3>
      </div>
      <ul className="divide-y divide-slate-100">
        {items.map((it) => {
          const price = it.quote_data?.current_price ?? 0;
          const pct = it.quote_data?.change_percent ?? 0;
          const up = pct >= 0;
          return (
            <li
              key={it.id}
              onClick={() => onSelect(it)}
              className="px-5 py-3 flex items-center justify-between hover:bg-slate-50 cursor-pointer transition"
            >
              <div className="flex items-center gap-3">
                <span className="font-semibold text-slate-900">{it.symbol}</span>
                {it.analysis?.sentiment && (
                  <span className="text-xs text-slate-500">
                    {it.analysis.sentiment}
                  </span>
                )}
              </div>
              <div className="flex items-center gap-3 text-sm">
                <span className="text-slate-700">${price.toFixed(2)}</span>
                <span
                  className={`text-xs ${
                    up ? "text-emerald-600" : "text-rose-600"
                  }`}
                >
                  {up ? "+" : ""}
                  {pct.toFixed(2)}%
                </span>
                <span className="text-xs text-slate-400">
                  {new Date(it.created_at).toLocaleString("zh-CN", {
                    month: "2-digit",
                    day: "2-digit",
                    hour: "2-digit",
                    minute: "2-digit",
                  })}
                </span>
              </div>
            </li>
          );
        })}
      </ul>
    </div>
  );
}
