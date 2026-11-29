# ART_PROMPTS.md — Between Us (2D Character & Scene Asset Guide)

## ملخص عربي سريع
هذا الملف هو المرجع الفني الرسمي والنهائي لتوليد شخصيات تطبيق **Between Us** (**محمد — Boy** و**تسبيح — Girl**) بأسلوب **Stylized 2D** دافئ وناعم متناسق مع ثيم **Starry Twilight**، بحيث تحافظ الشخصيتان على ملامحهما، بنيتهما الجسدية، فرق الطول اللطيف بينهما، وملابسهما الثابتة في كل المشاهد وبوضوح تام حتى في مقاس الـ Widget الصغير (`256x256`).

- **بوابة الاعتماد (Approval Gate):** يجب توليد واعتماد الورقتين المرجعيتين (`boy_master_sheet.png` و`girl_master_sheet.png`) أولًا قبل توليد أي مشهد من المشاهد الأساسية.
- **قاعدة التوليد والتفريغ:** في كل مشهد، يتم إرفاق الـ Master Sheet المعتمدة مع الالتزام الحرفي بـ `STYLE_LOCK` و`CHARACTER_SPEC` وخلفية بيضاء صافية (`#FFFFFF`) لسهولة التفريغ إلى PNG شفاف بمقاسات `512x512` و`256x256`.

---

## 1. Global Locks (Style, Palette & Export Rules)

### `STYLE_LOCK` (Mandatory in Every Prompt)
> Soft 2D pastel illustration, clean consistent dark-brown outlines, warm cozy lighting, flat soft cel-shading with gentle blush, expressive yet recognizable facial features, consistent stylized 2D character proportions, solid pure white background (for easy transparent PNG export), no text, no watermark.

### `PALETTE_LOCK` (Starry Twilight Theme)
- **Girl (Tasbeeh) Accents & Aura:** Soft Lavender (`#9681D9`), Midnight Purple (`#463181`), Creamy Off-White.
- **Boy (Mohamed) Accents & Aura:** Royal Blue (`#3365CA`), Calm Teal (`#2C7B91`), Deep Midnight Navy (`#082674`), paired with his Deep Burgundy & Light-Gray Signature Outfit.

### `CONSISTENCY_RULES` (Mandatory in Every Single-Character Scene Prompt)
> Strict visual consistency: keep the exact same facial features, body build, hair/hijab shape, signature details (royal-navy glasses for Boy; symmetrical silver dangle earrings peeking from both sides of the hijab for Girl), signature outfit, proportions, and dark-brown outline thickness as the attached Master Reference Sheet. Single centered character with generous padding, solid pure white background (`#FFFFFF`), clean readable silhouette suitable for 512x512 and 256x256 widget sizes.

---

## 2. Character Identity Lock

### `CHARACTER_BOY_SPEC` (Mohamed — Boy)
> Tall young adult male 2D stylized cartoon character with a broad-shouldered, sturdy, softly muscular and slightly chubby cozy build. Warm light-medium olive skin tone and a soft oval-to-rounded-square face shape. Thick, dark espresso-black wavy hair with natural volume on top, slightly shorter sides, and a couple of soft loose wavy strands falling casually over the forehead. Expressive dark brown almond-shaped eyes, natural medium-thick straight eyebrows with a gentle arch, and a warm, friendly gentle smile. Distinctive medium-large rounded-rectangular eyeglasses with deep royal-navy blue frames (`#082674` / `#3365CA`). Light, neat mustache and short, tidy chin-and-jawline stubble beard. Wearing a consistent Signature Outfit: a cozy deep burgundy pullover hoodie with subtle drawstrings, relaxed light-gray casual pants, and classic black low-top athletic sneakers with three clean white side stripes and white soles.

### `CHARACTER_GIRL_SPEC` (Tasbeeh — Girl)
> Petite, short-statured young adult female 2D stylized cartoon character with a soft, gently curvy cozy build. Warm light-fair olive skin tone and a soft rounded-oval face shape with gentle cheeks. Large, bright, expressive dark brown eyes with delicate dark lashes, well-defined naturally arched dark brown eyebrows, a small soft nose, and a warm, cheerful gentle smile. No glasses. Wearing a neatly wrapped pastel lavender (`#9681D9`) hijab with soft, natural folds draped gracefully around the neck and shoulders, with a matching pair of delicate silver dangle earrings visibly peeking out symmetrically from beneath both the left and right sides of the hijab as a signature detail. Wearing a consistent Signature Outfit: a cozy, relaxed-fit creamy off-white knit sweater, paired with a flowing modest deep midnight-purple (`#463181`) long skirt and clean minimalist white sneakers.

