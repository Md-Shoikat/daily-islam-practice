# Design spec (approved Figma design)

Figma: https://www.figma.com/design/qnxuJOSUryXtQ5AY33Mowa
If PNG exports exist in `docs/design/`, they are the visual reference; this file gives the exact values.

## Tokens (light mode; derive dark mode from the same palette)

| Token | Hex | Use |
|---|---|---|
| green/900 | #0F3D2E | primary, headings, dark cards, active nav |
| green/800 | #164A39 | surfaces on dark green (counter circle, stat boxes) |
| green/700 | #1E7A55 | progress fill, "done" states, checked boxes |
| green/600 | #1D5442 | round buttons on dark green |
| green/track | #2C5E4B | ring/bar track on dark green |
| gold/500 | #D9B44A | accent: progress ring, CTA button, banner |
| gold/700 | #7A5C0E | Arabic text on light, gold text, bell icon |
| gold/light | #E8D49A | Arabic / highlight text on dark green |
| gold/100 | #FBF5E4 | light gold chip / Arabic box background |
| gold/200 | #F6E7B8 | "partial" day |
| gold/text | #5C4508 | text on gold/200 |
| mint/100 | #E3F2EA | "complete" chip, posture chip |
| bg | #F3F5F1 | screen background |
| surface | #FFFFFF | cards |
| border | #E1E7E2 | 1px card border |
| border/strong | #C9D3CC | outlined chips / secondary buttons |
| track/light | #E6ECE7 | progress track on light |
| checkbox/border | #9FB0A7 | unchecked checkbox border (2px) |
| text/primary | #17261F | body text |
| text/muted | #4E6158 | secondary text |
| text/nav | #5D6F66 | inactive nav |
| text/on-dark-muted | #CFE0D7 | secondary text on dark green |

Fonts: Hind Siliguri (Bangla), Amiri (Arabic, RTL). Screen padding 18px sides, 28px top. Card radius 18, chip radius 10–18, gap between sections 14. Touch targets ≥ 44px.

## Bottom nav (all 4 tabs)
White, 72px, 1px top border. Icon 22 + label 12. Active: green/900 bold; inactive: text/nav.

## 01 ওজিফা (home)
- Header row: left column "আসসালামু আলাইকুম" (13, muted) / "আজকের ওজিফা" (26 bold, green/900) / today's Bangla date (13, muted). Right: round green/900 button 44px high, "+ নতুন" (white, 14 semibold). No floating button.
- Summary card (green/900, radius 18, padding 14/16): 52px gold progress ring (track green/track) + column: "আজকের মোট অগ্রগতি" (13, on-dark-muted), "read today / sum of daily goals বার" (20 bold white), "Xটির মধ্যে Yটি ওজিফা আজ সম্পূর্ণ" (13, gold/light).
- Wazifa card (white, 1px border, radius 18, padding 14/16, gap 9): row = name (18 bold green/900) left + Arabic (Amiri 20, gold/700) right; 8px progress bar (track/light, fill green/700); row = "done / target" left + "X দিন বাকি" right (13 muted); chip (radius 10, padding 6/10, gold/100) = "আজ পড়তে হবে X বার" (13 semibold) left + "পড়েছেন Y" (13 semibold gold/700) right. When today's goal is met the chip is mint/100 and the right text is "সম্পূর্ণ ✓" in green/700. Keep the ⋮ edit/delete menu.

## 02 তাসবিহ কাউন্টার
Full screen green/900, space-between column, padding 28/18/24.
- Top bar: back (44 round, green/600) · wazifa name (18 semibold white) · undo (44 round, green/600).
- Arabic (Amiri 40, gold/light, centered) + "অর্থ: …" (15, on-dark-muted) if a meaning exists.
- 280px tap circle (green/800) with a gold ring (stroke ~12, track green/track) showing today's count / daily goal; count 72 bold white; "আজকের লক্ষ্য X" (16, on-dark-muted) under it.
- Hint line "বৃত্তে ট্যাপ করুন · আজ আরও X বার"; when goal met show a gold/500 banner "মাশাআল্লাহ! আজকের লক্ষ্য পূরণ হয়েছে" (16 bold green/900).
- Two stat boxes (green/800, radius 14): "মোট পড়া" done/target, "মেয়াদ" X দিন বাকি.

