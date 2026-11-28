# DuoShelf Midjourney 素材生成清单（网页版 · V8.2 · Basic 套餐）

风格方向：**哑光陶土 / 羊毛毡质感的立体小摆件**，用第一张 9 宫格图做风格参考。

---

## 一、网页版设置（只需一次）

| 设置 | 值 |
| --- | --- |
| 宽高比 | 方形 1:1（柜门 / 柜内参考图的提示词里自带 `--ar 9:19`） |
| 版本 | 8.2 · 标准 |
| Raw | 开 |
| 风格化程度 | 约 10%（偏低更贴近风格参考） |
| 怪异程度 / 多样性 | 0 |
| 速度 | **Fast**（批量写法只能在 Fast 下用） |
| 个性化 P | 关 |
| 风格参考 | 9 宫格图放进 **Style reference**，点 🔒 锁定 |

**提示词规则（V8.2 实测）**
- 不要写 `--raw`、`--s`、`--v`，这些在 8.2 下会报错，或者覆盖面板设置，统一在面板里设置。
- 批量写法 `{A, B, C}`：**Basic 套餐每条最多 4 个**，超过就会整批报 `Batch generation failed`。下面每条正好 4 个。
- 选项内部不能有逗号；如果必须写，要用 `\,` 转义。

---

## 二、贴纸摆件（每条 4 个，共 9 条）

已完成：爱心、情书。每条出 16 张（4 个物件 × 4 张），**每个物件挑 1 张 → 放大（Subtle）→ 下载 PNG**。

**第 1 条 · 情侣**

```text
a single cute 3D miniature figurine of {two shiny gold wedding rings linked together with a small pink heart gem on top, a heart shaped padlock with a tiny key, a pair of red cherries, a small gift box with a ribbon bow}, matte clay with fine felt-like grain texture, soft top-down studio lighting, simple chunky silhouette, minimal details, muted warm pastel colors, three-quarter view, centered, isolated on pure white background, no ground, floating in mid-air --no text, letters, watermark, shadow, multiple objects, knot, rope
```

**第 2 条 · 情侣 + 萌宠**

```text
a single cute 3D miniature figurine of {a pink cloud hugging a heart, a tiny teddy bear holding a heart, a retro movie ticket stub, an orange cat head}, matte clay with fine felt-like grain texture, soft top-down studio lighting, simple chunky silhouette, minimal details, muted warm pastel colors, three-quarter view, centered, isolated on pure white background, no ground, floating in mid-air --no text, letters, watermark, shadow, multiple objects, knot, rope
```

**第 3 条 · 萌宠**

```text
a single cute 3D miniature figurine of {a white kitten curled up sleeping, a corgi sitting, a round paw print badge, a dog bone chew toy}, matte clay with fine felt-like grain texture, soft top-down studio lighting, simple chunky silhouette, minimal details, muted warm pastel colors, three-quarter view, centered, isolated on pure white background, no ground, floating in mid-air --no text, letters, watermark, shadow, multiple objects, knot, rope
```

**第 4 条 · 萌宠**

```text
a single cute 3D miniature figurine of {a fish shaped cat toy, a pet food bowl with kibble, a ball of yarn, a hamster holding a sunflower seed}, matte clay with fine felt-like grain texture, soft top-down studio lighting, simple chunky silhouette, minimal details, muted warm pastel colors, three-quarter view, centered, isolated on pure white background, no ground, floating in mid-air --no text, letters, watermark, shadow, multiple objects, knot, rope
```

**第 5 条 · 桌搭**

```text
a single cute 3D miniature figurine of {retro over-ear headphones, a single chunky keyboard keycap, a small game controller, a vintage film camera}, matte clay with fine felt-like grain texture, soft top-down studio lighting, simple chunky silhouette, minimal details, muted warm pastel colors, three-quarter view, centered, isolated on pure white background, no ground, floating in mid-air --no text, letters, watermark, shadow, multiple objects, knot, rope
```

**第 6 条 · 桌搭**

