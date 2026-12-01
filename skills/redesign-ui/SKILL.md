---
name: redesign-ui
description: Audits and fixes user-interface code so it does not break at any window size or aspect ratio, keeps text inside buttons and containers, enforces one spacing/type/color system, and replaces common AI-generated UI patterns with human-style code. Use whenever the user builds, edits, reviews, redesigns or debugs any UI (HTML/CSS, React, Vue, Svelte, Electron, Tauri, Tkinter, Qt) or mentions broken layout, overlapping panels, overflow, clipped or wrapped text, misaligned buttons, responsive problems, "looks AI-generated", or wants a cleaner, Apple-style or professional interface, even if they never say "audit".
---

# Redesign UI

Make UI code robust, consistent and human-looking. Fix root causes (the layout system), not individual symptoms.

## Ground rules

1. Read the code first. Identify the stack, the existing tokens/theme, and the screens involved. Reuse what exists before adding anything new.
2. The user's brief wins over this file. If they ask for a specific style, palette or font, follow it and apply the rest of these rules underneath it.
3. Never claim a fix works unless you rendered it or ran the checks in section 9. If you could not, say "not verified" in the report.
4. Prefer deleting over adding. Fewer elements, fewer borders, fewer colors, fewer animations.
5. Keep changes scoped: do not rewrite working logic while fixing layout.

## Workflow

1. **Detect**: stack (web, Electron/Tauri, Tkinter, Qt, other), entry points, global CSS/theme files, minimum window size.
2. **Audit**: run the checks in section 9 and scan for the AI tells in section 6. List findings as Blocker / Major / Minor.
   - Blocker: overlap, clipped or unreachable content, horizontal page scroll, text spilling out of buttons, broken at supported sizes.
   - Major: inconsistent spacing/type/radius, missing states, contrast failures, fixed sizes that will break.
   - Minor: polish, naming, copy.
3. **Tokens**: create or reuse one tokens file (section 1). Replace magic numbers with tokens.
4. **Fix in this order**: app shell and containers (section 2) -> text containment (3) -> components and states (4) -> color/contrast (5) -> AI tells (6) -> copy (10).
5. **Verify** with the size matrix (section 9). Re-run until Blockers and Majors are zero.
6. **Report** in the format at the end.

## 1. Tokens (defaults; keep the project's own if it has them)

```css
:root {
  /* spacing: use only these */
  --space-1: 4px;  --space-2: 8px;  --space-3: 12px; --space-4: 16px;
  --space-5: 24px; --space-6: 32px; --space-7: 48px; --space-8: 64px;

  /* type scale */
  --text-xs: 0.75rem;   /* 12 */
  --text-sm: 0.875rem;  /* 14 */
  --text-md: 1rem;      /* 16 */
  --text-lg: 1.25rem;   /* 20 */
  --text-xl: 1.75rem;   /* 28 */
  --leading-tight: 1.25; --leading-body: 1.5;
  --font: -apple-system, BlinkMacSystemFont, "SF Pro Text", "Segoe UI", Inter, system-ui, sans-serif;
  --font-mono: ui-monospace, "SF Mono", "JetBrains Mono", Menlo, Consolas, monospace;

  /* radius by role */
  --radius-control: 8px; --radius-card: 12px; --radius-modal: 16px; --radius-pill: 999px;

  /* z-index scale: never use values like 999 or 9999 */
  --z-sticky: 10; --z-dropdown: 20; --z-overlay: 30; --z-modal: 40; --z-toast: 50;

  /* motion */
  --dur-fast: 120ms; --dur-base: 200ms; --ease: cubic-bezier(0.2, 0, 0, 1);

  /* color roles (values are examples; set from the brief) */
  --bg: #ffffff; --surface: #f6f6f7; --border: rgba(0,0,0,0.10);
  --text: #1d1d1f; --text-muted: #6e6e73;
  --accent: #0a84ff; --accent-text: #ffffff;
  --danger: #d70015; --success: #1a7f37;
}
@media (prefers-color-scheme: dark) {
  :root { --bg: #1c1c1e; --surface: #2a2a2d; --border: rgba(255,255,255,0.12);
          --text: #f5f5f7; --text-muted: #a1a1a6; --accent: #0a84ff; }
}
```

