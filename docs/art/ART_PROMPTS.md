# ART_PROMPTS.md — Between Us (2D Character & Scene Asset Production System)

## 0. ملخص عربي سريع
هذا الملف هو المرجع الرسمي لنظام إنتاج أصول شخصيات تطبيق **Between Us** (**محمد — Boy** و**تسبيح — Girl**) بأسلوب **Stylized 2D** متناسق مع ثيم **Starry Twilight**.

تم فصل البرومبتات إلى ثلاث طبقات مستقلة:
1. **هوية الشخصية (`IDENTITY_LOCK_*`):** الوجه، الملامح، الشعر، النظارة، الحجاب (شكله وموضعه)، الحلق المتماثل، والبنية الجسدية — **ثابتة للأبد** ولا تحتوي أي وصف لوني للملابس.
2. **قصّة الملابس (`OUTFIT_SHAPE_*`):** تصميم القطع، الطيات، الجيوب، الأكمام، والأحذية — **بدون أي ألوان**.
3. **لوحة الألوان (`PALETTE_LOCK`):** المصدر الوحيد لأي كود HEX، مقسمة إلى `OUTFIT_PALETTE` (قابلة للتغيير)، `SIGNATURE_PALETTE` (ثابتة افتراضيًا)، و`PROP_PALETTE` (ألوان العناصر المساعدة).

> **قاعدة ذهبية:** تغيير اللون **ليس** إعادة تصميم للشخصية. وبما أن نماذج الـ AI تقرأ ألوان الصورة المرفقة فعليًا، نستخدم المراجع الأصلية (`MOHAMMED_master_sheet.jfif` و`TASBEEH_master_sheet.jfif`) كـ **Identity References**، والمراجع محايدة الملابس (`MOHAMMED_master_sheet_neutral.jfif` و`TASBEEH_master_sheet_neutral.jfif`) كـ **Outfit Shape References** عند توليد ألوان جديدة.

---

## 1. Global Locks (`STYLE_LOCK` & `PALETTE_LOCK`)

### `STYLE_LOCK` (Mandatory in Every Core & Together Prompt)
> Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading with gentle blush, expressive yet recognizable facial features, consistent stylized 2D character proportions, solid pure white background, no text, no watermark.

*(Note: For Section 7 Gesture Moment Scenes, `STYLE_LOCK` applies with a **fully transparent background** instead of a solid white background.)*

### `PALETTE_LOCK` (Single Source of Truth for HEX Values)
```js
// palette_id: default-v1   (approved 2026-12-08)
// All HEX values live ONLY here. Generation-Ready prompts expand these values
// as derived copies; never introduce unapproved HEX values elsewhere.

const OUTFIT_PALETTE = {          // Changeable per palette_id
  boy: {
    hoodie:           '#712C3B',  // deep burgundy
    hoodieDrawstring: '#6E2938',  // deep burgundy cord
    pants:            '#B8B4B9',  // relaxed light gray
    shoes:            '#2E2E2E',  // classic black-charcoal sneakers
    shoeStripe:       '#FFFFFF',  // crisp white three side stripes
    shoeSole:         '#FFFFFF',  // crisp white sneaker sole
  },
  girl: {
    sweater:          '#F9ECD8',  // creamy off-white knit
    skirt:            '#423169',  // deep midnight-purple
    shoes:            '#FFFFFF',  // clean minimalist white sneakers
  },
};

const SIGNATURE_PALETTE = {       // Fixed by default — visual character signature
  boyGlassesFrame:    '#242D64',  // royal-navy glasses frame
  girlHijab:          '#AC97DD',  // soft lavender hijab (primary visual identifier)
  girlEarrings:       '#E8D5E7',  // delicate silver-lavender dangle earrings
};

const PROP_PALETTE = {            // Scene props — extracted from original ART_PROMPTS.md
  laptop:             '#082674',  // midnight navy
  tablet:             '#9681D9',  // pastel lavender
  tabletAccent:       '#463181',  // deep purple trim
  stickyNote:         '#2C7B91',  // calm teal
  notebookBoy:        '#3365CA',  // royal blue
  notebookGirl:       '#9681D9',  // pastel lavender
  clipboardBoy:       '#082674',  // deep navy
  clipboardGirl:      '#463181',  // deep midnight-purple
  lanyardBoy:         '#2C7B91',  // calm teal
  lanyardGirl:        '#9681D9',  // pastel lavender
  mugBoyHappy:        '#2C7B91',  // calm teal
  mugBoySad:          '#082674',  // midnight navy
  mugGirlHappy:       '#9681D9',  // pastel lavender
  mugGirlSad:         '#463181',  // midnight purple
  pillowBoy:          '#082674',  // midnight navy
  pillowGirl:         '#463181',  // midnight purple
  pillowTogetherGirl: '#9681D9',  // pastel lavender
  blanketBoy:         '#2C7B91',  // calm teal
  blanketGirl:        '#9681D9',  // pastel lavender
  blanketTogether:    '#463181',  // deep purple
  beanbagBoy:         '#3365CA',  // royal blue
  beanbagGirl:        '#9681D9',  // pastel lavender
  headphonesBoy:      '#082674',  // midnight navy
  heartGlowBoy:       '#9681D9',  // pastel lavender
  heartGlowGirl:      '#3365CA',  // royal blue
  cloudSad:           '#2C7B91',  // calm pastel blue-teal
};
```

---

## 2. Character Identity Lock (`IDENTITY_LOCK_*`)

> **Strict Rule:** Zero outfit colors or garment names here. Facial identity, hair, hijab shape/drape, glasses shape, symmetric earrings, and body build only.

### `IDENTITY_LOCK_BOY` (Mohamed — Boy)
> Tall young adult male 2D stylized cartoon character with a broad-shouldered, sturdy, softly muscular and slightly chubby cozy build. Warm light-medium olive skin tone and a soft oval-to-rounded-square face shape. Thick, dark espresso-black wavy hair with natural volume on top, slightly shorter sides, and a couple of soft loose wavy strands falling casually over the forehead. Expressive dark brown almond-shaped eyes, natural medium-thick straight eyebrows with a gentle arch, and a warm, friendly gentle smile. Distinctive medium-large rounded-rectangular eyeglasses (`SIGNATURE_PALETTE.boyGlassesFrame`). Light, neat mustache and short, tidy chin-and-jawline stubble beard.