```text
a single cute 3D miniature figurine of {a coffee cup on a saucer, a tiny desk lamp, a vinyl record, a small potted succulent}, matte clay with fine felt-like grain texture, soft top-down studio lighting, simple chunky silhouette, minimal details, muted warm pastel colors, three-quarter view, centered, isolated on pure white background, no ground, floating in mid-air --no text, letters, watermark, shadow, multiple objects, knot, rope
```

**第 7 条 · 桌搭 + 复古**

```text
a single cute 3D miniature figurine of {a floppy disk, a star shaped enamel pin, a gold crown pin, a rainbow pin}, matte clay with fine felt-like grain texture, soft top-down studio lighting, simple chunky silhouette, minimal details, muted warm pastel colors, three-quarter view, centered, isolated on pure white background, no ground, floating in mid-air --no text, letters, watermark, shadow, multiple objects, knot, rope
```

**第 8 条 · 复古**

```text
a single cute 3D miniature figurine of {a smiley face button badge, a lightning bolt patch, a music note pin, a roll of checkered washi tape}, matte clay with fine felt-like grain texture, soft top-down studio lighting, simple chunky silhouette, minimal details, muted warm pastel colors, three-quarter view, centered, isolated on pure white background, no ground, floating in mid-air --no text, letters, watermark, shadow, multiple objects, knot, rope
```

**第 9 条 · 复古**

```text
a single cute 3D miniature figurine of {a retro cassette tape, a red spotted mushroom}, matte clay with fine felt-like grain texture, soft top-down studio lighting, simple chunky silhouette, minimal details, muted warm pastel colors, three-quarter view, centered, isolated on pure white background, no ground, floating in mid-air --no text, letters, watermark, shadow, multiple objects, knot, rope
```

---

## 三、无缝纹理（1 条 × 4 个）

生成前先点 🗑️ **移除风格参考**。

```text
seamless {walnut wood grain with satin finish, kraft paper with subtle fibers, light blue grid notebook paper, white thermal receipt paper with faint wrinkles} texture, flat even lighting, top-down scan, high resolution --tile
```

> 如果提示不支持 `--tile`，在结尾加上 `--v 6.1`。

---

## 四、皮肤参考图（可选，2 条 × 3 个 + 2 条 × 3 个）

同样不要带风格参考。Basic 额度有限的话可以**跳过这一节**：皮肤最终是用 Metal 程序化绘制的，参考图不是必需的。

**柜门**
```text
front view of a single cabinet door filling the entire frame, {creamy off-white lacquered wood, rich walnut wood with satin oil finish, matte black powder-coated metal}, subtle recessed panel border, small vertical handle on the right edge, empty door with no decorations, soft overhead lighting, flat frontal orthographic view --ar 9:19
```
```text
front view of a single cabinet door filling the entire frame, {brushed 24k gold metal, frosted transparent acrylic with polished edges, deep purple to midnight blue gradient metal with neon pink edge glow}, subtle recessed panel border, small vertical handle on the right edge, empty door with no decorations, soft overhead lighting, flat frontal orthographic view --ar 9:19
```

**柜内**
```text
front view of an open display cabinet interior filling the entire frame, {cream white wood, walnut wood, matte black metal}, six evenly spaced horizontal shelves, warm LED light strip along the top edge, completely empty shelves, symmetrical flat frontal orthographic view --ar 9:19 --no objects, items, decorations, text
```
```text
front view of an open display cabinet interior filling the entire frame, {gold metal with espresso velvet back panel, clear acrylic with frosted white back panel, dark navy with neon pink shelf edges}, six evenly spaced horizontal shelves, warm LED light strip along the top edge, completely empty shelves, symmetrical flat frontal orthographic view --ar 9:19 --no objects, items, decorations, text
```

---

## 五、额度估算（Basic 套餐）

| 内容 | 生成次数 |
| --- | --- |
| 贴纸 36 个 | 36 次，外加大约 10 次重新生成 |
| 放大 36 张 | 36 次 |
| 纹理 4 张 | 4 次 |
| 皮肤参考（可选） | 12 次 |

