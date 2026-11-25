# DuoShelf Midjourney 提示词

> 用途：生成样例图，用来定视觉方向，以及产出贴纸和纹理素材。
> 提示词统一用英文，Midjourney 对英文理解最好。参数按 Midjourney V7 编写，如果你用的是更新版本，把 `--v 7` 换成当前版本号即可。

## 使用顺序（保证整套风格统一）

1. **先跑「0. 风格锚点」**，从结果里挑一张最满意的，复制它的图片链接。
2. 后面所有提示词末尾加上 `--sref <这张图的链接>`，整套贴纸和皮肤的光影、质感就会保持一致。
3. 贴纸统一用**纯白背景、不带阴影**：阴影由 App 引擎统一添加，背景之后抠掉即可（Photoshop、remove.bg，或之后 App 内置的 Vision 抠图）。
4. Midjourney 不能直接输出透明 PNG，抠图是必经的一步。
5. 素材要上架商用，需要使用 Midjourney **付费套餐**生成；建议开启 Stealth（隐身）模式，避免作品公开。

---

## 0. 风格锚点（先跑这条）

```text
a cute 3D miniature collectible object set on a pure white background, soft studio lighting from directly above, gentle rim light, matte clay and glossy enamel materials, rounded chunky shapes, pastel and warm tones, high detail product render, isometric three-quarter view, clean and minimal, no shadow on background --ar 1:1 --style raw --s 150 --v 7
```

---

## 1. 贴纸挂件（4 个主题，每套约 9~10 个）

### 1.1 单个贴纸模板（推荐，便于抠图）

把 `<OBJECT>` 换成下面清单里的物品，每次生成一个：

```text
a single cute 3D sticker of <OBJECT>, thick die-cut white border, glossy vinyl finish, soft top-down studio lighting, subtle bevel and thickness, centered, isolated on pure white background, no drop shadow, product render, kawaii but premium --ar 1:1 --style raw --s 120 --no text, letters, watermark, background objects --v 7
```

**物品清单**

| 主题 | `<OBJECT>` 可选项 |
| --- | --- |
| 情侣纪念 | a red enamel heart magnet; a vintage love letter envelope with wax seal; two interlocked rings; a heart-shaped padlock with key; a polaroid of two hands holding; a cherry pair; a tiny gift box with ribbon; a pink cloud with sparkles; a "date night" movie ticket stub |
| 萌宠 | a fluffy orange cat face; a corgi butt; a paw print badge; a dog bone toy; a fish-shaped cat toy; a tiny pet food bowl; a yarn ball; a sleeping white kitten curled up; a hamster holding a sunflower seed |
| 极简数码桌搭 | retro over-ear headphones; a mechanical keyboard keycap; a mini game controller; a film camera; a ceramic coffee cup on saucer; a tiny desk lamp; a vinyl record; a pixel-art floppy disk; a small potted succulent |
| 复古徽章胶带 | a retro enamel pin of a star; a vintage travel patch; a strip of washi tape with checker pattern; a gold crown pin; a music note enamel pin; a smiley face button badge; a lightning bolt patch; a leaf sticker; a retro rainbow pin |

### 1.2 整版贴纸（用于看整体风格）

```text
sticker sheet of 9 cute 3D die-cut stickers, theme: <THEME>, glossy vinyl, thick white borders, consistent soft top-down lighting, evenly spaced grid on pure white background, no overlapping, premium kawaii product render --ar 1:1 --style raw --s 150 --no text, watermark --v 7
```

`<THEME>` 可以换成：`couple anniversary and love notes` / `cute pets cats and dogs` / `minimal tech desk setup gadgets` / `retro enamel pins and washi tape`

---

## 2. 柜门（表层 / 锁屏）样例：6 套皮肤

直板 iPhone 竖屏比例用 `--ar 9:19`；iPhone Duo 外屏用 `--ar 2:3`。

```text
front view of a single cabinet door filling the entire frame, <MATERIAL>, subtle recessed panel border, small vertical handle on the right edge, a few cute polaroid photos, a yellow sticky note with tape and round magnets stuck on the door, soft overhead lighting, flat frontal orthographic view, phone wallpaper composition, top 30 percent kept clean for the clock --ar 9:19 --style raw --s 100 --v 7
```