### `IDENTITY_LOCK_GIRL` (Tasbeeh — Girl)
> Petite, short-statured young adult female 2D stylized cartoon character with a soft, gently curvy cozy build. Warm light-fair olive skin tone and a soft rounded-oval face shape with gentle cheeks. Large, bright, expressive dark brown eyes with delicate dark lashes, well-defined naturally arched dark brown eyebrows, a small soft nose, and a warm, cheerful gentle smile. No glasses. Wearing a neatly wrapped hijab (`SIGNATURE_PALETTE.girlHijab`) with soft, natural folds draped gracefully around the neck and shoulders, with a matching pair of delicate dangle earrings (`SIGNATURE_PALETTE.girlEarrings`) visibly peeking out symmetrically from beneath both the left and right sides of the hijab as a signature detail.

### `CONSISTENCY_RULES` (Mandatory in Every Single-Character Scene)
> Keep the exact same facial features, body build, hair/hijab shape, signature accessories, proportions, and dark-brown outline thickness as the attached Identity Reference Sheet. Single centered character with generous padding, clean readable silhouette suitable for 512x512 and 256x256 widget sizes.

---

## 3. Outfit Shape, Reference Strategy & Palette Override

### `OUTFIT_SHAPE_BOY` (Cut & Structure Only — No Colors)
> Pullover hoodie with soft structured hood, front drawstrings, front kangaroo pocket, ribbed cuffs and hem, and natural soft fabric folds; relaxed straight-leg casual pants; classic low-top athletic sneakers with three clean side stripes and distinct flat sole. Apply colors strictly from `OUTFIT_PALETTE.boy`.

### `OUTFIT_SHAPE_GIRL` (Cut & Structure Only — No Colors)
> Cozy relaxed-fit knit sweater with soft ribbed cuffs and hem; flowing modest full-length A-line skirt with gentle vertical drapes; clean minimalist low-top sneakers with neat laces. Apply colors strictly from `OUTFIT_PALETTE.girl`.

### `REFERENCE_STRATEGY`
- **Identity References (Original Colored Sheets):**
  - `docs/art/MOHAMMED_master_sheet.jfif`
  - `docs/art/TASBEEH_master_sheet.jfif`
  - Preserve face, hair, skin tone, build, glasses (`#242D64`), hijab (`#AC97DD`), and earrings (`#E8D5E7`).
- **Outfit Shape References (Neutral-Outfit Sheets):**
  - `docs/art/MOHAMMED_master_sheet_neutral.jfif`
  - `docs/art/TASBEEH_master_sheet_neutral.jfif`
  - Only changeable garments (`hoodie`, `pants`, `shoes` / `sweater`, `skirt`, `shoes`) are desaturated to neutral gray so the AI does not copy old garment colors when switching `palette_id`.
- **Reuse Policy:** Neutral outfit references are generated once and **never** regenerated when switching `palette_id`; colored Identity References are never regenerated either.

### `PALETTE_OVERRIDE` (For Targeted Recoloring)
- **Template Mode:**
  > `[PALETTE_OVERRIDE]` Replace ONLY `{target_garment}` with `({color_name}, {PALETTE_LOCK_HEX})`. Keep identical face, hair, glasses/hijab/earrings, proportions, pose, garment design, folds, and dark-brown outlines. Do not redesign the character. Do not change any other garment or prop. `[IDENTITY_LOCK_*]` `[OUTFIT_SHAPE_*]`
- **Per-Image Edit:**
  > Edit the attached image. Change ONLY the `{target_garment}` color to `{new_color_description_and_hex}`. Preserve exactly: facial identity, hair/glasses/hijab/earrings, proportions, pose, garment design/folds, style, and dark-brown outlines. Do not redesign. Do not modify other elements. Maintain composition.

---

## 4. Core Scene Prompts — Boy (`boy_*.png`, 11 Scenes)

> **Attachments:** Attach `MOHAMMED_master_sheet.jfif` (Identity) + `MOHAMMED_master_sheet_neutral.jfif` (Outfit Shape when recoloring).

