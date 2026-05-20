import { AlertTriangle, Sparkles } from "lucide-react";
import type { Analysis, RiskLevel, Sentiment } from "../lib/types";

const SENTIMENT_STYLE: Record<Sentiment, string> = {
  Bullish: "bg-emerald-100 text-emerald-700 border-emerald-200",
  Neutral: "bg-slate-100 text-slate-700 border-slate-200",
  Bearish: "bg-rose-100 text-rose-700 border-rose-200",
};

const SENTIMENT_LABEL: Record<Sentiment, string> = {
  Bullish: "看涨",
  Neutral: "中性",
  Bearish: "看跌",
};

const RISK_STYLE: Record<RiskLevel, string> = {
  Low: "bg-emerald-100 text-emerald-700 border-emerald-200",
  Medium: "bg-amber-100 text-amber-700 border-amber-200",
  High: "bg-rose-100 text-rose-700 border-rose-200",
};

const RISK_LABEL: Record<RiskLevel, string> = {
  Low: "低风险",
  Medium: "中等风险",
  High: "高风险",
};

export function AnalysisCard({ analysis }: { analysis: Analysis }) {
  return (
    <div className="bg-white rounded-xl border border-slate-200 p-6 shadow-sm">
      <div className="flex items-center gap-2 mb-4">
        <Sparkles className="w-5 h-5 text-blue-600" />
        <h3 className="font-semibold text-slate-900">AI 分析</h3>
      </div>

      <div className="flex gap-2 mb-4">
        <Badge className={SENTIMENT_STYLE[analysis.sentiment]}>
          情绪：{SENTIMENT_LABEL[analysis.sentiment]}
        </Badge>
        <Badge className={RISK_STYLE[analysis.risk_level]}>
          {RISK_LABEL[analysis.risk_level]}
        </Badge>
      </div>

      <p className="text-slate-700 leading-relaxed mb-4">{analysis.summary}</p>

      <div className="mb-4">
        <div className="text-sm font-medium text-slate-600 mb-2">关键因素</div>
        <ul className="space-y-1.5">
          {analysis.key_factors.map((f, i) => (
            <li key={i} className="flex gap-2 text-sm text-slate-700">
              <span className="text-blue-500">•</span>
              <span>{f}</span>
            </li>
          ))}
        </ul>
      </div>

      <div className="flex gap-2 items-start text-xs text-slate-500 bg-slate-50 rounded-lg p-3 border border-slate-100">
        <AlertTriangle className="w-3.5 h-3.5 mt-0.5 flex-shrink-0" />
        <span>{analysis.disclaimer}</span>
      </div>
    </div>
  );
}

function Badge({
  children,
  className,
}: {
  children: React.ReactNode;
  className: string;
}) {
  return (
    <span
      className={`inline-flex px-2.5 py-1 rounded-full text-xs font-medium border ${className}`}
    >
      {children}
    </span>
  );
}