| 皮肤 | `<MATERIAL>` |
| --- | --- |
| 奶油复古白 | creamy off-white lacquered wood with faint grain, warm vintage tone |
| 胡桃木纹 | rich walnut wood with natural grain, satin oil finish |
| 磨砂黑漆 | matte black powder-coated metal with fine micro texture |
| 24K 纯金 | brushed 24k gold metal with anisotropic highlights, luxurious |
| 透明亚克力 | frosted transparent acrylic with polished beveled edges, soft light passing through |
| 赛博渐变 | deep purple to midnight blue gradient metal with neon pink edge glow, cyberpunk |

---

## 3. 柜内（里层 / 主屏）样例：空隔板展示柜

用来当主屏壁纸，**隔板上不要放东西**，留给 App 图标站。

```text
front view of an open display cabinet interior filling the entire frame, <INTERIOR>, six evenly spaced horizontal shelves, a warm LED light strip glowing along the top edge, soft shadows under each shelf, completely empty shelves, symmetrical flat frontal orthographic view, phone home screen wallpaper --ar 9:19 --style raw --s 100 --no objects, items, decorations, text --v 7
```

| 皮肤 | `<INTERIOR>` |
| --- | --- |
| 奶油复古白 | cream white wooden cabinet with light beige back panel |
| 胡桃木纹 | walnut wood frame and shelves with warm beige back panel |
| 磨砂黑漆 | matte black metal cabinet with dark charcoal back panel and warm light |
| 24K 纯金 | gold metal frame and shelves with deep espresso brown velvet back panel |
| 透明亚克力 | clear acrylic shelves with soft white frosted back panel |
| 赛博渐变 | dark navy cabinet with neon pink shelf edges and cyan top light |

**iPhone Duo 展开内屏版**：把 `six evenly spaced horizontal shelves` 改成 `six shelves with three vertical dividers, wide layout`，比例改成 `--ar 7:10`。

**道具货架版**（宣传图用，隔板上摆满东西）：去掉 `--no objects...`，把 `completely empty shelves` 换成 `shelves filled with cute 3D collectibles: tiny headphones, a cat figurine, a coffee cup, a film camera, enamel pins`。

---

## 4. 可直接使用的无缝纹理

加了 `--tile` 生成的是可以无缝平铺的纹理，生成后可以直接作为 App 素材。

```text
seamless walnut wood grain texture, satin finish, even soft lighting, top-down flat scan, high resolution --tile --ar 1:1 --style raw --v 7
```

```text
seamless kraft paper texture with subtle fibers, flat even lighting, top-down scan --tile --ar 1:1 --style raw --v 7
```

```text
seamless light blue grid notebook paper texture, flat even lighting, top-down scan --tile --ar 1:1 --style raw --v 7
```

```text
seamless white thermal receipt paper texture, faint wrinkles, flat even lighting --tile --ar 1:1 --style raw --v 7
```

---

## 5. 相框与便签纸

```text
an empty <FRAME> photo frame, flat front view, isolated on pure white background, realistic paper texture, soft even lighting, no shadow --ar 4:5 --style raw --v 7
```

`<FRAME>` 可以换成：`classic white polaroid` / `vintage 35mm film negative strip` / `torn-edge kraft paper`

```text
a single <PAPER> sticky note with a piece of <FASTENER> at the top, flat front view, isolated on pure white background, no shadow, blank with no writing --ar 1:1 --style raw --v 7
```

- `<PAPER>`：`yellow square` / `kraft paper` / `blue grid paper` / `white thermal receipt`
- `<FASTENER>`：`beige washi tape` / `a round red magnet`

---

## 6. 宣传主视觉（小红书封面）

```text
a modern smartphone lying on a cozy wooden desk, its lock screen shows a cream cabinet door decorated with polaroid photos, sticky notes and cute 3D stickers, next to it a second phone shows a home screen with app icons standing neatly on glowing wooden shelves, soft morning window light, lifestyle product photography, shallow depth of field --ar 3:4 --s 200 --v 7
```

```text
a foldable smartphone half-open on a desk, the outer screen shows a decorated cabinet door with photos and notes, the inner screen reveals a wide lit display cabinet with app icons on shelves, magical reveal moment, soft warm light, premium product photography --ar 3:4 --s 200 --v 7
```

> 宣传图里的手机屏幕内容最终要换成 App 真实截图，避免宣传效果和实际不符。
