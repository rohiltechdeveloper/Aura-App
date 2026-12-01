# Aura Clothing — Design System & Screen Specifications

Extracted from Google Stitch Project: **Aura Fashion Mobile App UI** (`projects/10513532713229667714`)  
Theme: **Editorial Velvet**  
Device Target: Android Mobile (390–393px width, scalable)

---

## 1. Brand Identity & Creative Direction

Aura Clothing embodies the timeless restraint, prestige, and tactility of an archival high-fashion maison translated into a native mobile application. The target demographic seeks curated designer pieces and couture-grade collections, demanding an interface that feels like handling heavy-stock art paper rather than navigating a commercial digital marketplace.

- **Atmosphere:** Serene, bespoke, curated, and literary. Heavy warm-ivory whitespace breathes around imagery, treating products as fine art gallery specimens.
- **Visual Stance:** Precision hairline framing (1px borders), expansive full-bleed editorial photography alternating with asymmetric, magazine-style offset grids.
- **Interactions:** Subtle decelerations and micro-transitions mimicking tactile silk, deliberate sheet overlays, and restrained interactive states.

---

## 2. Color Palette (Material You & Tailored Swatches)

| Token Name | Hex Code | Purpose & Application |
|---|---|---|
| **Primary** | `#B51F4B` | Pure berry red reserved for focal moments: primary checkout actions, active tab accents, curated highlight ribbons |
| **Secondary / Pressed** | `#8F173B` | Deep berry applied to pressed button states, top-tier promotional cards, deep contrast accents |
| **Tertiary / Tint** | `#F3E4E8` | Soft blush whisper for subtle tag fills, size selection fills, seasonal badges |
| **Canvas Neutral** | `#FAF5EF` | Warm ivory foundation establishing an editorial paper surface across the entire canvas |
| **Surface Bright / Lowest** | `#FFFFFF` | High-clarity white for modular cards, dynamic sheets, filter overlays, image containers |
| **Surface Container Low** | `#F8F3ED` | Slightly tinted warm ivory for secondary containers and look cards |
| **Surface Container** | `#F2EDE7` | Default container background for carousel cards and philosophy sections |
| **Surface Container High** | `#ECE7E2` | High-emphasis container tone |
| **Surface Container Highest**| `#E6E2DC` | Deepest surface neutral for dividers, inactive swatches |
| **Editorial Typography** | `#282326` | Off-black espresso for intense typographic hierarchy without pure `#000000` harshness |
| **Muted Typography** | `#81777B` | Mid-tone taupe slate for serial identifiers, specifications, secondary descriptions |
| **Hairline Borders** | `#E9DFE1` | Subtle border definition ensuring crisp partition without visual disruption |
| **Accent Green (Success)** | `#1B6B3E` | Verification badges and courier confirmation alerts |
| **Error / Urgent** | `#BA1A1A` | Stock alerts and validation errors |

---

## 3. Typography Hierarchy

The typographic hierarchy pairs the literary drama of **Playfair Display** (headlines and serif editorial statements) with the structural, geometric clarity of **Plus Jakarta Sans** (body, pricing, metadata, inputs).

| Style Token | Font Family | Size | Weight | Line Height | Tracking |
|---|---|---|---|---|---|
| `display-lg` | Playfair Display / Serif | 40px | 600 | 48px | -0.02em |
| `display-md` | Playfair Display / Serif | 32px | 600 | 40px | -0.01em |
| `headline-lg` | Playfair Display / Serif | 26px | 500 | 34px | -0.01em |
| `headline-sm` | Playfair Display / Serif | 20px | 500 | 28px | 0em |
| `price-lg` | Plus Jakarta Sans / Sans-Serif | 18px | 700 | 24px | -0.01em |
| `body-lg` | Plus Jakarta Sans / Sans-Serif | 16px | 400 | 24px | 0.01em |
| `body-md` | Plus Jakarta Sans / Sans-Serif | 14px | 400 | 20px | 0.01em |
| `label-lg` | Plus Jakarta Sans / Sans-Serif | 13px | 600 | 18px | 0.04em |
| `label-md` | Plus Jakarta Sans / Sans-Serif | 11px | 600 | 16px | 0.08em |