### 1. `boy_base.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` Draw a single centered 3/4-to-waist-up portrait (upper thighs/hips up, face large and expressive, matching the framing scale of `boy_break_sad` while clearly showing upper pants `[OUTFIT_PALETTE.boy.pants]`) facing forward with relaxed posture, a warm welcoming smile, and one hand raised in a small gentle wave. Subtle Starry Twilight accent vibe (`[PROP_PALETTE.notebookBoy]`, `[PROP_PALETTE.stickyNote]`). `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Tall young adult male 2D stylized cartoon character with a broad-shouldered, sturdy, softly muscular and slightly chubby cozy build, warm light-medium olive skin, soft oval-to-rounded-square face, thick dark espresso-black wavy hair with loose forehead strands, dark brown almond eyes, neat mustache and short jawline stubble beard, and medium-large rounded-rectangular royal-navy eyeglasses (`#242D64`). Wearing a pullover hoodie (`#712C3B`) with drawstrings (`#6E2938`), kangaroo pocket hint, ribbed cuffs, and relaxed light gray pants (`#B8B4B9`) visible from hips to upper thighs at the bottom. Single centered 3/4-to-waist-up close portrait (upper thighs/hips up, face large and clear, matching `boy_break_sad` scale) facing forward with relaxed posture, a warm welcoming smile, and one hand raised in a small gentle wave, with subtle Starry Twilight royal-blue (`#3365CA`) and calm-teal (`#2C7B91`) floating sparkle accents. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading with gentle blush, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 2. `boy_studying_normal.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` Draw a single centered scene of him seated at a compact minimal desk, calmly focused on studying with an open notebook, a pen in hand, and a sleek laptop (`[PROP_PALETTE.laptop]`) with a subtle sticky note (`[PROP_PALETTE.stickyNote]`). Calm, attentive expression with a slight gentle smile. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Tall young adult male 2D stylized cartoon character with a broad-shouldered, sturdy, softly muscular and slightly chubby cozy build, warm light-medium olive skin, thick dark espresso-black wavy hair, neat stubble beard, and royal-navy eyeglasses (`#242D64`), wearing a pullover hoodie (`#712C3B`) with drawstrings (`#6E2938`) and relaxed pants (`#B8B4B9`). Single centered scene of him seated at a compact minimal desk, calmly focused on studying with an open notebook, a pen in hand, and a sleek midnight-navy laptop (`#082674`) with a subtle calm-teal sticky note (`#2C7B91`). Calm, attentive expression with a slight gentle smile. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading with gentle blush, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 3. `boy_studying_missing_you.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` Draw a single centered scene of him seated at a compact minimal desk with an open textbook and laptop (`[PROP_PALETTE.laptop]`), resting his chin fondly on one hand while daydreaming with a soft "missing-you" expression, gentle blush, and a small glowing heart (`[PROP_PALETTE.heartGlowBoy]`) floating above him. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Tall young adult male 2D stylized cartoon character with a broad-shouldered, sturdy, softly muscular and slightly chubby cozy build, warm light-medium olive skin, thick dark espresso-black wavy hair, neat stubble beard, and royal-navy eyeglasses (`#242D64`), wearing a pullover hoodie (`#712C3B`) with drawstrings (`#6E2938`). Single centered scene of him seated at a compact minimal desk with an open textbook and midnight-navy laptop (`#082674`), resting his chin fondly on one hand while daydreaming with a soft "missing-you" expression, gentle blush, and a small glowing pastel-lavender heart (`#9681D9`) floating above him. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 4. `boy_at_work_normal.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` Draw a single centered Waist-Up portrait showing him working behind a sleek cozy boutique perfume shop counter/display shelf: wearing his hoodie (`[OUTFIT_PALETTE.boy.hoodie]`) and holding a refined minimalist glass masculine/unisex perfume spray bottle (no ribbon bow) with calm-teal (`[PROP_PALETTE.stickyNote]`) glass tint, while 2–3 neat glass perfume bottles sit cleanly on the warm perfume counter beside him, looking confident, warm, and gently smiling. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Tall young adult male 2D stylized cartoon character with a broad-shouldered, sturdy, softly muscular and slightly chubby cozy build, warm light-medium olive skin, thick dark espresso-black wavy hair, neat mustache and short jawline stubble beard, and royal-navy eyeglasses (`#242D64`), wearing a pullover hoodie (`#712C3B`) with drawstrings (`#6E2938`) and ribbed cuffs. Single centered Waist-Up portrait showing him working behind a sleek cozy boutique perfume shop counter/display shelf: holding a refined minimalist glass masculine/unisex perfume spray bottle (no ribbon bow) with calm-teal (`#2C7B91`) glass tint, while 2–3 neat glass perfume bottles sit cleanly on the warm perfume counter beside him, looking welcoming, confident, and gently smiling. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading with gentle blush, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 5. `boy_working_normal.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` Draw a single centered scene of him actively working on a personal project, leaning slightly forward while typing on a laptop (`[PROP_PALETTE.laptop]`) on a small desk with a notebook (`[PROP_PALETTE.notebookBoy]`) beside it. Engaged, productive, and focused gentle expression. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Tall young adult male 2D stylized cartoon character with a broad-shouldered, sturdy, softly muscular and slightly chubby cozy build, warm light-medium olive skin, thick dark espresso-black wavy hair, neat stubble beard, and royal-navy eyeglasses (`#242D64`), wearing a pullover hoodie (`#712C3B`) with drawstrings (`#6E2938`). Single centered scene of him actively working on a personal project, leaning slightly forward while typing on a midnight-navy laptop (`#082674`) on a small desk with a royal-blue notebook (`#3365CA`) beside it. Engaged, productive, and focused gentle expression. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 6. `boy_break_happy.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` Draw a single centered Waist-Up close cozy pose (matching `boy_break_sad` framing) of him taking a happy break, holding a warm steaming ceramic mug (`[PROP_PALETTE.mugBoyHappy]`) close to his chest with both hands, eyes happily crinkled behind his glasses in a bright, joyful smile with gentle blush. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Tall young adult male 2D stylized cartoon character with a broad-shouldered, sturdy, softly muscular and slightly chubby cozy build, warm light-medium olive skin, thick dark espresso-black wavy hair, neat stubble beard, and royal-navy eyeglasses (`#242D64`), wearing a pullover hoodie (`#712C3B`) with drawstrings (`#6E2938`) and ribbed cuffs. Single centered Waist-Up close cozy pose (chest/hips up, large expressive face matching `boy_break_sad` framing) of him taking a happy break, holding a warm steaming calm-teal ceramic mug (`#2C7B91`) near his chest with both hands, eyes happily crinkled in a bright, cozy, joyful smile with gentle blush. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 7. `boy_break_sad.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` Draw a single centered cozy pose of him taking a quiet break while feeling gently sad/tired, holding a warm ceramic mug (`[PROP_PALETTE.mugBoySad]`) close to his chest with soft downturned eyebrows, a cute gentle pout, and a tiny soft cloud accent (`[PROP_PALETTE.cloudSad]`) floating lightly nearby. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Tall young adult male 2D stylized cartoon character with a broad-shouldered, sturdy, softly muscular and slightly chubby cozy build, warm light-medium olive skin, thick dark espresso-black wavy hair, neat stubble beard, and royal-navy eyeglasses (`#242D64`), wearing a pullover hoodie (`#712C3B`) with ribbed cuffs. Single centered cozy pose of him taking a quiet break while feeling gently sad/tired, holding a warm midnight-navy ceramic mug (`#082674`) close to his chest with soft downturned eyebrows, a cute gentle pout, and a tiny soft pastel-teal cloud accent (`#2C7B91`) floating lightly nearby. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 8. `boy_sleeping_calm.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` Draw a single centered cozy scene of him curled up peacefully asleep on a soft pillow (`[PROP_PALETTE.pillowBoy]`) with a starry blanket (`[PROP_PALETTE.blanketBoy]`) draped over him. Eyes gently closed in a serene smile, his eyeglasses neatly folded resting right beside him on the pillow, and tiny pastel stars floating softly above. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Tall young adult male 2D stylized cartoon character with a broad-shouldered, sturdy, softly muscular and slightly chubby cozy build, warm light-medium olive skin, thick dark espresso-black wavy hair, and neat stubble beard, wearing a pullover hoodie (`#712C3B`). Single centered cozy scene of him curled up peacefully asleep on a soft midnight-navy pillow (`#082674`) with a calm-teal starry blanket (`#2C7B91`) draped over him. Eyes gently closed in a serene smile, his royal-navy eyeglasses (`#242D64`) neatly folded resting right beside him on the pillow, and tiny pastel stars floating softly above. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 9. `boy_sleeping_missing_you.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` Draw a single centered cozy scene of him curled up peacefully asleep on a soft pillow (`[PROP_PALETTE.pillowBoy]`) under a blanket (`[PROP_PALETTE.blanketBoy]`), affectionately hugging a soft plush glowing heart (`[PROP_PALETTE.heartGlowBoy]`) close to his chest. Eyes gently closed with a sweet fond expression and gentle blush, his eyeglasses neatly folded resting right beside him on the pillow. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Tall young adult male 2D stylized cartoon character with a broad-shouldered, sturdy, softly muscular and slightly chubby cozy build, warm light-medium olive skin, thick dark espresso-black wavy hair, and neat stubble beard, wearing a pullover hoodie (`#712C3B`). Single centered cozy scene of him curled up peacefully asleep on a soft midnight-navy pillow (`#082674`) under a calm-teal blanket (`#2C7B91`), affectionately hugging a soft plush glowing pastel-lavender heart (`#9681D9`) close to his chest. Eyes gently closed with a sweet fond expression and gentle blush, his royal-navy eyeglasses (`#242D64`) neatly folded resting right beside him on the pillow. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 10. `boy_relaxing_happy.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` Draw a single centered 3/4-to-waist-up cozy portrait (upper thighs/hips up, clearly showing upper pants `[OUTFIT_PALETTE.boy.pants]`) of him sitting comfortably relaxed on his bed during free time, leaning back against soft royal-blue (`[PROP_PALETTE.beanbagBoy]`) and calm-teal (`[PROP_PALETTE.stickyNote]`) bed pillows with a neat folded bed blanket edge at the bottom, sleek headphones (`[PROP_PALETTE.headphonesBoy]`) resting comfortably around his neck, smiling warmly and carefree. Avoid burgundy props/pillows. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Tall young adult male 2D stylized cartoon character with a broad-shouldered, sturdy, softly muscular and slightly chubby cozy build, warm light-medium olive skin, thick dark espresso-black wavy hair, neat stubble beard, and royal-navy eyeglasses (`#242D64`), wearing a pullover hoodie (`#712C3B`) with drawstrings (`#6E2938`) and relaxed light gray pants (`#B8B4B9`) clearly visible at the bottom from hips to upper thighs. Single centered 3/4-to-waist-up cozy portrait (upper thighs/hips up, large clear face) of him sitting comfortably relaxed on his bed during free time, leaning back against soft royal-blue (`#3365CA`) and calm-teal (`#2C7B91`) bed pillows with a neat folded bed blanket edge at the bottom, sleek midnight-navy headphones (`#082674`) resting around his neck, bright relaxed carefree smile and gentle blush. Avoid burgundy props or pillows. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 11. `boy_coding_normal.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` Draw a single centered Waist-Up portrait of him happily programming/coding at a minimal desk: typing on an angled open midnight-navy laptop (`[PROP_PALETTE.laptop]`) showing colorful stylized code bracket shapes on screen and calm-teal (`[PROP_PALETTE.stickyNote]`) subtle code highlights reflecting softly on his glasses, with a warm ceramic mug (`[PROP_PALETTE.mugBoyHappy]`) nearby and a focused, engaged smile. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Tall young adult male 2D stylized cartoon character with a broad-shouldered, sturdy, softly muscular and slightly chubby cozy build, warm light-medium olive skin, thick dark espresso-black wavy hair, neat mustache and jawline stubble beard, and royal-navy eyeglasses (`#242D64`), wearing a pullover hoodie (`#712C3B`) with drawstrings (`#6E2938`). Single centered Waist-Up portrait of him programming at a compact desk: leaning cheerfully forward while typing on an angled midnight-navy laptop (`#082674`) showing stylized glowing calm-teal (`#2C7B91`) and pastel-lavender (`#9681D9`) code lines/brackets (no readable text) beside a warm calm-teal coffee mug (`#2C7B91`), focused intelligent gentle smile. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading with gentle blush, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

