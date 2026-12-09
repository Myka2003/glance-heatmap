-- 通用多系列日聚合示例（列序即颜色顺序；系列名不进模板，颜色由模板轮转）
-- 输出列: d w wd n(总量) s0 s1 s2...(各系列当日权重, float>=0) lb(悬停明细, 多行)
-- 下面以「按活动类型拆分当天场次」为例（running / treadmill / strength），
-- 换任何业务域都一样：每多一个系列就多一列，最后恒为 lb。
SELECT
  gs::date::text AS d,
  floor(((gs::date - DATE '2025-12-29')::int) / 7) AS w,
  (extract(isodow FROM gs::date)::int - 1) AS wd,
  coalesce(cnt.n, 0) AS n,
  coalesce(cnt.running, 0) AS s0,
  coalesce(cnt.treadmill, 0) AS s1,
  coalesce(cnt.strength, 0) AS s2,
  coalesce(meta.label, '') AS lb
FROM generate_series(DATE '2025-12-29', CURRENT_DATE, INTERVAL '1 day') gs
LEFT JOIN (
  SELECT local_date,
    count(*) AS n,
    count(*) FILTER (WHERE activity_type = 'running') AS running,
    count(*) FILTER (WHERE activity_type = 'treadmill_running') AS treadmill,
    count(*) FILTER (WHERE activity_type = 'strength_training') AS strength
  FROM activity.session GROUP BY local_date
) cnt ON cnt.local_date = gs::date
LEFT JOIN (
  SELECT s.local_date,
    string_agg(
      concat_ws(' · ',
        to_char(s.started_at AT TIME ZONE 'Asia/Hong_Kong','HH24:MI') || ' ' || coalesce(nullif(split_part(s.activity_name,' - ',2),''), s.activity_name, s.activity_type),
        CASE WHEN s.distance_m > 0 THEN round(s.distance_m/1000.0,1)::text || 'km' END,
        CASE WHEN s.duration_s > 0 THEN round(s.duration_s/60)::text || '分钟' END),
      chr(10) ORDER BY s.started_at) AS label
  FROM activity.session s GROUP BY s.local_date
) meta ON meta.local_date = gs::date
ORDER BY gs;
