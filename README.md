# glance-heatmap

Glance 日历热力图组件（GitHub 贡献图风格）—— 按天聚合的「时间主键热度」通用组件。
不绑定任何业务域：传入每天的一个数值（次数 / 距离 / 时长 / 任意计量），
就渲染成 7 行 × N 周的热力网格 + 月份标签 + 图例 + 汇总统计。

## 来源与协议

- 模板改编自 **Letterboxd Graph**（`nichtlegacy/glance-letterboxd-widgets`，MIT，
  灵感来自 `haondt/glance-github-graph`）—— SVG 网格、月份/星期标签、
  `scale-by-max` 配色、原生 `<title>` 悬停，全部源自它；
- 网格骨架参考 **Thingport activity heatmap**（`glanceapp/community-widgets`，CC0-1.0）；
- 本仓库在其上做业务无关化改造：数据源改为 Grafana `/api/ds/query` 帧列
  （`d/w/wd/n/lb`），悬停文案升级为 Glance 原生 popover 三行结构，统计区补总距离/最长连续。
- 许可证：`LICENSE-MIT.txt`（Letterboxd 上游）、`LICENSE-CC0.txt`（Thingport 骨架参考）。

## 文件

| 文件 | 说明 |
|---|---|
| `heatmap-widget.yml` | 已上线版完整 widget（运动热力，Grafana 数据源） |
| `heatmap-template.txt` | 纯模板片段（数据源无关），套任何 `custom-api` 请求体 |
| `heatmap.css` | 悬停浮层样式（`lifelog-heat-cell` 多行排版规则） |
| `sql/` | 日聚合 SQL 参考（`activity-daily.sql` / `media-daily.sql`） |
| `preview/` | 上游预览图（仅参考，非本组件截图） |

## 数据契约

模板只认 Grafana 帧形状（与站内豆瓣卡同款链路）：

```text
POST {Grafana}/api/ds/query
→ results.<refId>.frames[0].data.values = [dates[], weeks[], weekdays[], counts[], labels[]]
  dates:    "YYYY-MM-DD"（按 local_date 冻结口径）
  weeks:    以窗口起始周一为锚的周序（0-based）
  weekdays: 0=周一 .. 6=周日
  counts:   当天计量值（场次/条数…），决定格子深浅（scale-by-max）
  labels:   悬停明细纯文本（多行，\n 分行）
```

## 快速接入

1. 把 `heatmap-widget.yml` 里的 `rawSql` 换成你的日聚合 SQL（见 `sql/`）。
2. 需要 Bearer Token 时把 `Authorization` 头换成你的 `${YOUR_TOKEN}`。
3. 把 `heatmap.css` 内容并入 Glance 的 `theme.custom-css-file`。
4. 粘进 `glance.yml` 的对应页面 `columns[].widgets`。
5. `options.year` 须与 SQL 窗口（`generate_series` 起止）一致。

## 设计原则（与 lifelog 时间主键对齐）

- **时间是主键，热度是投影**：格子 = (日期 × 计量)，与地理/媒介无关。
- **同一套模板复制多份**：运动、观影、读书、音乐各一份，
  只改 `rawSql / title`，模板与 CSS 零改动。
- **派生层只读**：数值来自 `geo.day_points` / `media_daily` 等按天聚合表，
  组件本身不查原始层、不写任何东西。
- **双通道悬停**：Glance popover（`data-popover-type="text"`）为主，
  原生 `<title>` 为兜底，浮层多行结构不硬折行。