---

## 5. Core Scene Prompts — Girl (`girl_*.png`, 12 Scenes)

> **Attachments:** Attach `TASBEEH_master_sheet.jfif` (Identity) + `TASBEEH_master_sheet_neutral.jfif` (Outfit Shape when recoloring).

### 1. `girl_base.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` Draw a single centered 3/4-to-waist-up close portrait (upper thighs/hips up, face large and expressive, matching `boy_break_sad` face scale while clearly showing upper skirt `[OUTFIT_PALETTE.girl.skirt]`) facing forward with relaxed posture, a warm cheerful smile, and one hand raised in a small gentle wave. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Petite, short-statured young adult female 2D stylized cartoon character with a soft, gently curvy cozy build, warm light-fair olive skin, soft rounded-oval face, large expressive dark brown eyes, arched dark brown eyebrows, no glasses, wearing a neatly draped soft-lavender hijab (`#AC97DD`) with a matching pair of delicate silver-lavender dangle earrings (`#E8D5E7`) peeking out symmetrically from both left and right sides beneath the hijab, a relaxed-fit creamy off-white knit sweater (`#F9ECD8`) with ribbed cuffs, and her deep midnight-purple A-line skirt (`#423169`) clearly visible from waist to upper thighs at the bottom. Single centered 3/4-to-waist-up close portrait (upper thighs/hips up, face large and expressive) facing forward with relaxed posture, a warm cheerful smile, and one hand raised in a small gentle wave. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading with gentle blush, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 2. `girl_studying_normal.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` Draw a single centered scene of her seated at a compact minimal desk, calmly focused on studying with an open notebook (`[PROP_PALETTE.notebookGirl]`), a pen in hand, and a sleek tablet/laptop (`[PROP_PALETTE.tabletAccent]`). Calm, attentive expression with a soft gentle smile. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Petite young adult female 2D stylized cartoon character with warm light-fair olive skin, expressive dark brown eyes, soft-lavender hijab (`#AC97DD`) with symmetrical silver-lavender dangle earrings (`#E8D5E7`) peeking from both sides, wearing a relaxed-fit creamy off-white knit sweater (`#F9ECD8`) and deep midnight-purple long skirt (`#423169`). Single centered scene of her seated at a compact minimal desk, calmly focused on studying with an open pastel-lavender notebook (`#9681D9`), a pen in hand, and a sleek cream-and-deep-purple tablet/laptop (`#463181`). Calm, attentive expression with a soft gentle smile. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading with gentle blush, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 3. `girl_studying_missing_you.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` Draw a single centered scene of her seated at a compact minimal desk with open study books and a notebook (`[PROP_PALETTE.notebookGirl]`), resting her chin fondly on one hand while daydreaming with a soft "missing-you" expression, gentle blush, and a small glowing heart (`[PROP_PALETTE.heartGlowGirl]`) floating above her. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Petite young adult female 2D stylized cartoon character with warm light-fair olive skin, expressive dark brown eyes, soft-lavender hijab (`#AC97DD`) with symmetrical silver-lavender dangle earrings (`#E8D5E7`) peeking from both sides, wearing a relaxed-fit creamy off-white knit sweater (`#F9ECD8`). Single centered scene of her seated at a compact minimal desk with open study books and a pastel-lavender notebook (`#9681D9`), resting her chin fondly on one hand while daydreaming with a soft "missing-you" expression, gentle blush, and a small glowing pastel royal-blue heart (`#3365CA`) floating above her. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 4. `girl_at_work_normal.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` Draw a single centered Waist-Up close portrait showing her on university campus: wearing a neat deep-purple shoulder backpack/tote strap (`[PROP_PALETTE.clipboardGirl]`) over her creamy knit sweater and cradling pastel-lavender (`[PROP_PALETTE.notebookGirl]`) and royal-blue (`[PROP_PALETTE.notebookBoy]`) university textbooks against her arm, smiling brightly and energetically. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Petite young adult female 2D stylized cartoon character with warm light-fair olive skin, large expressive dark brown eyes, no glasses, soft-lavender hijab (`#AC97DD`) with symmetrical silver-lavender dangle earrings (`#E8D5E7`) peeking from both sides, wearing a relaxed-fit creamy off-white knit sweater (`#F9ECD8`). Single centered Waist-Up close portrait showing her at university: wearing a neat deep midnight-purple shoulder tote/backpack strap (`#463181`) and holding stacked pastel-lavender (`#9681D9`) and royal-blue (`#3365CA`) campus textbooks warmly in her arms with a joyful, bright university student smile. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading with gentle blush, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 5. `girl_working_normal.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` Draw a single centered Waist-Up cozy portrait of her doing light home chores / homemaking happily: wearing a cute pastel-lavender apron (`[PROP_PALETTE.notebookGirl]`) over her creamy off-white sweater, holding a fluffy pastel feather duster / tidy cloth (`[PROP_PALETTE.stickyNote]`) with tiny clean sparkle stars nearby, smiling sweetly and energetically. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Petite young adult female 2D stylized cartoon character with warm light-fair olive skin, large expressive dark brown eyes, no glasses, soft-lavender hijab (`#AC97DD`) with symmetrical silver-lavender dangle earrings (`#E8D5E7`) peeking from both sides, wearing a relaxed-fit creamy off-white knit sweater (`#F9ECD8`) and subtle midnight-purple skirt waist (`#423169`). Single centered Waist-Up close portrait of her happily tidying at home: wearing a cozy pastel-lavender apron (`#9681D9`) over her sweater and holding a fluffy calm-teal (`#2C7B91`) pastel feather duster/cleaning cloth with tiny clean sparkle stars nearby, bright warm cheerful smile. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading with gentle blush, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 6. `girl_break_happy.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` Draw a single centered Waist-Up close cozy pose (matching `boy_break_sad` framing) of her taking a happy break, holding a warm steaming ceramic mug (`[PROP_PALETTE.mugGirlHappy]`) close to her chest with both hands, eyes happily crinkled in a bright, warm, joyful smile with gentle blush. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Petite young adult female 2D stylized cartoon character with warm light-fair olive skin, soft-lavender hijab (`#AC97DD`) with symmetrical silver-lavender dangle earrings (`#E8D5E7`) peeking from both sides, wearing a relaxed-fit creamy off-white knit sweater (`#F9ECD8`). Single centered Waist-Up close cozy pose (chest/hips up, large expressive face matching `boy_break_sad` framing) of her taking a happy break, holding a warm steaming pastel-lavender ceramic mug (`#9681D9`) near her chest with both hands, eyes happily crinkled in a bright, warm, joyful smile with gentle blush. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 7. `girl_break_sad.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` Draw a single centered Waist-Up close cozy pose (matching `boy_break_sad` framing) of her taking a quiet break while feeling gently sad/tired, holding a warm ceramic mug (`[PROP_PALETTE.mugGirlSad]`) close to her chest with soft downturned eyebrows, a cute gentle pout, and a tiny soft cloud accent (`[PROP_PALETTE.notebookGirl]`) floating lightly nearby. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Petite young adult female 2D stylized cartoon character with warm light-fair olive skin, soft-lavender hijab (`#AC97DD`) with symmetrical silver-lavender dangle earrings (`#E8D5E7`) peeking from both sides, wearing a relaxed-fit creamy off-white knit sweater (`#F9ECD8`). Single centered Waist-Up close cozy pose (chest/hips up, large expressive face matching `boy_break_sad` framing) of her taking a quiet break while feeling gently sad/tired, holding a warm midnight-purple ceramic mug (`#463181`) close to her chest with soft downturned eyebrows, a cute gentle pout, and a tiny soft pastel-lavender cloud accent (`#9681D9`) floating lightly nearby. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 8. `girl_sleeping_calm.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` Draw a single centered cozy scene of her curled up peacefully asleep on a soft pillow (`[PROP_PALETTE.pillowGirl]`) with a starry blanket (`[PROP_PALETTE.blanketGirl]`) draped over her. Eyes gently closed in a serene smile, with tiny pastel stars floating softly above. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Petite young adult female 2D stylized cartoon character with warm light-fair olive skin, soft-lavender hijab (`#AC97DD`) with symmetrical silver-lavender dangle earrings (`#E8D5E7`) peeking from both sides, wearing a relaxed-fit creamy off-white knit sweater (`#F9ECD8`). Single centered cozy scene of her curled up peacefully asleep on a soft midnight-purple pillow (`#463181`) with a pastel-lavender starry blanket (`#9681D9`) draped over her. Eyes gently closed in a serene smile, with tiny pastel stars floating softly above. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 9. `girl_sleeping_missing_you.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` Draw a single centered cozy scene of her curled up peacefully asleep on a soft pillow (`[PROP_PALETTE.pillowGirl]`) under a blanket (`[PROP_PALETTE.blanketGirl]`), affectionately hugging a soft plush glowing heart (`[PROP_PALETTE.heartGlowGirl]`) close to her chest. Eyes gently closed with a sweet fond expression and gentle blush. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Petite young adult female 2D stylized cartoon character with warm light-fair olive skin, soft-lavender hijab (`#AC97DD`) with symmetrical silver-lavender dangle earrings (`#E8D5E7`) peeking from both sides, wearing a relaxed-fit creamy off-white knit sweater (`#F9ECD8`). Single centered cozy scene of her curled up peacefully asleep on a soft midnight-purple pillow (`#463181`) under a pastel-lavender blanket (`#9681D9`), affectionately hugging a soft plush glowing pastel royal-blue heart (`#3365CA`) close to her chest. Eyes gently closed with a sweet fond expression and gentle blush. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 10. `girl_relaxing_happy.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` Draw a single centered 3/4-to-waist-up cozy portrait (upper thighs/hips up, clearly showing upper skirt `[OUTFIT_PALETTE.girl.skirt]`) of her relaxing happily leaning back against a soft calm-teal cushion (`[PROP_PALETTE.stickyNote]`) with an open midnight-navy laptop (`[PROP_PALETTE.laptop]`) resting comfortably on her lap/in front of her as she watches a cozy movie (no book anywhere), smiling warmly and carefree with gentle blush. Zero lavender or cream furniture behind her. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Petite young adult female 2D stylized cartoon character with warm light-fair olive skin, large expressive dark brown eyes, no glasses, soft-lavender hijab (`#AC97DD`) with symmetrical silver-lavender dangle earrings (`#E8D5E7`) peeking from both sides, wearing a relaxed-fit creamy off-white knit sweater (`#F9ECD8`) and her deep midnight-purple A-line skirt (`#423169`) clearly visible from waist to upper thighs at the bottom. Single centered 3/4-to-waist-up cozy portrait (upper thighs/hips up, large expressive face) of her relaxing happily leaning back against a soft calm-teal cushion (`#2C7B91`) with an open midnight-navy laptop (`#082674`) resting comfortably on her lap/in front of her as she watches a cozy movie (warm happy smile, cozy movie-night vibe, no book anywhere). Zero lavender or cream furniture behind her. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 11. `girl_coding_normal.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` Draw a single centered Waist-Up portrait of her programming/coding at a compact desk: typing happily on a sleek deep-purple laptop (`[PROP_PALETTE.tabletAccent]`) displaying soft pastel-lavender (`[PROP_PALETTE.notebookGirl]`) stylized code bracket shapes (no readable text), warm focused smile and gentle blush. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Petite young adult female 2D stylized cartoon character with warm light-fair olive skin, large expressive dark brown eyes, no glasses, soft-lavender hijab (`#AC97DD`) with symmetrical silver-lavender dangle earrings (`#E8D5E7`) peeking from both sides, wearing a relaxed-fit creamy off-white knit sweater (`#F9ECD8`). Single centered Waist-Up portrait of her happily coding at a compact desk: typing on a sleek deep midnight-purple laptop (`#463181`) with soft pastel-lavender (`#9681D9`) and calm-teal (`#2C7B91`) glowing code UI highlights on screen (no readable text), focused gentle smile and warm cozy lighting. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading with gentle blush, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

