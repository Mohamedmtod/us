# ART_PROMPTS.md — Character Generation & Style Guide

---

## Art Direction: "Starry Twilight" Aesthetic

**Core Style:**
- Soft 2D pastel cartoon illustration
- Dark brown outlines (consistent, clean)
- Warm cozy lighting (never harsh or cold)
- Flat cel-shading with gentle blush (soft shading, no gradients on faces)
- Expressive, recognizable facial features (not generic)
- Consistent proportions across all scenes
- Harmonious warm pastel color palette
- Solid white background → exported to transparent PNG
- **NO studio names, watermarks, or signatures**

**Emotion:** Intimate, warm, calming, slightly dreamy. Like a cozy illustration you'd find in a letter or diary.

---

## Character Details (User Input Required)

### Mohamed (Boy)
**Characteristics Needed:**
- Hair: [color, style, length?]
- Eyes: [color, shape?]
- Face: [round, angular, soft?]
- Outfit: [casual, formal, specific style?]
- Body: [slim, athletic, average?]
- Skin tone: [preference?]
- Distinguishing features: [glasses, marks, etc.?]

**Default Assumptions (if not specified):**
- Warm tan skin tone
- Brown eyes
- Soft oval face
- Casual modern outfit (hoodie, shirt, etc.)
- Average build
- Approachable, friendly expression

### Tasbeeh (Girl)
**Characteristics Needed:**
- Hair: [color, style, length, hijab style?]
- Eyes: [color, shape?]
- Face: [round, angular, soft?]
- Outfit: [casual, formal, specific style?]
- Body: [slim, athletic, average?]
- Skin tone: [preference?]
- Distinguishing features: [jewelry, marks, etc.?]

**Default Assumptions (if not specified):**
- Warm tan skin tone
- Dark eyes
- Soft oval face
- Casual modern outfit with hijab (if preferred)
- Average build
- Warm, expressive expression

---

## Base Scene Prompts (Mohamed)

### boy_base.png
**Prompt:**
A soft 2D pastel cartoon illustration of Mohamed. He's shown in a neutral, relaxed pose, standing or sitting comfortably. His expression is gentle and approachable. Warm lighting, soft colors (pastels: warm creams, gentle blues, warm yellows). Dark brown outlines. White background. No studio name or watermark. Ready to be paired with any activity or mood overlay.

**Style Reference:**
- Similar to watercolor + digital art blend
- Cozy, intimate feeling
- Could be in a diary or letter

---

### boy_studying_normal.png
**Prompt:**
Mohamed in study mode: sitting at a desk or on a floor, focused but not stressed. Pencil or pen in hand. Open book or notebook. Warm, calm lighting. His expression shows gentle concentration. Soft pastels. Dark brown outlines. White background.

---

### boy_studying_missing_you.png
**Prompt:**
Same study scene as above, but Mohamed's expression is wistful—gently sad, thinking of someone. Maybe gazing slightly away from his work. Warm lighting, but slightly more subdued. Soft pastels. Dark brown outlines. White background.

---

### boy_at_work_normal.png
**Prompt:**
Mohamed in work mode: professional but warm. Maybe at a desk with a laptop, or in an office setting. Alert, focused, but not tense. Warm professional lighting. Soft pastels. Dark brown outlines. White background.

---

### boy_working_normal.png
**Prompt:**
Mohamed actively working on something creative or technical. Hands engaged, expression concentrated but relaxed. Maybe sketching, building, or problem-solving. Warm creative lighting. Soft pastels. Dark brown outlines. White background.

---

### boy_break_normal.png
**Prompt:**
Mohamed on a coffee break: relaxed, holding a warm drink. Sitting comfortably, taking a moment. Warm, cozy lighting (like afternoon sunlight). Soft pastels. Dark brown outlines. White background.

---

### boy_sleeping_calm.png
**Prompt:**
Mohamed sleeping peacefully, curled up or resting gently. Eyes closed, serene expression. Soft, dreamy warm lighting (like twilight). Soft pastels (purples, blues, creams). Dark brown outlines. White background.

---

### boy_relaxing_normal.png (Safe Default)
**Prompt:**
Mohamed relaxing at home: could be on a couch, reading, or just sitting comfortably. Fully at ease, content expression. Warm, homey lighting. Soft pastels. Dark brown outlines. White background.

---

### boy_relaxing_missing_you.png
**Prompt:**
Same relaxing scene, but Mohamed's expression shows he's thinking of someone fondly. Warm, wistful. Soft pastels. Dark brown outlines. White background.

---

## Base Scene Prompts (Tasbeeh)

