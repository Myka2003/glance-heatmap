-- 观影/阅读/聆听热度示例：把 medium 换成 film/book/music/game 即可复用同一组件
-- value = 当天消费次数；label 带标题明细（按消费时间排序当天全部条目）
SELECT
  c.local_date::text AS date,
  count(*) AS value,
  (count(*)::text || ' 条 · ' || string_agg(e.title, '、' ORDER BY c.consumed_at)) AS label
FROM media.consume c
JOIN core.entity e ON e.id = c.subject_id
WHERE c.deleted_at IS NULL AND c.medium = 'film'   -- ← 改这里换媒介
GROUP BY c.local_date
ORDER BY c.local_date;