### 12. `girl_homework_normal.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` Draw a single centered Waist-Up portrait of her writing university assignments/homework at a minimal desk: pen in hand writing neatly in an open pastel-lavender (`[PROP_PALETTE.notebookGirl]`) notebook with tidy assignment sheets and a small sticky note (`[PROP_PALETTE.stickyNote]`), warm attentive smile. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`
- **Generation-Ready:**
  > Petite young adult female 2D stylized cartoon character with warm light-fair olive skin, large expressive dark brown eyes, no glasses, soft-lavender hijab (`#AC97DD`) with symmetrical silver-lavender dangle earrings (`#E8D5E7`) peeking from both sides, wearing a relaxed-fit creamy off-white knit sweater (`#F9ECD8`). Single centered Waist-Up portrait of her writing university homework at a compact desk: holding a pen and writing neatly inside an open pastel-lavender notebook (`#9681D9`) with crisp assignment papers and a calm-teal (`#2C7B91`) sticky note nearby, attentive warm gentle smile and gentle blush. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, readable silhouette at 512x512 and 256x256, no text, no watermark.

---

## 6. Together Mode Scenes (`together_*.png`, 2 Scenes)

> **Attachments:** Attach BOTH Identity sheets (`MOHAMMED_master_sheet.jfif` + `TASBEEH_master_sheet.jfif`) AND neutral Outfit Shape sheets (`*_neutral.jfif`) when recoloring.

