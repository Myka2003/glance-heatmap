# glance-heatmap

Glance 日历热力图组件（GitHub 贡献图风格）—— 按天聚合的「时间主键热度」通用组件。
不绑定任何业务域：传入每天的一个数值（次数 / 距离 / 时长 / 任意计量），
就渲染成 7 行 × N 周的热力网格 + 月份标签 + 图例 + 汇总统计。
**原生多系列分段**：每天可拆成任意多个系列（如跑步/爬山、电影/音乐），格子按占比竖切多色；
系列列数即系列数，模板不写任何业务名。单系列（无 series 列）自动退化为单色格。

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
| `sql/` | 日聚合 SQL 参考（`activity-daily.sql` 运动单系列 / `multi-series.sql` 运动多系列 / `media-daily.sql` 单媒介 / `media-multi-series.sql` 文娱四系列全历史） |
| `preview/` | 上游预览图（仅参考，非本组件截图） |

## 数据契约

模板只认 Grafana 帧形状（与站内豆瓣卡同款链路）：

```text
POST {Grafana}/api/ds/query
→ results.<refId>.frames[0].data.values = [
    dates[], weeks[], weekdays[], counts[],   // 前 4 列固定：日期/周序/周几(0=周一)/当日总量
    series0[], series1[], ...                 // 可选：每列一个系列当日权重(float≥0)，列数即系列数
    labels[]                                   // 恒为最后一列：悬停明细纯文本（\n 分行）
  ]
  counts 决定格子整体深浅（scale-by-max，仅单系列/零系列时生效）；
  有 series 列时，格内按各系列权重占比竖切，颜色按列序轮转内置 8 色板。
  分段透明度（解耦锚点）：每段 opacity = (3w+1)/(den+3) clamp[0.3,1]，
  den = 该系列全窗最大值（缺失回落全局 max）；w 放条数/时长/距离由 SQL 决定，模板不关心单位。
  无 series 列（共 5 列）时退化为单色格，与旧版完全兼容。
```
周期标签已中文化：月份 `1月`…`12月`（窗口首月带年份如 `2026年1月`），
星期只标 `一 / 三 / 五`（周一起始锚点不变）。

## 快速接入

1. 把 `heatmap-widget.yml` 里的 `rawSql` 换成你的日聚合 SQL（见 `sql/`）。
2. 需要 Bearer Token 时把 `Authorization` 头换成你的 `${YOUR_TOKEN}`。
3. 把 `heatmap.css` 内容并入 Glance 的 `theme.custom-css-file`。
4. 粘进 `glance.yml` 的对应页面 `columns[].widgets`。
5. 多系列：SQL 在 `counts` 后按系列顺序追加 `s0,s1,...` 列（`count(*) FILTER (WHERE …)` 或透视），最后一列恒为 `labels`；颜色顺序与列序一致。

## 设计原则（与 lifelog 时间主键对齐）

- **时间是主键，热度是投影**：格子 = (日期 × 计量)，与地理/媒介无关。
- **同一套模板复制多份**：运动、观影、读书、音乐各一份，
  只改 `rawSql / title`，模板与 CSS 零改动。
- **派生层只读**：数值来自 `geo.day_points` / `media_daily` 等按天聚合表，
  组件本身不查原始层、不写任何东西。
- **双通道悬停 + 手机横滑**：Glance popover（`data-popover-type="text"`）为主，
  原生 `<title>` 为兜底，浮层多行结构不硬折行；窄屏经 `.lifelog-heat-scroll`
  横滑容器保持可点尺寸（SVG `min-width`，桌面零影响）。
- **年份切换（可选外壳）**：多年数据用原生 radio 面板（`.lifelog-years`）按自然年
  分窗显示（每年固定 53 周框，`options.year` 与 SQL 窗口一致）；单年窗口可省略此层，
  直接用模板单图（与运动热力一致）。
