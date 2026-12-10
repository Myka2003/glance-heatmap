-- 中性示例：把你的日聚合喂成模板契约即可（本文件只是形状示范，不查真实业务表）
-- 输出列: d(日期) w(周序) wd(周几0=周一) n(当日总量) s0,s1,...(各系列当日权重 float>=0) lb(悬停明细, \n 分行)
-- 形状: WITH days AS (SELECT (start + g) AS d FROM generate_series(0, N) g) ... LEFT JOIN 你的聚合 ...
-- 权重放什么由你决定（条数/时长/距离…），模板只按列序取色、按数值归一透明度。
-- 业务域的真实查询请放数据仓库（如 Lifelog 的 db/queries/），不要放进通用组件库。
SELECT
  gs::date::text AS d,
  floor(((gs::date - DATE '2026-01-05')::int) / 7) AS w,
  (extract(isodow FROM gs::date)::int - 1) AS wd,
  0 AS n,
  0.0::float8 AS s0,
  '' AS lb
FROM generate_series(DATE '2026-01-05', CURRENT_DATE, INTERVAL '1 day') gs
ORDER BY gs;