### `TOGETHER_PROPORTIONS_LOCK` (Mandatory in `together_*` Prompts)
> Preserve the cute, noticeable height and build difference between them: the boy is significantly taller and broader-shouldered with a sturdy softly muscular/chubby build (roughly a full head taller, with her head reaching around his shoulder/upper-chest level), while the girl is noticeably petite and shorter with a soft gently curvy build beside him, both drawn in matching stylized 2D proportions and identical dark-brown outline thickness.

### 1. `together_studying.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` `[TOGETHER_PROPORTIONS_LOCK]` Draw both characters centered together in one cozy frame, sitting side-by-side at a shared compact study desk. Open notebooks, a laptop (`[PROP_PALETTE.laptop]`), a tablet (`[PROP_PALETTE.tablet]`), and two warm steaming mugs sit on the desk. They glance warmly at each other with affectionate soft smiles and gentle blush, with a tiny glowing pastel heart floating subtly between them. `[STYLE_LOCK]`
- **Generation-Ready:**
  > Both characters centered together in one cozy frame sitting side-by-side at a shared compact study desk: the taller, broad-shouldered boy with wavy espresso-black hair, neat stubble beard, royal-navy eyeglasses (`#242D64`), and pullover hoodie (`#712C3B`); and the petite, shorter girl (head reaching his shoulder/upper-chest level) with a soft-lavender hijab (`#AC97DD`), symmetrical silver-lavender dangle earrings (`#E8D5E7`), and creamy off-white knit sweater (`#F9ECD8`). Open notebooks, a midnight-navy laptop (`#082674`), a pastel-lavender tablet (`#9681D9`), and two warm steaming mugs sit on the desk. They glance warmly at each other with affectionate soft smiles and gentle blush, with a tiny glowing pastel heart floating subtly between them. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, no text, no watermark.

### 2. `together_sleeping.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` `[TOGETHER_PROPORTIONS_LOCK]` Draw both characters centered together in a sweet, peaceful Starry Twilight resting scene, curled up comfortably napping side-by-side against plush pillows (`[PROP_PALETTE.pillowBoy]`, `[PROP_PALETTE.pillowTogetherGirl]`) under a cozy starry blanket (`[PROP_PALETTE.blanketTogether]`, `[PROP_PALETTE.blanketBoy]`), with his eyeglasses neatly folded beside him on the pillow and her symmetrical earrings subtly peeking from both sides of her hijab. Soft glowing pastel stars and a tiny crescent moon float gently above them. Eyes peacefully closed with serene, happy expressions. `[STYLE_LOCK]`
- **Generation-Ready:**
  > Both characters centered together in a sweet, peaceful Starry Twilight resting scene: the taller, broad-shouldered boy with wavy espresso-black hair, neat stubble beard, and pullover hoodie (`#712C3B`); and the petite, shorter girl with a soft-lavender hijab (`#AC97DD`), symmetrical silver-lavender dangle earrings (`#E8D5E7`), and creamy off-white knit sweater (`#F9ECD8`). Curled up comfortably napping side-by-side against plush midnight-navy (`#082674`) and pastel-lavender (`#9681D9`) pillows under a cozy deep-purple (`#463181`) and calm-teal (`#2C7B91`) starry blanket, with his royal-navy eyeglasses (`#242D64`) neatly folded beside him on the pillow. Soft glowing pastel stars and a tiny crescent moon float gently above them, eyes peacefully closed with serene happy expressions. Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading, solid pure white background, no text, no watermark.

