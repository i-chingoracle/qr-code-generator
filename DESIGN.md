# Design Brief

## Direction

Vivid Productivity — Bright, professional business QR generator with confident teal accent. Light mode default, full dark mode support. Card-based UI, tool-focused, zero decoration.

## Tone

Clean, modern, confident. No decoration. Maximum focus on tool interface (URL input, QR display, customization, saved codes library, admin oversight).

## Differentiation

Vivid teal accent (H:195, C:0.18) on primary CTAs signals clear interaction entry points. Card-based layout with shadow hierarchy (subtle vs. elevated). Ticker bar "Thots ▶" at footer for admin messaging. Strong typography hierarchy via Space Grotesk + DM Sans.

## Color Palette

| Token      | OKLCH           | Role                                  |
| ---------- | --------------- | ------------------------------------- |
| background | 0.99 0.005 260  | Light crisp white, primary surface    |
| foreground | 0.15 0.01 260   | Dark grey text, maximum readability   |
| card       | 1.0 0.0 0       | Pure white for QR code display cards  |
| primary    | 0.55 0.18 195   | Vivid cyan/teal for CTAs              |
| accent     | 0.55 0.18 195   | Matches primary for consistency       |
| muted      | 0.95 0.01 260   | Light grey for inactive states        |
| border     | 0.9 0.01 260    | Subtle grey dividers                  |

## Typography

- Display: Space Grotesk — confident, geometric, tech-forward; used for headings and hero text
- Body: DM Sans — clean, neutral, professional; used for UI labels, body copy, and form text
- Scale: hero `text-5xl font-bold tracking-tight`, h2 `text-3xl font-bold tracking-tight`, label `text-sm font-semibold uppercase`, body `text-base`

## Elevation & Depth

Shadow hierarchy: `shadow-subtle` (0 1px 3px) for cards and popovers; `shadow-elevated` (0 10px 15px) for modals and dropdowns; no shadows on inputs; borders (border-border) separate sections on flat backgrounds.

## Structural Zones

| Zone    | Background            | Border             | Notes                                                |
| ------- | -------------------- | ------------------ | ---------------------------------------------------- |
| Header  | bg-background         | border-b border-border | Logo, nav, dark-mode toggle, admin link (conditional) |
| Content | bg-background         | —                  | Main form/grid; pages: /, /my-qrs, /admin, /qr/:id  |
| Footer  | bg-muted/20           | border-t border-border | "Thots ▶" ticker; 150-char HTML-compatible messages  |

## Spacing & Rhythm

Spacious layout with consistent 6px border-radius on all interactive elements; section gaps 24–32px; micro-spacing (gap, padding) in 4px/8px/12px increments for consistent visual rhythm.

## Component Patterns

- Buttons: rounded-md bg-primary text-primary-foreground; hover:bg-primary/80
- Cards: rounded-md bg-card border border-border shadow-sm
- Inputs: rounded-md border border-input bg-background px-3 py-2; focus:ring-2 ring-primary
- Badges: rounded-full text-xs font-semibold bg-muted/30 text-foreground

## Motion

- Entrance: `fade-in` (opacity 0 → 1 over 200ms) on page load and card reveals
- Hover: `transition-smooth` (all properties, 300ms cubic-bezier(0.4, 0, 0.2, 1)); buttons shift opacity/color
- Ticker: `ticker-scroll` (marquee-style, 30s loop) for rotating admin messages
- Focus: `ring-2 ring-primary` on interactive elements; no bouncy animations

## Constraints

- Flat color surfaces; no gradients or atmospheric effects
- Shadow hierarchy only: `shadow-subtle` (cards) and `shadow-elevated` (modals); no shadows on inputs
- Vivid teal accent sparingly: primary buttons, focus rings, active states
- Dark mode: reduced brightness (background: 0.145 L), elevated cards (0.18 L), strong contrast (foreground: 0.95 L)
- WCAG AA+ contrast verified on all light/dark combinations

## Signature Detail

Vivid teal accent (OKLCH 0.55 0.18 195) on primary CTA draws immediate focus. Ticker bar "Thots ▶" at bottom (admin-managed, up to 5 messages, 150 chars each, HTML-compatible) adds communication channel. Dark mode maintains brand cohesion with adjusted contrast.

