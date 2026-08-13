# Food Delivery Platform — Design System (DESIGN.md)

> Zomato-style design system for a multi-app food delivery platform.
> Use this file with Google Stitch / Antigravity to keep Customer App,
> Restaurant App, Delivery Partner App, and Admin Panel visually consistent.

---

## 1. Brand Personality
- **Tone:** Bold, energetic, appetite-driven, trustworthy
- **Feel:** Clean cards, generous imagery, rounded shapes, quick scanability
- **Primary use case:** Fast browsing → fast decision → fast checkout

---

## 2. Color Palette

| Token | Hex | Usage |
|---|---|---|
| `primary` | `#E23744` | Main CTA buttons, active states, brand accent |
| `primary-dark` | `#C81E2A` | Button pressed/hover state |
| `secondary` | `#FC8019` | Secondary highlights, offers, badges |
| `success` | `#2E7D32` | Order confirmed, delivered, ratings ≥ 4 |
| `warning` | `#F5A623` | Delayed order, low rating alerts |
| `error` | `#D32F2F` | Cancelled order, form errors |
| `background` | `#FFFFFF` | App base background |
| `surface` | `#F8F8F8` | Cards, list rows |
| `border` | `#E5E5E5` | Dividers, card outlines |
| `text-primary` | `#1C1C1C` | Headings, main text |
| `text-secondary` | `#6E6E6E` | Subtext, metadata (time, distance) |
| `text-muted` | `#9E9E9E` | Disabled/placeholder text |

**Dark mode:** background `#121212`, surface `#1E1E1E`, text-primary `#F5F5F5`, keep primary/secondary colors unchanged.

---

## 3. Typography

- **Font family:** `Inter` / `Roboto` (fallback: system sans-serif)
- **Scale:**
  | Style | Size | Weight | Usage |
  |---|---|---|---|
  | H1 | 24px | 700 | Screen titles |
  | H2 | 20px | 600 | Section headers |
  | H3 | 16px | 600 | Card titles (restaurant/dish name) |
  | Body | 14px | 400 | Descriptions, list items |
  | Caption | 12px | 400 | Metadata (ETA, distance, tags) |
  | Button | 14px | 600 | CTA labels, uppercase optional |

---

## 4. Spacing & Layout

- **Base unit:** 4px grid (4, 8, 12, 16, 24, 32)
- **Screen padding:** 16px horizontal
- **Card padding:** 12px
- **Section gap:** 24px
- **Card border-radius:** 12px
- **Button border-radius:** 8px (pill for tags/filters: 999px)
- **Image aspect ratio (restaurant/dish cards):** 16:9

---

## 5. Core Components

### Buttons
- Primary: filled `primary`, white text, 48px height, radius 8px
- Secondary: outlined `primary`, transparent bg
- Disabled: `text-muted` bg, `text-muted` text

### Cards
- Restaurant Card: image top, name (H3), cuisine tags (caption), rating badge (green pill, star icon), delivery time + distance (caption, secondary text)
- Dish Card: image left/top, name + price (H3), veg/non-veg dot indicator (green/red square), add button (+ circular)

### Rating Badge
- Rounded rect, `success` background, white bold text, small star icon, e.g. `4.3 ★`

### Search Bar
- Rounded (radius 24px), `surface` background, left search icon, placeholder in `text-muted`

### Bottom Navigation (Customer/Delivery apps)
- 4–5 icons max, active icon in `primary`, inactive in `text-muted`, label below icon (caption size)

### Status Chips (Order tracking)
- Placed → Preparing → Out for delivery → Delivered
- Active step: `primary` filled dot + connecting line
- Completed steps: `success` filled
- Pending steps: `border` gray outline

---

## 6. Iconography
- Style: Outline icons, 24x24px, 2px stroke
- Icon set suggestion: Lucide / Feather Icons
- Key icons: search, location-pin, cart, clock (delivery time), star (rating), bike (delivery), receipt (order), filter, chat, phone

---

## 7. App-Specific Notes

### Customer App
- Home: search bar → banner carousel → category chips → restaurant list
- Emphasis on imagery, offers/discount badges (`secondary` color)

### Restaurant App
- Emphasis on data density: order queue, toggle switches (accept/reject), analytics cards
- Use `warning`/`error` colors prominently for pending/urgent orders

### Delivery Partner App
- Map-first layout, large CTA buttons (accept/reject order — thumb-reachable zone)
- High contrast for outdoor visibility (larger text, bolder colors)

### Admin Panel
- Data tables, sidebar navigation, dashboard cards with KPIs
- More neutral palette (grays + primary as accent only), desktop-first grid layout

---

## 8. Motion
- Standard transition: 200ms ease-in-out
- Card tap: subtle scale-down (0.98) on press
- Screen transitions: slide (mobile), fade (admin panel/web)

---

## 9. Accessibility
- Minimum contrast ratio 4.5:1 for text
- Tap targets minimum 44x44px
- Never rely on color alone (pair veg/non-veg indicators with shape, not just color)

---

*Import this file into Stitch as your design system reference before generating screens, so all 4 apps stay visually consistent.*