---

## 3. Approval Gate — Master Reference Sheets

> **Note:** Generate and approve these two sheets first. Do not proceed to Section 4 until both sheets pass visual review.

### `boy_master_sheet.png`
> Character reference sheet with 3 distinct views arranged cleanly side-by-side on a solid pure white background (`#FFFFFF`): (1) full-body front-facing neutral standing pose with a warm gentle smile, (2) close-up portrait smiling brightly and happily with crinkled eyes, (3) close-up portrait with a soft cute "missing-you" longing expression, gentle blush, and a tiny floating pastel lavender-blue heart nearby. Subject: `[CHARACTER_BOY_SPEC]`. Style: `[STYLE_LOCK]`. Keep identical facial structure, tall broad-shouldered softly muscular/chubby build, wavy dark hair, deep royal-navy blue eyeglasses, light neat beard, deep burgundy hoodie, light-gray pants, black sneakers with three white side stripes and white soles, and identical dark-brown outline thickness across all three views.

### `girl_master_sheet.png`
> Character reference sheet with 3 distinct views arranged cleanly side-by-side on a solid pure white background (`#FFFFFF`): (1) full-body front-facing neutral standing pose with a warm gentle smile, (2) close-up portrait smiling brightly and happily with crinkled eyes, (3) close-up portrait with a soft cute "missing-you" longing expression, gentle blush, and a tiny floating pastel lavender heart nearby. Subject: `[CHARACTER_GIRL_SPEC]`. Style: `[STYLE_LOCK]`. Keep identical facial structure, petite softly curvy build, arched dark eyebrows, pastel lavender (`#9681D9`) hijab with a matching pair of delicate silver dangle earrings visibly peeking out symmetrically from beneath both left and right sides, creamy off-white knit sweater, deep midnight-purple (`#463181`) long skirt, white sneakers, and identical dark-brown outline thickness across all three views.

---

## 4. Core Scene Prompts — Boy (`boy_*.png`)

> **Attachment Required:** Always attach the approved `boy_master_sheet.png` as the character reference image.

### 1. `boy_base.png`
> Using the exact character, face, tall broad-shouldered softly muscular/chubby build, wavy dark hair, royal-navy glasses, light neat beard, deep burgundy hoodie, light-gray pants, and black-and-white striped sneakers from the attached `boy_master_sheet.png`, draw a single centered full-body standing pose facing forward with relaxed posture, a warm welcoming smile, and one hand giving a small gentle wave. Subtle Starry Twilight royal-blue (`#3365CA`) and calm-teal (`#2C7B91`) accent vibe. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 2. `boy_studying_normal.png`
> Using the exact character, build, and Signature Outfit from the attached `boy_master_sheet.png`, draw a single centered scene of him seated at a compact minimal desk, calmly focused on studying with an open notebook, a pen in hand, and a sleek midnight-navy (`#082674`) laptop with a subtle teal (`#2C7B91`) sticky note. Calm, attentive expression with a slight gentle smile. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 3. `boy_studying_missing_you.png`
> Using the exact character, build, and Signature Outfit from the attached `boy_master_sheet.png`, draw a single centered scene of him seated at a compact minimal desk with an open textbook and midnight-navy (`#082674`) laptop, resting his chin fondly on one hand while daydreaming with a soft "missing-you" expression, gentle blush, and a small glowing pastel lavender (`#9681D9`) heart floating above him. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 4. `boy_at_work_normal.png`
> Using the exact character, build, and Signature Outfit from the attached `boy_master_sheet.png`, draw a single centered full-body or three-quarter pose showing him at work: wearing a simple calm-teal (`#2C7B91`) neck lanyard/ID badge over his deep burgundy hoodie and holding a sleek deep-navy (`#082674`) clipboard/folder, looking focused, reliable, and gently smiling. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 5. `boy_working_normal.png`
> Using the exact character, build, and Signature Outfit from the attached `boy_master_sheet.png`, draw a single centered scene of him actively working on a personal project, leaning slightly forward while typing on a deep-navy (`#082674`) laptop on a small desk with a royal-blue (`#3365CA`) notebook beside it. Engaged, productive, and focused gentle expression. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 6. `boy_break_happy.png`
> Using the exact character, build, and Signature Outfit from the attached `boy_master_sheet.png`, draw a single centered cozy pose of him taking a happy break, holding a warm steaming calm-teal (`#2C7B91`) ceramic mug with both hands, eyes happily crinkled in a bright, cozy, joyful smile with gentle blush. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 7. `boy_break_sad.png`
> Using the exact character, build, and Signature Outfit from the attached `boy_master_sheet.png`, draw a single centered cozy pose of him taking a quiet break while feeling gently sad/tired, holding a warm midnight-navy (`#082674`) ceramic mug close to his chest with soft downturned eyebrows, a cute gentle pout, and a tiny soft pastel-blue cloud accent floating lightly nearby. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 8. `boy_sleeping_calm.png`
> Using the exact character, build, and Signature Outfit (deep burgundy hoodie visible) from the attached `boy_master_sheet.png`, draw a single centered cozy scene of him curled up peacefully asleep on a soft midnight-navy (`#082674`) pillow with a calm-teal (`#2C7B91`) starry blanket draped over him. Eyes gently closed in a serene smile, his royal-navy eyeglasses neatly folded resting right beside him on the pillow, and tiny pastel stars floating softly above. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 9. `boy_sleeping_missing_you.png`
> Using the exact character, build, and Signature Outfit (deep burgundy hoodie visible) from the attached `boy_master_sheet.png`, draw a single centered cozy scene of him curled up peacefully asleep on a soft midnight-navy (`#082674`) pillow under a calm-teal (`#2C7B91`) blanket, affectionately hugging a soft plush glowing pastel lavender (`#9681D9`) heart close to his chest. Eyes gently closed with a sweet fond expression and gentle blush, his royal-navy eyeglasses neatly folded resting right beside him on the pillow. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 10. `boy_relaxing_happy.png`
> Using the exact character, build, and Signature Outfit from the attached `boy_master_sheet.png`, draw a single centered cozy scene of him relaxing happily on a soft royal-blue (`#3365CA`) beanbag cushion, leaning back comfortably with sleek midnight-navy headphones resting around his neck, smiling warmly and carefree. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