## 03 ক্যালেন্ডার
- Title "ক্যালেন্ডার" (26 bold). Filter chips (36px high, wrap): "সব ওজিফা" + one per wazifa; selected = green/900 bg white text; others white with border/strong.
- Month card (white, radius 18, padding 16): ‹ month year › (44 round buttons, bg color); weekday row শনি রবি সোম মঙ্গল বুধ বৃহঃ শুক্র (week starts Saturday); day cells 40px high, radius 12: complete = green/700 white text; partial = gold/200 gold/text; not read = white with border; future days plain; today has a 2px green/900 border. Legend: সম্পূর্ণ / আংশিক / পড়া হয়নি.
- "Complete" = every active wazifa met its daily goal that day; "partial" = something read but not all goals met.
- Two stat boxes: "এই মাসে সম্পূর্ণ" X / days-so-far দিন (green/900) and "টানা পড়ছেন" X দিন (current streak of complete days, white).

## 04 নামাজ
- Title "নামাজ". Summary card green/900: "আজ পড়েছেন" + "X / ৫ ওয়াক্ত" (22 bold) and 5 bars (gold/500 done, green/track not done).
- 5 prayer rows (white, radius 16, padding 10/12): 44px checkbox (checked green/700 with white tick; unchecked white with 2px checkbox/border) · name (18 bold) + status (13 muted: "আলহামদুলিল্লাহ, পড়া হয়েছে" / "এখনো পড়া হয়নি"; may also show the waqt time) · 44px round bell button (gold/100, gold/700 icon; dimmed when alarm is off) · chevron. Tapping the row (not the checkbox) opens the waqt detail.
- "এই সপ্তাহ" card: 7 circles (38px) with the count of prayers that day; 5 = green/700, less = gold/200, future = bg; today has a 2px green/900 border.

## 05 ওয়াক্ত বিস্তারিত (example: ফজর)
- Top: back + "ফজরের নামাজ" (22 bold).
- Hero green/900: "আজকের ওয়াক্ত শুরু" + time (26 bold) + "পড়া হয়েছে ✓" gold chip; line about when the waqt ends (Fajr: sunrise).
- "মোট X রাকাত — এই ক্রমে পড়ুন" then one card per part in order (number badge 1,2,…; big rakat count; type সুন্নত/ফরজ/ওয়াজিব/নফল; sub-label e.g. "মুয়াক্কাদা · আগে"). Two cards per row, wrap.
- Alarm card: bell + "অ্যালার্ম" + switch; options "ওয়াক্ত শুরুতে" / "১০ মিনিট পরে" / "শেষ হওয়ার ২০ মিনিট আগে"; "শব্দ" row.
- Big gold/500 button (56px): "ধাপে ধাপে নামাজ পড়ুন →".
- Row card "নামাজের পরের আমল" (opens later; can be a placeholder now).

## 06/07 ধাপে ধাপে নামাজ (step screen)
- Top: back + "ধাপে ধাপে নামাজ" / "ফজর · ফরজ ২ রাকাত".
- "ধাপ X / ১৬" + rakat label, 6px progress bar; a horizontal scrollable row of step chips (done = mint/100 with ✓, current = green/900, next = outlined).
- Step card (white, radius 20, padding 18): posture chip (mint/100, green/700 text, e.g. "দাঁড়িয়ে (কিয়াম)", "রুকু", "সিজদা", "বসা") + 44px round play button (green/900) top right; title (24 bold); Arabic box (gold/100, Amiri 24, RTL, line height 1.7); "উচ্চারণ" label + text (15, line height 1.5); "অর্থ" label + text; note box (bg color) with guidance.
- Optional "পরের ধাপ: …" preview row. Bottom: two 52px buttons "আগের ধাপ" (outlined) and "পরের ধাপ" (green/900).