Rules: every spacing, font-size, radius, color and z-index in component code must come from a token. Tokens use `rem` for type so OS/browser scaling works; borders may stay `px`.

## 2. Layout that survives any aspect ratio

- Root: `html, body { height: 100%; margin: 0 }`. Use `100dvh` (not `100vh`) for full-height shells. Add `box-sizing: border-box` globally.
- App shell is CSS grid or flex: `grid-template-columns: minmax(220px, 280px) minmax(0, 1fr)`. Exactly one region scrolls per axis; each scroll region owns its `overflow: auto`. The body never scrolls sideways.
- **Flex/grid children that contain text or scroll areas need `min-width: 0` (and `min-height: 0` in column layouts).** This one rule fixes most overflow bugs.
- Never put a fixed `width` or `height` on a container that holds text or dynamic content. Use `min-*`, `max-*`, `clamp()`, `fr`, `%`.
- Use `position: absolute` only for badges, tooltips, popovers and overlays, always inside a `position: relative` parent. Never use it to lay out a screen.
- Do not stack screens on top of each other. One primary view at a time, plus at most one secondary pane (inspector, sheet or drawer). Merge duplicate screens that show the same data.
- Content width: readable text max `70ch`; page content max about `1200px`, centered, so ultra-wide monitors do not stretch it.
- Short screens (height <= 600px): header and input bars stay visible, the middle region scrolls, nothing sits behind a fixed bar. Add `scroll-padding` for sticky headers.
- Narrow windows: collapse sidebar below about 900px (icon rail or drawer), stack two-column forms below about 700px, and never let toolbars wrap into overlapping rows. Let them scroll horizontally or move extras into a "more" menu.
- Media: `max-width: 100%; height: auto`, use `aspect-ratio` + `object-fit` for fixed-ratio boxes. No images with hard-coded pixel sizes.
- Responsive tools in order of preference: intrinsic sizing (`minmax`, `auto-fit`) -> container queries (`@container`) -> media queries. Do not add a media query for something intrinsic sizing can handle.
- Desktop apps: set a real minimum window size (for example 800x560), design down to exactly that size, and test it.
- Support OS scaling 125%/150% and browser zoom 200% without horizontal scroll or clipped controls.
- Chat/IDE-style shells: header (auto) / message list (1fr, scrolls) / input (auto, pinned). Only auto-scroll the list when the user is already near the bottom. Textareas grow to a max height, then scroll.

## 3. Text containment (text stays inside its border)

**Buttons and controls**
- Height comes from `min-height` + vertical padding, never a fixed `height` on a control with text.
- Default single-line control: `white-space: nowrap; overflow: hidden; text-overflow: ellipsis; max-width: 100%; min-width: 0`, and put the full text in `title`/`aria-label`.
- If the label may need two lines, allow it: `white-space: normal; line-height: var(--leading-tight); text-align: center`, padding-block at least `--space-2`.
- Icon + label: `display: inline-flex; align-items: center; gap: var(--space-2)`; icon `flex: none`; label `min-width: 0` with ellipsis.
- Labels are 1 to 3 words, sentence case, at most about 24 characters. If a label is longer, shorten the copy, do not shrink the font.
- Give buttons a sensible `min-width` (for example 72px) so short labels do not look squashed, and `padding-inline` of at least `--space-4`.
- Loading state keeps the same width (spinner replaces icon, or reserve the width) so the layout does not jump.