### girl_base.png
**Prompt:**
A soft 2D pastel cartoon illustration of Tasbeeh. She's shown in a neutral, relaxed pose, standing or sitting comfortably. Her expression is warm and kind. Warm lighting, soft colors (pastels: warm creams, gentle purples, warm yellows). Dark brown outlines. White background. No studio name or watermark. Ready to be paired with any activity or mood overlay.

---

### [Follow same structure as Mohamed for all activity/mood combinations]
- girl_studying_normal.png
- girl_studying_missing_you.png
- girl_at_work_normal.png
- girl_working_normal.png
- girl_break_normal.png
- girl_sleeping_calm.png
- girl_relaxing_normal.png (Safe Default)
- girl_relaxing_missing_you.png

---

## Together Scenes (Optional, Enhances Warmth)

### together_studying.png
**Prompt:**
Both Mohamed and Tasbeeh studying together in the same cozy space. Side by side, or across a small table. Both focused but content. Warm, calm creative lighting. Soft pastels. Dark brown outlines. White background. Conveys togetherness without distraction.

---

### together_sleeping.png
**Prompt:**
Both resting peacefully together. Cozy, intimate (but not sexual). Curled up nearby, serene expressions. Soft, dreamy twilight lighting (purples, blues, warm creams). Soft pastels. Dark brown outlines. White background. Conveys safety and closeness.

---

### [Optional] together_break.png, together_relaxing.png
Similar warm, cozy togetherness scenes for other states.

---

## Lottie Animation Overlays (Transparent, 2–3 seconds)

These are separate from character art—they layer on top via `flutter_animate` + `lottie`.

### Zzz (sleeping effect)
- Gentle rising "Z" characters or sleeping bubbles
- Fade in/out slowly
- Warm color (soft yellow)

### Hearts (missing_you effect)
- 3–5 soft pastel hearts floating upward
- Gentle bounce/sway motion
- Pastel pink/purple colors

### Steam (break effect)
- Soft rising steam wisps
- Gentle swirl motion
- Warm cream/white colors

### Cloud (sad/upset effect)
- Single soft minimal cloud drifting across
- Muted gray/blue
- Very slow, peaceful motion (not ominous)

---

## Export Requirements

### File Format
- PNG (24-bit with transparency)
- Solid white background → transparent PNG
- Dimensions:
  - **Source:** 1024x1024 or larger (for quality)
  - **Flutter output:** 512x512
  - **Widget outputs:** 256x256

### Naming Convention
- `{avatar_type}_{activity}_{mood}.png` (e.g., `boy_studying_missing_you.png`)
- `{avatar_type}_base.png` (e.g., `girl_base.png`)
- `together_{activity}.png` (e.g., `together_sleeping.png`)
- All lowercase, underscores, no spaces

### Quality Checks Before Drop-In
1. ✓ Transparent background (no white halos)
2. ✓ Consistent character proportions across all scenes
3. ✓ Dark brown outlines readable at 256x256
4. ✓ No watermarks, studio names, or signatures
5. ✓ Warm, cozy feel consistent across all scenes
6. ✓ Blush/shading visible at smaller sizes

---

## Color Palette Reference (Integration)

**Pastel Palette:**
- Warm Cream: `#F5F3FF`
- Soft Lavender: `#E8DFF5`
- Warm Yellow: `#F9E5B8`
- Soft Peach: `#F5DCC8`
- Muted Pink: `#F5D7E0`

**Character-Specific Halos (Optional Glow):**
- Tasbeeh halo: `#9681D9` / `#463181` (Lavender + Deep Purple)
- Mohamed halo: `#3365CA` / `#2C7B91` (Blue + Teal)

---

## Timeline & Process

1. **Submit Character Details:** Mohamed & Tasbeeh feature descriptions
2. **Generate Master Reference Sheets:** Both characters in neutral pose (approve before proceeding)
3. **Generate Scene Variants:** All activity/mood combinations
4. **Review & Approve:** Check consistency, warmth, style
5. **Archive Originals & Prompts:** Store in `design_archive/` for reference
6. **Export & Drop In:** Run `tool/sync_character_assets.dart` → automatic sync to Flutter/iOS/Android

---

## Tools & Platforms

**Recommended:**
- Midjourney, DALL-E 3, or Stable Diffusion (with detailed prompts)
- Photoshop/Procreate for touch-ups (remove watermarks, adjust transparency)
- ImageOptim or TinyPNG for final compression

**Avoid:**
- Animated GIFs or video (PNG only)
- Harsh lighting or cold colors
- Generic AI-generated faces (use detailed character descriptions)
- Overly complex scenes (simple, intimate focus)

---

**Ready to generate?** Provide character details above, and we'll create prompts for each tool. The first drop-in of Mohamed & Tasbeeh base scenes unlocks visual momentum for the entire project.
