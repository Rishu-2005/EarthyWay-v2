# EarthyWay Design System & Visual Specification

This document defines the visual styling and layout patterns for **EarthyWay** (EcoRideShare), our Java Servlet/JSP carpooling and ride-sharing platform. This design system is fetched from the Stitch project and is used as the single source of truth for all HTML/JSP interfaces and custom CSS styling.

---

## 1. Visual Tokens (Design Variables)

### Color Palette
We use a vibrant, harmonized eco-themed palette in both Light and Dark flavors. The default theme is **Light** with beautiful dark glass elements.

| Token Name | Hex Code / Value | Description |
| :--- | :--- | :--- |
| `--color-primary` | `#13ec37` | Core vibrant green for branding and active elements |
| `--color-primary-dark` | `#0fbd2c` | Darker green for hover states and readable text |
| `--color-primary-light`| `#8df9a0` | Soft green accent background |
| `--color-accent` | `#e6ffeb` | Soft green background for highlights and tags |
| `--color-bg-light` | `#f8fafc` | Main background for Light Mode |
| `--color-bg-dark` | `#122111` | Dark backdrop for headers or special sections |
| `--color-card-bg` | `#ffffff` | Background color for white cards |
| `--color-text-main` | `#0f172a` | Deep slate-900 for high-contrast body text |
| `--color-text-muted` | `#64748b` | Slate-500 for captions, secondary descriptions, labels |
| `--color-border` | `#e2e8f0` | Light border color for cards and forms |
| `--color-yellow` | `#eab308` | Star rating gold accent |

### Typography
- **Core Font Family:** `Inter`, `Plus Jakarta Sans`, sans-serif
- **Heading Styles:**
  - `h1`: 2rem (32px) / Bold / tracking-tight
  - `h2`: 1.5rem (24px) / Bold
  - `h3`: 1.25rem (20px) / Semi-Bold
  - `p / body`: 0.875rem (14px) or 1rem (16px) / Medium / Line-height: 1.5
- **Icons:** Material Symbols Outlined

### Shape & Shadows
- **Roundness:**
  - Standard cards: `2rem` (32px) for rounded-[2rem] modern cards
  - Buttons & Badges: `9999px` (full) or `12px` (rounded-xl)
  - Fields: `rounded-full` or `rounded-xl`
- **Shadows:**
  - Heavy soft shadow: `0 20px 25px -5px rgb(0 0 0 / 0.05), 0 8px 10px -6px rgb(0 0 0 / 0.05)`
  - Primary button shadow: `0 10px 15px -3px rgba(19, 236, 55, 0.3)`

---

## 2. Layout Framework

We use a modern fluid layout:
1. **Application Shell (Dashboard / Internal pages):** 
   - A sticky left sidebar (desktop) with the logo, navigation links, and CO2 Saved summary.
   - A scrollable main content panel with a high-end header, global actions, and beautiful status boards.
2. **Public Pages (Landing, Login, Register):**
   - Clean, centered multi-card structures.
   - Glassmorphic backdrops and prominent input elements with rounded shapes.

---

## 3. Screen Mockups & Exact Elements to Replicate

### Landing Page
- Full-width modern header with glass background.
- Big hero section with headline "Travel Greener, Spend Less" and instant Call to Actions (Sign Up / Log In).
- Dynamic carbon saving illustrations or clean representations.

### Login / Registration Page
- High-contrast, beautiful forms centered on a soft backdrop.
- Clean text fields with custom eco borders, labels positioned above input fields, and green action buttons.
- Role selectors (Driver vs. Passenger) styled as selectable pills.

### Dashboard (User & Driver Panel)
- Quick search bar containing **From**, **To**, and **Date** fields styled as a single horizontal capsule with pill-style segment splitters.
- Grid layout containing **Upcoming Rides** cards showing:
  - Driver details (photo, verified badge, rating, number of rides).
  - Source/Destination timeline nodes connected by a dashed line.
  - Price per seat prominently displayed.
  - Interactive "remaining seats" badges.
- Quick Stats board displaying cards for **Rides Taken**, **Total Spent**, and **Rating**.

### Publish & Search Ride Pages
- Simple workflows utilizing the same card aesthetics.
- Quick validations on form inputs.

### Ride Details & Booking
- Two-column split interface:
  - Left column: interactive clean mock-map showing Departure and Arrival markers.
  - Right column: rich detailed sidebar showing Driver Profile, schedule, vehicle info (e.g. Tesla Model 3 EV), price, and the "Book 1 Seat" primary booking button.