**Everything else**
- Long unbroken strings (paths, URLs, model names, hashes): `overflow-wrap: anywhere`. Code blocks: `overflow-x: auto`, never wrapped into the layout.
- Previews/cards may clamp (`-webkit-line-clamp` + `line-clamp`). Never clamp errors, warnings or the user's own messages.
- Tabs, chips and breadcrumbs: `nowrap`, scroll horizontally inside their own container (optionally `scroll-snap`), or truncate with ellipsis. They must not wrap into the content below.
- Table cells: `table-layout: fixed` with ellipsis on identifying columns, or allow wrapping on text columns. Wrap tables in `overflow-x: auto`.
- Tooltips, toasts, menus: `max-width: min(360px, calc(100vw - 32px))`, wrapping text, positioned so they cannot leave the viewport.
- Never fix overflow by shrinking font below 12px (0.75rem), by `transform: scale`, or by `overflow: hidden` on a parent that hides real content. Fix the layout.
- Stress-test every screen with: a 60-character word with no spaces, a string 2x longer than the design copy, a very long file path, an empty string, a number like 1,000,000, and a non-Latin string.

## 4. Components

| Element | Rule |
|---|---|
| Button height | sm 32px, md 36px, lg 44px (use 44px minimum on touch). Hit area at least 32x32 on desktop |
| Button hierarchy | One primary per view. Secondary = tinted or outlined. Tertiary = text only |
| Input / select | 36 to 40px high, label above or beside (never placeholder-only), error text below |
| Radius | control 8, card 12, modal 16. Pill only for chips and switches |
| States | Every interactive element has default, hover, active, focus-visible, disabled (and loading if async) |
| Focus | `:focus-visible { outline: 2px solid var(--accent); outline-offset: 2px }`. Never `outline: none` without a replacement |
| Disabled | reduced opacity + `cursor: not-allowed` + real `disabled`/`aria-disabled` |
| Icons | One set, one stroke weight, sizes 16 or 20px, `currentColor` |
| Modal | `width: min(560px, calc(100vw - 32px)); max-height: 85dvh`; header and footer fixed, body scrolls; Esc closes; focus trapped |
| Menus/popovers | Flip or shift when they would leave the viewport |
| Empty state | One sentence saying what to do next plus one button |
| Error state | What failed and how to fix it, near the thing that failed |
| Lists | Prefer rows with dividers or spacing over a card per item |

Use semantic elements: `<button>` for actions, `<a>` for navigation, `<nav>`, `<main>`, `<header>`, `<label>`. Never `<div onclick>`.

## 5. Color and contrast

- Text contrast at least 4.5:1 (3:1 for large text 18px+ and for icons/borders that carry meaning). Check muted text and disabled-looking text too.
- One accent color. Everything else is neutral. Danger/success colors only for status, and status is never color alone (add an icon or text).
- Do not put text over images or gradients without a solid scrim. Do not use pure black borders; use alpha-based neutrals.
- Dark and light themes share the same token names. Check both.
- Do not use more than 3 surface levels (bg, surface, raised).

## 6. AI tells: detect and replace

Scan for these. If found, replace with the human alternative unless the user's brief asks for the pattern.

| AI tell | Replace with |
|---|---|
| Purple/indigo-to-blue gradients on hero, buttons or backgrounds | Solid surfaces and one flat accent |
| Gradient-filled heading text (`bg-clip-text`) | Solid `--text`, hierarchy by size and weight |
| Glow shadows, neon borders, glassmorphism on every panel | Flat surfaces; blur only on one layer such as toolbar or sheet |
| Every item in an identical rounded card with the same soft shadow | Rows, lists and tables; cards only for distinct objects; radius by role |
| Border + shadow + background fill on the same element | Choose one separator: border, shadow or fill |
| Emoji as icons or bullets (rocket, sparkles, chart) | One icon set, or no icon |
| Sparkle/robot icons for "AI" features | A plain verb label ("Ask", "Generate") |
| ALL-CAPS tracked eyebrow label above each heading | Delete it; the heading is enough |
| `rounded-2xl` / `rounded-full` / 24px+ radius everywhere | 8 / 12 / 16 by role |
| Everything centered, including paragraphs | Left-align text; center only single short items |
| Fade-up on every section, hover-scale on every card, pulsing dots, bouncing arrows | No ambient motion. Short (120 to 200ms) transitions that respond to user actions. Respect `prefers-reduced-motion` |
| `transition: all` | List the exact properties |
| Three big-number stat tiles with no real data | Remove, or show real data |
| Fake testimonials, avatars, logos, "John Doe", "Acme", lorem ipsum | Real content or an honest empty state |
| Marketing copy: "seamless", "powerful", "supercharge", "unleash", "elevate", "next-gen" | Plain task language |
| Spaced em-dash labels ("Fast — Reliable"), middle-dot strings ("A · B · C"), trailing "->" on every button | Plain labels, no decoration |
| Default Tailwind palette untouched (indigo-500 on slate-900) with `shadow-lg` everywhere | Tokens chosen for the product |
| Sidebar of 8+ icon-only items, tooltips and info icons everywhere | Labeled items, 5 or fewer top-level destinations |
| Badges ("New", "Beta", "Pro") on many items | Keep at most one, only if true |
| "Submit", "Click here", "Something went wrong" | "Save changes", a specific verb, a specific error and fix |