---

## 5. Core Scene Prompts — Girl (`girl_*.png`)

> **Attachment Required:** Always attach the approved `girl_master_sheet.png` as the character reference image.

### 1. `girl_base.png`
> Using the exact character, face, petite softly curvy build, arched dark eyebrows, pastel lavender (`#9681D9`) hijab with a matching pair of delicate silver dangle earrings visibly peeking out symmetrically from both left and right sides underneath, creamy off-white knit sweater, deep midnight-purple (`#463181`) long skirt, and white sneakers from the attached `girl_master_sheet.png`, draw a single centered full-body standing pose facing forward with relaxed posture, a warm cheerful smile, and one hand giving a small gentle wave. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 2. `girl_studying_normal.png`
> Using the exact character, build, and Signature Outfit (including symmetrical silver dangle earrings peeking from both sides of her lavender hijab) from the attached `girl_master_sheet.png`, draw a single centered scene of her seated at a compact minimal desk, calmly focused on studying with an open pastel-lavender (`#9681D9`) notebook, a pen in hand, and a sleek cream-and-purple (`#463181`) tablet/laptop. Calm, attentive expression with a soft gentle smile. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 3. `girl_studying_missing_you.png`
> Using the exact character, build, and Signature Outfit (including symmetrical silver dangle earrings peeking from both sides of her lavender hijab) from the attached `girl_master_sheet.png`, draw a single centered scene of her seated at a compact minimal desk with open study books and a pastel-lavender notebook, resting her chin fondly on one hand while daydreaming with a soft "missing-you" expression, gentle blush, and a small glowing pastel royal-blue (`#3365CA`) heart floating above her. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 4. `girl_at_work_normal.png`
> Using the exact character, build, and Signature Outfit (including symmetrical silver dangle earrings peeking from both sides of her lavender hijab) from the attached `girl_master_sheet.png`, draw a single centered full-body or three-quarter pose showing her at work/campus duty: wearing a neat pastel-lavender (`#9681D9`) neck lanyard/ID badge over her creamy knit sweater and holding a deep midnight-purple (`#463181`) folder/clipboard, looking focused, organized, and gently smiling. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 5. `girl_working_normal.png`
> Using the exact character, build, and Signature Outfit (including symmetrical silver dangle earrings peeking from both sides of her lavender hijab) from the attached `girl_master_sheet.png`, draw a single centered scene of her actively working on a personal task/project, seated and typing on a sleek laptop with pastel-lavender (`#9681D9`) stickers and a small notebook beside her. Engaged, creative, and focused gentle expression. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 6. `girl_break_happy.png`
> Using the exact character, build, and Signature Outfit (including symmetrical silver dangle earrings peeking from both sides of her lavender hijab) from the attached `girl_master_sheet.png`, draw a single centered cozy pose of her taking a happy break, holding a warm steaming pastel-lavender (`#9681D9`) ceramic mug with both hands, eyes happily crinkled in a bright, warm, joyful smile with gentle blush. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 7. `girl_break_sad.png`
> Using the exact character, build, and Signature Outfit (including symmetrical silver dangle earrings peeking from both sides of her lavender hijab) from the attached `girl_master_sheet.png`, draw a single centered cozy pose of her taking a quiet break while feeling gently sad/tired, holding a warm midnight-purple (`#463181`) ceramic mug close to her chest with soft downturned eyebrows, a cute gentle pout, and a tiny soft pastel-lavender cloud accent floating lightly nearby. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 8. `girl_sleeping_calm.png`
> Using the exact character, build, and Signature Outfit (pastel lavender hijab with symmetrical silver dangle earrings peeking from both sides and creamy off-white knit sweater visible) from the attached `girl_master_sheet.png`, draw a single centered cozy scene of her curled up peacefully asleep on a soft midnight-purple (`#463181`) pillow with a pastel-lavender (`#9681D9`) starry blanket draped over her. Eyes gently closed in a serene smile, with tiny pastel stars floating softly above. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 9. `girl_sleeping_missing_you.png`
> Using the exact character, build, and Signature Outfit (pastel lavender hijab with symmetrical silver dangle earrings peeking from both sides and creamy off-white knit sweater visible) from the attached `girl_master_sheet.png`, draw a single centered cozy scene of her curled up peacefully asleep on a soft midnight-purple (`#463181`) pillow under a pastel-lavender (`#9681D9`) blanket, affectionately hugging a soft plush glowing pastel royal-blue (`#3365CA`) heart close to her chest. Eyes gently closed with a sweet fond expression and gentle blush. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