---

## 7. Optional Gesture Moment Scenes (`gestures/together_*.png`, 4 Scenes)

> **Attachments:** Attach BOTH Identity sheets (`MOHAMMED_master_sheet.jfif` + `TASBEEH_master_sheet.jfif`) AND neutral Outfit Shape sheets (`*_neutral.jfif`) when recoloring. Export directly as **512×512 PNG with a fully transparent background** (alpha channel, no background fill) into `assets/characters/source/gestures/`.

### 1. `together_kiss_cheek.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` `[TOGETHER_PROPORTIONS_LOCK]` Draw a quiet, modern anime-style close moment centered in the frame: he leans gently down and gives her a soft, affectionate kiss on her cheek while she tilts her head slightly with a warm blush and happy closed eyes. A tiny heart (`[PROP_PALETTE.heartGlowBoy]`) glows subtly beside them. Fully transparent background, readable silhouette at 512x512 and 256x256. `[STYLE_LOCK except transparent background]`
- **Generation-Ready:**
  > Quiet, modern anime-style close moment centered in the frame: the taller, broad-shouldered boy with wavy espresso-black hair, neat stubble beard, royal-navy eyeglasses (`#242D64`), and pullover hoodie (`#712C3B`) leans gently down to give the petite, shorter girl (head reaching his shoulder/upper-chest level, soft-lavender hijab `#AC97DD`, symmetrical silver-lavender dangle earrings `#E8D5E7`, creamy off-white knit sweater `#F9ECD8`, deep midnight-purple long skirt `#423169`) a soft, affectionate kiss on her cheek while she tilts her head slightly with a warm blush and happy closed eyes. A tiny pastel-lavender heart (`#9681D9`) glows subtly beside them. Soft 2D pastel cel-shading with gentle blush, clean consistent dark-brown outlines, fully transparent background (no background fill, clean alpha edges), readable silhouette at 512x512 and 256x256, no text, no watermark.

### 2. `together_kiss_head.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` `[TOGETHER_PROPORTIONS_LOCK]` Draw a quiet, modern anime-style close moment centered in the frame: he leans gently down to place a tender kiss on the top of her hijab-covered head while she stands close with a serene smile and soft blush. A tiny warm star/heart sparkle floats gently above them. Fully transparent background, readable silhouette at 512x512 and 256x256. `[STYLE_LOCK except transparent background]`
- **Generation-Ready:**
  > Quiet, modern anime-style close moment centered in the frame: the taller, broad-shouldered boy with wavy espresso-black hair, neat stubble beard, royal-navy eyeglasses (`#242D64`), and pullover hoodie (`#712C3B`) leans gently down to place a tender kiss on the top of the petite girl's soft-lavender hijab-covered head (`#AC97DD`) while she stands close (symmetrical silver-lavender dangle earrings `#E8D5E7`, creamy off-white knit sweater `#F9ECD8`, deep midnight-purple long skirt `#423169`) with a serene smile and soft blush. A tiny warm star/heart sparkle floats gently above them. Soft 2D pastel cel-shading with gentle blush, clean consistent dark-brown outlines, fully transparent background (no background fill, clean alpha edges), readable silhouette at 512x512 and 256x256, no text, no watermark.

### 3. `together_hug.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` `[TOGETHER_PROPORTIONS_LOCK]` Draw a quiet, modern anime-style close moment centered in the frame: both characters are wrapped in a warm, comforting hug, her head resting gently near his shoulder/upper chest with his arms around her, both with peaceful happy closed eyes and soft blush. Subtle pastel halo glow (`[PROP_PALETTE.tablet]`, `[PROP_PALETTE.notebookBoy]`) around them. Fully transparent background, readable silhouette at 512x512 and 256x256. `[STYLE_LOCK except transparent background]`
- **Generation-Ready:**
  > Quiet, modern anime-style close moment centered in the frame: the taller, broad-shouldered boy (wavy espresso-black hair, neat stubble beard, royal-navy eyeglasses `#242D64`, pullover hoodie `#712C3B`) and the petite, shorter girl (soft-lavender hijab `#AC97DD`, symmetrical silver-lavender dangle earrings `#E8D5E7`, creamy off-white knit sweater `#F9ECD8`, deep midnight-purple long skirt `#423169`) are wrapped in a warm, comforting hug, her head resting gently near his shoulder/upper chest with his arms around her, both with peaceful happy closed eyes and soft blush. Subtle pastel-lavender (`#9681D9`) and royal-blue (`#3365CA`) halo glow around them. Soft 2D pastel cel-shading with gentle blush, clean consistent dark-brown outlines, fully transparent background (no background fill, clean alpha edges), readable silhouette at 512x512 and 256x256, no text, no watermark.

### 4. `together_sad.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` `[TOGETHER_PROPORTIONS_LOCK]` Draw a gentle, cute anime-style pout moment centered in the frame: they stand slightly apart facing slightly away with a soft, endearing pout and a tiny cloudlet (`[PROP_PALETTE.cloudSad]`) above, keeping the mood light, affectionate, and non-harsh. Fully transparent background, readable silhouette at 512x512 and 256x256. `[STYLE_LOCK except transparent background]`
- **Generation-Ready:**
  > Gentle, cute anime-style pout moment centered in the frame: the taller, broad-shouldered boy (wavy espresso-black hair, neat stubble beard, royal-navy eyeglasses `#242D64`, pullover hoodie `#712C3B`, relaxed pants `#B8B4B9`) and the petite, shorter girl (soft-lavender hijab `#AC97DD`, symmetrical silver-lavender dangle earrings `#E8D5E7`, creamy off-white knit sweater `#F9ECD8`, deep midnight-purple long skirt `#423169`) stand slightly apart facing slightly away with a soft, endearing pout and a tiny pastel blue-teal cloudlet (`#2C7B91`) above, keeping the mood light, affectionate, and non-harsh. Soft 2D pastel cel-shading with gentle blush, clean consistent dark-brown outlines, fully transparent background (no background fill, clean alpha edges), readable silhouette at 512x512 and 256x256, no text, no watermark.