**Code-level AI tells and their human fixes**

- `!important` chains, inline `style=""` for static values, 4+ nested wrapper divs with names like `container-wrapper-inner` -> remove wrappers, use semantic elements and one clear class per component.
- Magic numbers (`margin-left: 13px`, `top: 47px`) -> tokens or layout properties (`gap`, `padding`, `grid`).
- Duplicated near-identical CSS blocks -> one shared class or component.
- `z-index: 9999` -> token scale.
- Comments that narrate the obvious (`/* Header section */`) -> delete; comment only the why.
- One 600-line component or stylesheet -> split by component; one responsibility each.
- Consistent naming: pick one convention (BEM, CSS modules or utility classes) and keep it.

## 7. Apple-style direction (apply when asked for Apple / minimal / premium)

- Generous whitespace, few borders. Separate with space, 1px hairlines at about 8 to 12% opacity, or very soft shadows.
- System font stack (section 1), a clear large title, medium-weight headings, secondary text in `--text-muted`.
- Translucent blur only for toolbar or sheets. Everything else opaque.
- Primary flow on one screen; advanced options behind one click (sheet, inspector or popover), not a second competing screen.
- Segmented controls and simple toggles instead of many tabs. Thin, quiet icons. One accent color.
- 200ms ease-out transitions on user actions only. No springs or bounces.

## 8. Non-web stacks

- **Electron / Tauri**: treat the window as a browser; set `minWidth/minHeight`; keep drag regions (`-webkit-app-region: drag`) off interactive elements; test at 125% and 150% scaling.
- **Tkinter / CustomTkinter**: use `grid` with `columnconfigure/rowconfigure(weight=1)` and `sticky`, or `pack(fill, expand)`. Do not use `place()` for layout. Set `minsize`. Use `wraplength` on labels, bind `<Configure>` to update it. Enable DPI awareness on Windows. Truncate long text manually with ellipsis.
- **PyQt / PySide / Qt**: use layouts only (`QHBoxLayout`, `QVBoxLayout`, `QGridLayout`), size policies and stretch factors, never absolute geometry. Use `setMinimumSize`, elide long text (`QFontMetrics.elidedText`), and style through one stylesheet with shared values.
- Apply the same rules: tokens, one scroll region per axis, text containment, one primary view.

## 9. Verification

