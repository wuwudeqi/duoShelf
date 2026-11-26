# DuoShelf Midjourney 素材生成清单（网页版 · 正式版）

风格方向：**哑光陶土 / 羊毛毡质感的立体小摆件**，以你生成的第一张 9 宫格图作为风格锚点。

---

## 一、网页版准备（只需设置一次）

1. **上传风格锚点**：把那张 9 宫格图拖进 midjourney.com 的输入框，在弹出的选项里选 **Style Reference（风格参考）**。之后每次生成都保持选中，整套素材的质感和光影就会统一。
   - 也可以复制那张图的链接，写成提示词里的 `--sref <链接>`，两种方式效果相同。
2. **设置面板**：点输入框右侧的滑杆图标，设置为：
   - Version：**7**
   - Mode：**Raw**
   - Stylize：**100~150**
   - Aspect Ratio：**1:1**
   - Speed：**Fast**（下面会用「批量写法」一次提交多个任务，需要 Fast 模式）
   > 提示词末尾写的参数会覆盖面板设置，所以下面的提示词已经把参数写全了，直接复制即可。
3. **批量写法**：提示词里的 `{A, B, C}` 会自动拆成多个任务，一次提交就能生成整组 9 个物件。

---

## 二、贴纸摆件（4 组 × 9 个 = 36 个）

每条提示词提交后会生成 9 个任务，每个任务出 4 张图。每个物件**挑一张最好的 → 点 Upscale（Subtle）放大 → 下载 PNG**。

### 2.1 情侣纪念

```text
a single cute 3D miniature figurine of {a glossy red enamel heart, a love letter envelope with a heart wax seal, two interlocked gold rings, a heart shaped padlock with a tiny key, a pair of red cherries, a small gift box with a ribbon bow, a pink cloud hugging a heart, a tiny teddy bear holding a heart, a retro movie ticket stub}, matte clay with fine felt-like grain texture, soft top-down studio lighting, simple chunky silhouette, minimal details, muted warm pastel colors, three-quarter view, centered, isolated on pure white background, no ground --ar 1:1 --raw --s 120 --no text, letters, watermark, shadow, multiple objects --v 7
```

### 2.2 萌宠

```text
a single cute 3D miniature figurine of {an orange cat head, a white kitten curled up sleeping, a corgi sitting, a round paw print badge, a dog bone chew toy, a fish shaped cat toy, a pet food bowl with kibble, a ball of yarn, a hamster holding a sunflower seed}, matte clay with fine felt-like grain texture, soft top-down studio lighting, simple chunky silhouette, minimal details, muted warm pastel colors, three-quarter view, centered, isolated on pure white background, no ground --ar 1:1 --raw --s 120 --no text, letters, watermark, shadow, multiple objects --v 7
```

### 2.3 极简数码桌搭

```text
a single cute 3D miniature figurine of {retro over-ear headphones, a single chunky keyboard keycap, a small game controller, a vintage film camera, a coffee cup on a saucer, a tiny desk lamp, a vinyl record, a small potted succulent, a floppy disk}, matte clay with fine felt-like grain texture, soft top-down studio lighting, simple chunky silhouette, minimal details, muted warm pastel colors, three-quarter view, centered, isolated on pure white background, no ground --ar 1:1 --raw --s 120 --no text, letters, watermark, shadow, multiple objects --v 7
```

### 2.4 复古徽章

```text
a single cute 3D miniature figurine of {a star shaped enamel pin, a gold crown pin, a rainbow pin, a smiley face button badge, a lightning bolt patch, a music note pin, a roll of checkered washi tape, a retro cassette tape, a red spotted mushroom}, matte clay with fine felt-like grain texture, soft top-down studio lighting, simple chunky silhouette, minimal details, muted warm pastel colors, three-quarter view, centered, isolated on pure white background, no ground --ar 1:1 --raw --s 120 --no text, letters, watermark, shadow, multiple objects --v 7
```

> 如果出图里带了文字或多个物体，单独对那一个物件重新生成（Reroll），或者用 Vary（Subtle）微调。

---

## 三、无缝纹理（4 张，直接作为 App 素材）

```text
seamless {walnut wood grain with satin finish, kraft paper with subtle fibers, light blue grid notebook paper, white thermal receipt paper with faint wrinkles} texture, flat even lighting, top-down scan, high resolution --tile --ar 1:1 --raw --v 7
```

> 如果 V7 提示不支持 `--tile`，把 `--v 7` 改成 `--v 6.1`。纹理**不需要**风格参考，生成前先取消 Style Reference。

---

## 四、皮肤参考图（可选，只做视觉参考）

做这一组时同样先取消 Style Reference。

**柜门（锁屏）**

```text
front view of a single cabinet door filling the entire frame, {creamy off-white lacquered wood, rich walnut wood with satin oil finish, matte black powder-coated metal, brushed 24k gold metal, frosted transparent acrylic with polished edges, deep purple to midnight blue gradient metal with neon pink edge glow}, subtle recessed panel border, small vertical handle on the right edge, empty door with no decorations, soft overhead lighting, flat frontal orthographic view --ar 9:19 --raw --s 100 --v 7
```

**柜内（主屏）**

```text
front view of an open display cabinet interior filling the entire frame, {cream white wood, walnut wood, matte black metal, gold metal with espresso velvet back panel, clear acrylic with frosted white back panel, dark navy with neon pink shelf edges}, six evenly spaced horizontal shelves, warm LED light strip along the top edge, completely empty shelves, symmetrical flat frontal orthographic view --ar 9:19 --raw --s 100 --no objects, items, decorations, text --v 7
```

---

## 五、文件命名与交付

下载后按下表重命名，放进项目的 `design/raw/` 文件夹（已经建好）。命名不一定要完全一致，放对文件夹、能看出是哪个物件就行，我会统一处理。

| 组 | 文件名（按提示词里的顺序） |
| --- | --- |
| 情侣 | `couple_heart` `couple_letter` `couple_rings` `couple_lock` `couple_cherries` `couple_gift` `couple_cloud` `couple_bear` `couple_ticket` |
| 萌宠 | `pets_cat` `pets_kitten` `pets_corgi` `pets_paw` `pets_bone` `pets_fish` `pets_bowl` `pets_yarn` `pets_hamster` |
| 桌搭 | `desk_headphones` `desk_keycap` `desk_gamepad` `desk_camera` `desk_coffee` `desk_lamp` `desk_vinyl` `desk_succulent` `desk_floppy` |
| 复古 | `retro_star` `retro_crown` `retro_rainbow` `retro_smiley` `retro_bolt` `retro_music` `retro_tape` `retro_cassette` `retro_mushroom` |
| 纹理 | `texture_walnut` `texture_kraft` `texture_grid` `texture_receipt` |
| 皮肤参考 | `ref_door_<皮肤>` `ref_inside_<皮肤>`（可选） |

**拿到素材后我会做：**
1. 批量抠掉白底，导出透明 PNG（2 倍、3 倍尺寸）；
2. 统一裁切和留白，再加上 App 引擎的顶光阴影；
3. 替换掉目前的 SF Symbols 占位贴纸，更新贴纸目录（同时确定哪几个是 Pro 贴纸）。