Basic 每月的 Fast 额度有限，**优先保证贴纸和纹理**，皮肤参考可以留到下个月或者跳过。额度剩余可以在左下角头像 → 订阅管理里查看。

---

## 六、文件命名与交付

放进项目的 `design/raw/` 文件夹。命名尽量按下表，不一致也没关系，能看出是哪个物件就行。

| 组 | 文件名 |
| --- | --- |
| 情侣 | `couple_heart` `couple_letter` `couple_rings` `couple_lock` `couple_cherries` `couple_gift` `couple_cloud` `couple_bear` `couple_ticket` |
| 萌宠 | `pets_cat` `pets_kitten` `pets_corgi` `pets_paw` `pets_bone` `pets_fish` `pets_bowl` `pets_yarn` `pets_hamster` |
| 桌搭 | `desk_headphones` `desk_keycap` `desk_gamepad` `desk_camera` `desk_coffee` `desk_lamp` `desk_vinyl` `desk_succulent` `desk_floppy` |
| 复古 | `retro_star` `retro_crown` `retro_rainbow` `retro_smiley` `retro_bolt` `retro_music` `retro_tape` `retro_cassette` `retro_mushroom` |
| 纹理 | `texture_walnut` `texture_kraft` `texture_grid` `texture_receipt` |
| 皮肤参考 | `ref_door_<皮肤>` `ref_inside_<皮肤>`（可选） |

**拿到素材后我会做：**抠掉白底导出透明 PNG（2 倍、3 倍尺寸）→ 统一裁切留白 → 加上引擎的顶光阴影 → 替换占位贴纸、更新贴纸目录（同时确定哪几个是 Pro 贴纸）。


---

## Session 5：奶油手账高定版（Cream White · 6 孔活页手账套）

把选中的 2 张图放到项目根目录的 `midjourney_session5/` 文件夹里即可：
- 外封面命名：`cream_cover.png`（或任意含 `cover` 字样）
- 内展开命名：`cream_inside.png`（或任意含 `inside` 字样）

### 1. 奶油高定手账 · 外封面（锁屏，`--ar 9:19`）
```text
Strictly flat-lay orthographic top-down view, edge-to-edge full-bleed close-up of a luxury cream-white fine pebbled calfskin leather journal cover, filling the entire frame completely with no background. Delicate warm taupe saddle-stitching running neatly along the outer perimeter, a subtle recessed vertical spine crease near the left edge, and a refined matching cream leather tab clasp with a brushed champagne-gold snap button on the middle-right edge. Clean uninterrupted warm ivory leather surface across the center, soft diffused daylight studio lighting, ultra-realistic macro leather grain and subtle bevel shadows, product photography, Octane render quality --no text, logo, embossing, watermark, hands, pen, desk, table, border margin, tilted angle, perspective --ar 9:19 --stylize 150
```

### 2. 奶油高定手账 · 6 孔金属活页双跨页内展开（iPhone Duo `1878×2670` 专属比例，`--ar 7:10`）
```text
Strictly flat-lay orthographic top-down view, edge-to-edge full-bleed open luxury cream-white pebbled leather 6-ring binder journal spread, symmetrical left and right blank warm ivory paper pages filling the entire frame with no background table. A slim cream leather cover border with fine taupe stitching frames all four outer edges, layered thick cream paper page edges with realistic subtle depth shadow. Down the exact vertical center spine sit six brushed champagne-gold metal binder rings (grouped three near top, three near bottom) with crisp punched paper holes and realistic soft contact shadows. Four minimal low-saturation pastel warm-beige and soft-peach rounded index tabs peek along the far right page edge. Both paper pages are completely blank with natural fine paper fiber texture, soft even diffused studio lighting, museum stationery photography --no text, handwriting, numbers, calendar, grid lines, dots, stickers, pen, clips, hands, desk, table, tilted perspective --ar 7:10 --stylize 150
```