**Size matrix (test all that apply; always include the app's minimum size)**

| Size | Ratio / purpose |
|---|---|
| 800x600 | 4:3, minimum window |
| 1024x768 | 4:3 |
| 1280x720 | 16:9 laptop |
| 1440x900 | 16:10 |
| 1920x1080 | 16:9 desktop |
| 2560x1080 | 21:9 ultra-wide |
| 1920x1080 at 150% zoom | scaled displays |
| 390x844 | portrait phone (web only) |

At each size: no horizontal page scroll, no overlap, no clipped text, primary action visible, sticky bars not covering content.

**Grep checks (static, quick)**

```bash
grep -rnE "!important" src | head
grep -rnE "z-index:\s*[0-9]{3,}" src
grep -rnE "100vh" src
grep -rnE "outline:\s*(none|0)" src
grep -rnE "transition:\s*all" src
grep -rnE "(linear|radial)-gradient|bg-clip-text|text-fill-color" src
grep -rnE "font-size:\s*([0-9]|1[01])px" src
grep -rnE "(^|[^-])(width|height):\s*[0-9]{3,}px" src
grep -rnE "position:\s*absolute" src
```
Review every hit; not all are bugs, but each needs a reason.

**Render check (web/Electron, needs `npm i -D playwright`)**

```js
// ui-check.mjs   usage: node ui-check.mjs http://localhost:3000
import { chromium } from 'playwright';
const url = process.argv[2] || 'http://localhost:3000';
const sizes = [[800,600],[1024,768],[1280,720],[1440,900],[1920,1080],[2560,1080],[390,844]];
const browser = await chromium.launch();
for (const [w, h] of sizes) {
  const page = await browser.newPage({ viewport: { width: w, height: h } });
  await page.goto(url, { waitUntil: 'networkidle' });
  const issues = await page.evaluate(() => {
    const out = [];
    const vw = document.documentElement.clientWidth;
    const name = el => el.tagName.toLowerCase() + (el.id ? '#' + el.id : '') +
      (typeof el.className === 'string' && el.className.trim() ? '.' + el.className.trim().split(/\s+/).join('.') : '');
    if (document.documentElement.scrollWidth > vw + 1) out.push('page scrolls horizontally');
    for (const el of document.querySelectorAll('body *')) {
      const cs = getComputedStyle(el);
      if (cs.display === 'none' || cs.visibility === 'hidden') continue;
      const r = el.getBoundingClientRect();
      if (!r.width || !r.height) continue;
      const hidden = ['hidden', 'clip'].includes(cs.overflowX) || ['hidden', 'clip'].includes(cs.overflowY);
      const ellipsis = cs.textOverflow === 'ellipsis';
      if (hidden && !ellipsis && (el.scrollWidth > el.clientWidth + 1 || el.scrollHeight > el.clientHeight + 1))
        out.push('content silently clipped: ' + name(el));
      if (el.matches('button,[role=button]') && el.scrollWidth > el.clientWidth + 1 && !ellipsis)
        out.push('text overflows button: ' + name(el));
      if (r.right > vw + 1 && cs.position !== 'fixed') out.push('extends past right edge: ' + name(el));
      if (el.matches('button,[role=button],input,select') && (r.height < 32 || r.width < 32))
        out.push('target under 32px: ' + name(el));
      const kids = [...el.children].filter(k => {
        const s = getComputedStyle(k);
        return s.display !== 'none' && ['static', 'relative', 'sticky'].includes(s.position) && k.getBoundingClientRect().width > 0;
      });
      for (let i = 0; i < kids.length; i++) for (let j = i + 1; j < kids.length; j++) {
        const a = kids[i].getBoundingClientRect(), b = kids[j].getBoundingClientRect();
        if (Math.min(a.right, b.right) - Math.max(a.left, b.left) > 2 &&
            Math.min(a.bottom, b.bottom) - Math.max(a.top, b.top) > 2)
          out.push('siblings overlap: ' + name(kids[i]) + ' / ' + name(kids[j]));
      }
    }
    return [...new Set(out)];
  });
  console.log(`${w}x${h}:`, issues.length ? issues : 'ok');
  await page.screenshot({ path: `ui-${w}x${h}.png` });
  await page.close();
}
await browser.close();
```

Look at the screenshots too: the script cannot judge spacing, hierarchy or contrast. For Tkinter/Qt, run the app at the minimum size and a large size and inspect screenshots manually.

If you cannot run or render anything, do a static review against sections 2 to 6 and mark the result "not verified visually".

## 10. Copy inside the UI

- Sentence case. Plain verbs. Say what happens: "Save changes", "Delete chat", "Download model".
- Same action, same name everywhere (button "Publish" -> toast "Published").
- Errors: what happened + how to fix, without apologizing or joking.
- Empty states: one sentence + one action.
- No filler adjectives, no exclamation marks, no emoji.

## Report format

End every run with a short report:

```
Redesign UI report
Found:   <n> blockers, <n> major, <n> minor
Fixed:   <root causes fixed, with file names>
Replaced AI patterns: <list>
Verified: <sizes tested and how> / NOT verified: <what was not tested>
Open:    <anything needing the user's decision>
```