### 10. `girl_relaxing_happy.png`
> Using the exact character, build, and Signature Outfit (including symmetrical silver dangle earrings peeking from both sides of her lavender hijab) from the attached `girl_master_sheet.png`, draw a single centered cozy scene of her relaxing happily on a soft pastel-lavender (`#9681D9`) beanbag cushion, leaning back comfortably with a small cozy book resting in her lap, smiling warmly and carefree. `[STYLE_LOCK]` `[CONSISTENCY_RULES]`

---

## 6. Together Mode Scenes (`together_*.png`)

> **Attachments Required:** Always attach BOTH approved `boy_master_sheet.png` AND `girl_master_sheet.png` as character references.

### `TOGETHER_PROPORTIONS_LOCK` (Mandatory in `together_*` Prompts)
> Preserve the cute, noticeable height and build difference between them: the boy is significantly taller and broader-shouldered with a sturdy softly muscular/chubby build (roughly a full head taller, with her head reaching around his shoulder/upper-chest level), while the girl is noticeably petite and shorter with a soft gently curvy build beside him, both drawn in matching stylized 2D proportions and identical dark-brown outline thickness.

### 1. `together_studying.png`
> Using the exact characters, faces, builds, and Signature Outfits from both attached `boy_master_sheet.png` and `girl_master_sheet.png`, draw both characters centered together in one cozy frame, sitting side-by-side at a shared compact study desk. `[TOGETHER_PROPORTIONS_LOCK]` Open notebooks, a midnight-navy (`#082674`) laptop, a pastel-lavender (`#9681D9`) tablet, and two warm steaming mugs sit on the desk. They glance warmly at each other with affectionate soft smiles and gentle blush, with a tiny glowing pastel heart floating subtly between them. Solid pure white background (`#FFFFFF`), consistent dark-brown outlines, no text, no watermark. `[STYLE_LOCK]`

### 2. `together_sleeping.png`
> Using the exact characters, faces, builds, and Signature Outfits from both attached `boy_master_sheet.png` and `girl_master_sheet.png`, draw both characters centered together in a sweet, peaceful Starry Twilight resting scene. `[TOGETHER_PROPORTIONS_LOCK]` They are curled up comfortably napping side-by-side against plush midnight-navy (`#082674`) and pastel-lavender (`#9681D9`) pillows under a cozy deep-purple (`#463181`) and calm-teal (`#2C7B91`) starry blanket, with his royal-navy eyeglasses neatly folded beside him on the pillow and her symmetrical silver earrings subtly peeking from both sides of her lavender hijab. Soft glowing pastel stars and a tiny crescent moon float gently above them. Eyes peacefully closed with serene, happy expressions. Solid pure white background (`#FFFFFF`), consistent dark-brown outlines, no text, no watermark. `[STYLE_LOCK]`