---

## 4. Spacing, Shapes & Elevation

- **8-Point Harmonic Spacing:**
  - `space-xs`: 4px
  - `space-sm`: 8px
  - `space-md`: 16px
  - `space-lg`: 24px
  - `space-xl`: 40px
  - `gutter-mobile`: 12px
  - `margin-mobile`: 16px
- **Corner Radii:**
  - `sm`: 4px
  - `md`: 8px (Buttons, inputs, filter chips)
  - `lg`: 12px – 16px (Product cards, hero banners, bottom sheets)
  - `full`: 9999px (Pills, badges, circular action buttons)
- **Elevation & Framing:**
  - Restrained shadows: `0 4px 16px rgba(40, 35, 38, 0.05)`
  - Crisply defined 1px hairlines: `#E9DFE1`
  - Floating actions: Subtle elevation with backdrop blur and `#FAF5EF` canvas consistency

---

## 5. Screen Inventory & Mapping

| Screen Name | Route Path | Stitch Reference ID | Status |
|---|---|---|---|
| **Splash Screen** | `/` | *Synthetic (Brand Logo & Intro)* | Completed |
| **Home Screen** | `/(customer)` | `769f05f862824e27933cb41789654d88` | Extracted & Implemented |
| **Categories (Explore)**| `/(customer)/categories` | *Stitch Section Extended* | Completed |
| **Product Listing** | `/(customer)/products` | `2678c0be26f147afb4e3787dfadcce99` | Extracted & Implemented |
| **Product Details** | `/(customer)/product/[id]`| `a0febd55a9d5434eac9c4c9833d3a8a8` | Extracted & Implemented |
| **Search Screen** | `/(customer)/search` | *Extended from Top Bar* | Completed |
| **Wishlist (Saved)** | `/(customer)/wishlist` | *Extended from Header Heart* | Completed |
| **Shopping Bag** | `/(customer)/cart` | `4ce01bce53634de6ad0913de216b1479` | Extracted & Implemented |
| **Checkout UI** | `/(customer)/checkout` | *Stitch Shopping Flow* | Completed |
| **Order Success** | `/(customer)/order-success`| *Stitch Shopping Flow* | Completed |
| **Order History** | `/(customer)/orders` | *Extended from Tab Bar* | Completed |
| **Profile Screen** | `/(customer)/profile` | *Extended from Tab Bar* | Completed |
| **Login Screen** | `/(auth)/login` | *Auth Entry* | Completed |
| **Register Screen** | `/(auth)/register` | *Auth Registration* | Completed |

---

## 6. Shared Reusable Component Blueprint

1. **BrandHeader:** Top bar with Aura logo, title, search icon, wishlist heart, and shopping bag badge counter.
2. **ProductCard:** 3:4 portrait card with high-resolution editorial fashion photo, badge ("New", "Bestseller", "Low Stock"), floating wishlist heart button, color dots, title, and price.
3. **CategoryTile:** Architectural card with image backdrop, muted overlay, and uppercase serif taxonomy label.
4. **PrimaryButton & SecondaryButton:** 48px height, 8px radius, `#B51F4B` Berry fill or hairline outline.
5. **ColorSwatch:** 40px circular color selector with checkmark indicator and label update.
6. **SizeSelector:** 48px height square/rect size buttons with active state highlighting.
7. **AccordionItem:** Expandable detail sections for Fabric, Fit, Care, and Shipping with toggle chevron.
8. **BottomNavBar:** Persistent 5-tab bar (Home, Explore, Saved, Orders, Profile) styled with `#FAF5EF` canvas, 1px top hairline, and `#B51F4B` berry indicator.
