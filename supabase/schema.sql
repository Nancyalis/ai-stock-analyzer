-- =============================================================================
-- Stock Insight - Supabase 建表脚本
-- 在 Supabase Dashboard → SQL Editor → New query 中粘贴并执行
-- =============================================================================

-- 启用 UUID 扩展（Supabase 默认已启用，保险起见再执行一次）
create extension if not exists "pgcrypto";

-- ---------------------------------------------------------------------------
-- 表：stock_queries
-- 记录每一次股票查询及其 AI 分析结果
-- ---------------------------------------------------------------------------
create table if not exists public.stock_queries (
    id           uuid        primary key default gen_random_uuid(),
    symbol       text        not null,
    quote_data   jsonb       not null,
    analysis     jsonb,                   -- 可空：用户仅查询未点 AI 分析
    llm_model    text,
    created_at   timestamptz not null default now()
);

comment on table  public.stock_queries           is '股票查询与 AI 分析历史记录';
comment on column public.stock_queries.symbol     is '股票代码（统一大写）';
comment on column public.stock_queries.quote_data is '行情完整 JSON 快照';
comment on column public.stock_queries.analysis   is 'LLM 返回的结构化分析 JSON';
comment on column public.stock_queries.llm_model  is '使用的 LLM 模型名，例如 deepseek-chat';

-- ---------------------------------------------------------------------------
-- 索引：
--   - symbol：用于按代码筛选
--   - created_at desc：用于首页历史列表倒序展示
-- ---------------------------------------------------------------------------
create index if not exists idx_stock_queries_symbol
    on public.stock_queries (symbol);

create index if not exists idx_stock_queries_created_at_desc
    on public.stock_queries (created_at desc);

-- ---------------------------------------------------------------------------
-- 行级安全（RLS）
-- 本期所有读写均经过后端 service_role key，因此 RLS 可以关闭。
-- 如未来需要开放匿名只读，可启用以下策略：
-- ---------------------------------------------------------------------------
alter table public.stock_queries enable row level security;

-- 仅允许 service_role 读写（默认即可，service_role 绕过 RLS）。
-- 如需匿名只读历史，可放开下面这条：
-- create policy "anon read history"
--   on public.stock_queries
--   for select
--   to anon
--   using (true);

-- ---------------------------------------------------------------------------
-- 视图：最近 N 条查询（前端可直接读，也可走后端 /api/history）
-- ---------------------------------------------------------------------------
create or replace view public.recent_queries as
select
    id,
    symbol,
    (quote_data->>'current_price')::numeric  as current_price,
    (quote_data->>'change_percent')::numeric as change_percent,
    analysis->>'sentiment'                   as sentiment,
    analysis->>'risk_level'                  as risk_level,
    created_at
from public.stock_queries
order by created_at desc
limit 50;

-- ---------------------------------------------------------------------------
-- 完成
-- ---------------------------------------------------------------------------
-- 执行后请在 Table Editor 中确认 stock_queries 表已创建。
