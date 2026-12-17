# HANDOFF.md — Agent Communication

**Last Updated:** Day 16 done (`2026-12-16`)

---

## From Day 16 → Owner / Next Session

### Landed & Verified Live (`ADR-ENV-21`, details: `progress/day-16.md`)
- **Full 34-Screenshot UI/UX & Widget Polish:** Fixed `together_studying` sleeves & `together_hug` hijab tail masks (`0.35%` max bleed), wired 6 new `_girl` interaction/jar/banner twins (`54` total), made Bottom Sheets opaque with drag handles, fixed Light mode chip borders & FAB/button WCAG contrast (`> 10:1`), added labeled gradient Hue/Lightness sliders + luminance checkmarks to Outfit Customizer, synced dynamic greeting icon, styled destructive actions (`فك الربط` / `حذف الحساب`), enforced RTL `قبول 🤍` on Android widgets, added semantic teal/slate widget badges & live `Together Mode` inside the widget.
- **Automated & Live QA:** `flutter analyze` clean, `sync_character_assets.dart --dry-run` `29` scenes validated, `270/270` tests pass, Release APK (`70.6MB`, `29/29` + 5 widget BG drawables) installed and visually re-verified across `UIUX/` (`34/34` valid PNGs) on `RMX2170` & `emulator-5554` with zero `TransactionTooLargeException`.
- **Remote Backend:** Migration `20261211000100_adr_env_19_personalization.sql` pushed live (`coding`, `homework`, `outfit_color_hex`, `outfit_secondary_hex`, `outfit_tertiary_hex` on `profiles`) and `push-dispatch` `v5` deployed (`ACTIVE`) with warm first-person Egyptian notifications.
- **UI Personalization & Motion:** Bundled rounded Arabic `BalooBhaijaan2` font, rewrote 236 AR/EN ARB keys to direct first-person voice (`فاضي`/`فاضية`, `في محل العطور`, `في الجامعة`, `بنضّف البيت`, `شغال/ة برمجة`, `بكتب واجبات`), filtered activity chips per avatar, extended `accept` moments to `11.2s` with instant `تخطي` Skip button, added `sparkles.json` Lottie + Hero Speech Bubble (`< 6h`), and upgraded Android native widgets (`BetweenUsWidgetHelper.kt`, `25` payload keys) to Canvas bitmaps supporting rounded font, synced masks, and a non-overlapping side-pointing speech bubble.
- **Waist-Up V2 Art, Zero-Bleed Masks, Haptics & Unstretched Widget Live QA:** Completed all remaining 5 Batch-2 scenes (`boy_base`, `girl_base`, `boy_relaxing_happy`, `girl_relaxing_happy` with calm-teal cushion, `girl_break_sad` -> **29/29 scenes complete**), upgraded `tool/build_outfit_masks.dart` to Ink-Bounded Region Growing (uniform crown-to-tail hijab, smooth zero-halo dark sweaters, zero chair/desk/cushion/cloud bleed, max Gate 0 overlap `0.35% <= 0.50%`), added `AppHaptics` multi-step patterns + `VIBRATE` permission across all interactive UI screens, fixed Android widget stretching (`fitCenter` + orientation-aware transparent Canvas + vertically centered tall layout), and verified live across **both** `RMX2170` (`326b22a7`, Girl) and `emulator-5554` (Boy): `#D96B98`/`#2C7B91`/`#1F6F5B` multi-piece sheet preview & Realtime sync, recolored `studying`/`coding`/`relaxing`/`break_sad` scenes without furniture bleed, pinned `1:1` unstretched tall launcher widget (`id=30`), clean default outfit reset, and zero logcat errors.

### **`OWNER ACTION REQUIRED` / Pending Checks**
1. **Clean Up Orphan QA Accounts & Verify Cascade Deletion (`service_role` SQL):**
   - An earlier aborted setup run (`2026-12-10 ~18:20 UTC`) created 2 unpaired `qa.*@gmail.com` accounts in `auth.users`, and two tracked test accounts also exist. Run in Supabase Studio SQL Editor: `SELECT id, email, created_at FROM auth.users WHERE email LIKE 'qa.%@gmail.com';` and purge test rows cleanly before launch.
2. **Confirm Email (Last Pre-Launch Step):** Re-enable **Confirm email** in Supabase Auth dashboard before distributing to Tasbeeh.

### Other Deferred / Unverified Items (Honest)
3. **Physical / Background Device Mechanics (`MANUAL CHECK REQUIRED`):** Pinned tall Canvas Widget (`id=30`) is visually verified live on `RMX2170`; physical motor feel of `AppHaptics` waveforms, finger-drag resize (`onAppWidgetOptionsChanged`), and killed-app FCM lock-screen delivery remain for manual verification.
5. **iOS Build & Widget (`unverified`):** Run `codemagic.yaml` on Mac, add WidgetKit extension target, verify `بينّا` display name & `AppIcon.appiconset`, sideload & test on iPhone.
6. **Deferred Feature — Shake Gesture (Accelerometer):** Explicitly deferred from Day 13 (`TYPE_LINEAR_ACCELERATION` + continuous `EventChannel` battery overhead relative to tap/hold UX).
7. **Release Keystore (Optional / Play Store Only):** Current Release APK is **`debug-signed release`** (`no android/key.properties`). Sideloading works directly, but Play Store distribution requires an upload keystore outside Git.