### 5. `together_im_here.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` `[TOGETHER_PROPORTIONS_LOCK]` Draw a quiet, modern anime-style comforting moment centered in the frame (waist-up): he leans gently toward her with one hand reassuringly on her shoulder and the other warmly holding her hand, both sharing soft empathetic smiles. Fully transparent background, readable silhouette at 512x512 and 256x256. `[STYLE_LOCK except transparent background]`
- **Generation-Ready:**
  > Quiet, modern anime-style comforting moment centered in the frame (waist-up): the taller, broad-shouldered boy (wavy espresso-black hair, neat stubble beard, royal-navy eyeglasses `#242D64`, pullover hoodie `#712C3B`, relaxed pants `#B8B4B9`) leans gently toward the petite, shorter girl (soft-lavender hijab `#AC97DD`, symmetrical silver-lavender dangle earrings `#E8D5E7`, creamy off-white knit sweater `#F9ECD8`, deep midnight-purple long skirt `#423169`) with one hand placed reassuringly on her shoulder and his other hand warmly holding hers; both share soft empathetic smiles. Soft 2D pastel cel-shading with gentle blush, clean consistent dark-brown outlines, fully transparent background (no background fill, clean alpha edges), readable silhouette at 512x512 and 256x256, no text, no watermark.

### 6. `together_kiss_cheek_girl.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` `[TOGETHER_PROPORTIONS_LOCK]` Draw a quiet, modern anime-style close moment centered in the frame (waist-up): he leans slightly down with happy closed eyes and a warm blush while she tilts up gently and gives him a soft, affectionate kiss on his cheek. A tiny heart (`[PROP_PALETTE.heartGlowBoy]`) glows subtly beside them. Fully transparent background, readable silhouette at 512x512 and 256x256. `[STYLE_LOCK except transparent background]`
- **Generation-Ready:**
  > Quiet, modern anime-style close moment centered in the frame (waist-up): the taller, broad-shouldered boy (wavy espresso-black hair, neat stubble beard, royal-navy eyeglasses `#242D64`, pullover hoodie `#712C3B`, relaxed pants `#B8B4B9`) leans slightly down with happy closed eyes and a warm blush as the petite, shorter girl (soft-lavender hijab `#AC97DD`, symmetrical silver-lavender dangle earrings `#E8D5E7`, creamy off-white knit sweater `#F9ECD8`, deep midnight-purple long skirt `#423169`) tilts up gently to give him a soft, affectionate kiss on his cheek. A tiny pastel-lavender heart (`#9681D9`) glows subtly beside them. Soft 2D pastel cel-shading with gentle blush, clean consistent dark-brown outlines, fully transparent background (no background fill, clean alpha edges), readable silhouette at 512x512 and 256x256, no text, no watermark.

### 7. `together_kiss_head_girl.png`
- **Template Mode:**
  > `[IDENTITY_LOCK_BOY]` `[OUTFIT_SHAPE_BOY]` `[OUTFIT_PALETTE.boy]` `[SIGNATURE_PALETTE.boyGlassesFrame]` `[IDENTITY_LOCK_GIRL]` `[OUTFIT_SHAPE_GIRL]` `[OUTFIT_PALETTE.girl]` `[SIGNATURE_PALETTE.girlHijab]` `[SIGNATURE_PALETTE.girlEarrings]` `[TOGETHER_PROPORTIONS_LOCK]` Draw a quiet, modern anime-style close moment centered in the frame (waist-up): he bends his head gently down with peaceful closed eyes and a warm blush while she places a tender kiss on his forehead/head with her hand resting softly on his shoulder. A tiny heart (`[PROP_PALETTE.heartGlowBoy]`) floats gently beside them. Fully transparent background, readable silhouette at 512x512 and 256x256. `[STYLE_LOCK except transparent background]`
- **Generation-Ready:**
  > Quiet, modern anime-style close moment centered in the frame (waist-up): the taller, broad-shouldered boy (wavy espresso-black hair, neat stubble beard, royal-navy eyeglasses `#242D64`, pullover hoodie `#712C3B`, relaxed pants `#B8B4B9`) bends his head gently down with peaceful happy closed eyes and a warm blush while the petite, shorter girl (soft-lavender hijab `#AC97DD`, symmetrical silver-lavender dangle earrings `#E8D5E7`, creamy off-white knit sweater `#F9ECD8`, deep midnight-purple long skirt `#423169`) places a tender, affectionate kiss on his forehead/head with her hand resting softly on his shoulder. A tiny pastel-lavender heart (`#9681D9`) floats gently beside them. Soft 2D pastel cel-shading with gentle blush, clean consistent dark-brown outlines, fully transparent background (no background fill, clean alpha edges), readable silhouette at 512x512 and 256x256, no text, no watermark.

---

## 8. Consistency Validation & Generation Log (`CONSISTENCY_VALIDATION`)

### A. Pilot Gate (4 Images Before Any Full Batch)
Before generating a full 26-scene batch for a new `palette_id`, generate **4 pilot images** (1 `boy`, 1 `girl`, 1 `together`, 1 `gesture`) and verify:
1. **Identity:** Face, hair, glasses (`#242D64`), hijab (`#AC97DD`), and symmetric earrings (`#E8D5E7`) match the Identity Reference Sheets.
2. **Outfit Shape:** Hoodie cut, skirt drape, and sneaker stripes match `OUTFIT_SHAPE_*`.
3. **Edges & Alpha:** Clean dark-brown outlines; zero white halo on transparent `gestures/*.png`.
4. **256px Readability:** Silhouette and expression remain clear when downscaled to `256×256` widget size.

### B. Atomic Regeneration Steps
1. Regenerate all target scenes for the approved `palette_id`.
2. Run `dart run tool/sync_character_assets.dart` (generates `512×512` Flutter + `256×256` Android/iOS + updates `manifest.json` hashes).
3. Run `dart run tool/sync_character_assets.dart --dry-run` and `flutter test test/unit/tool/sync_character_assets_test.dart test/unit/domain/day3_character_pipeline_test.dart`.
4. Commit the updated `manifest.json`, source PNGs, and rendered outputs in a single atomic commit.

### C. Approved `palette_id` Generation Log
| `palette_id` | Date Approved | Scenes Regenerated | Notes |
|---|---|---|---|
| `default-v1` | 2026-12-09 | 26 / 26 synced (10 `boy_*`, 10 `girl_*`, 2 `together_*`, 4 `gestures/together_*`) | Full batch completed on `gemini-3.1-flash-image`, processed to 512×512 & 256×256 (genuine RGBA transparent PNGs for all 4 `gestures/*.png`), and synced atomically via `dart run tool/sync_character_assets.dart` (`manifest.json`, `assets/characters/rendered/`, Android `drawable-nodpi`, iOS `Assets.xcassets`). |
