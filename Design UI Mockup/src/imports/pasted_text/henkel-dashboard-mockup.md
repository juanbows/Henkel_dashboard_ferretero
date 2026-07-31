Design a UI mockup for an internal Henkel dashboard (hardware/hardware-store
channel) that tracks commercial visits, route coverage, and sales over real
points of sale (hardware stores, building-materials depots, stationery shops,
glass shops, etc.) in Bogotá.

GENERAL RULE: DO NOT FILL GAPS WITH PLAUSIBLE-LOOKING SAMPLE DATA
Where real data doesn't exist yet or can't be calculated, represent it as an
empty state / "N/A" / a visually distinct placeholder — never invent a number
that looks real. This applies in particular to: monthly quota/target (no quota
value exists in the data at all yet) and sales broken down by individual point
of sale (see below for why). The rest of the mockup can use reasonable sample
data for coverage, visits, and alerts, because that data genuinely exists and
has been cross-checked.

DATA SCOPE (deliberately narrow — do not design beyond this)
This dashboard shows ONLY the CENTRO division, and within it, ONLY the 5 routes
currently active this July: ESF-D-007, 008, 009, 010, and 011 — 1,676 points
of sale total, all in Bogotá. Do NOT design a region/division selector or think
about national scale. The "route" filter should be a picker among exactly
those 5 options, not an open field. There are 1.5 years of real visit history
for these 5 routes.

Coordinate coverage is already resolved at 99.88% (1,674 of 1,676 PDV have a
real, verified location); only 2 points are still pending geocoding. Design
the "no coordinate" handling as a rare, well-contained case (e.g. a PDV listed
in a side panel "not yet located," not an elaborate treatment on the map
itself) — it is not the product's central problem.

SCOPE FOR THIS PHASE (users)
For now this dashboard is administrative/managerial use ONLY — it does not yet
include a field view for the sales rep. The sales rep exists as a data entity
(routes, assignments, visits they execute) but not as a user of this UI; that
field view is planned for a future phase.
- Manager: executive aggregate view of the 5 routes, quota compliance.
- Supervisor: their zone/reps in charge, within the 5 routes.
- Admin: full control, including resolving dirty/duplicate data.
All three work on desktop, in an office — do not design for mobile in this phase.

SCREENS TO DESIGN (all desktop, all scoped to the 5 CENTRO routes)
1. Map as the protagonist, built with MapLibre GL JS, centered on Bogotá: point
   clustering, color-coded by last-visit status or coverage level, a layer for
   the 5 active routes.
2. Coverage: visit compliance with drill-down Zone > Route (one of the 5) > PDV.
3. Sales: managed sales ("gestionado") by brand/category, at the ROUTE/ZONE
   level — not by individual point of sale. The real sell-out data has no
   point-of-sale ID today (only a route code), so do not design a per-PDV sales
   breakdown on the map; design it aggregated by route instead. The "vs.
   monthly quota" comparison must render as an empty state / "N/A — quota not
   available," because that column is empty in 100% of real records today; do
   not invent a quota figure.
4. Actionable alerts — the most important screen in this phase: no visit,
   low compliance, possible duplicate, outlier point, with clear severity.
5. Rep/route ranking within the 5 routes.
Persistent global filters across all screens: date range, route (the 5),
channel/sub-channel, brand.

BRAND SYSTEM (Henkel, researched from its official Brand Hub — use as-is)
Colors:
- Henkel Red #E1000F — brand anchor, primary CTA, HIGH-severity alerts. Do not
  use it as a background for large blocks of text; use it as an accent,
  border, icon, or button background with white text on top.
- White #FFFFFF and Light Grey #F9F9F9 — primary and surface backgrounds.
- Dark Gray #3B3B3B — all body text and table text.
- Deep Green #175641 — positive state / good coverage / effective visit.
- Bright Orange #FBA700 — MEDIUM-severity alert. Use only as a chip/icon
  background, never as text color.
- Bright Aqua #005FBE — informational elements, links, active filters.
- Warm Grey #DED7D6 and Sage Green #BFCFBE — section backgrounds only, never text.
- Map and charts: tints/shades of Warm Grey / Sage Green / Soft Blue — the
  palette Henkel explicitly reserves for data diagrams.
Do not mix colors outside this selection, and do not permanently assign a
fixed color to a specific department or KPI.

Typography (two-tier system):
- Base (body copy, tables, forms, menus): a system sans like Segoe UI
  (fallback: -apple-system, "Segoe UI", Roboto, Arial).
- Brand (dashboard title, large KPI numbers): styled like "Henkel GT Flexa,
  reduced/informative variant" — geometric, modern. If your tool doesn't have
  that exact font, use a similar geometric sans (e.g. Inter) as a placeholder.
Light mode only (that's all Henkel's brand currently specifies). If you explore
an additional dark mode, label it "unofficial proposal, pending brand
governance approval," and don't simply invert the pure red — use a less
saturated variant over a near-black gray (#1A1A1A), not pure black.

WHAT MAKES THIS DESIGN GENUINELY INNOVATIVE (grounded in the real problem, not decorative)
- The Bogotá map occupies most of the screen in the coverage view; KPIs float
  over it as glass cards in white/light grey, not pushed into a corner.
- A time scrubber that replays coverage evolution over the 1.5 years of real
  history for these 5 routes, not just a snapshot of the current month.
- Automatic anomaly narration in natural language next to the numbers ("Route
  ESF-D-009 hasn't been visited in over 15 days"), grounded in real detected
  patterns, not filler copy.
- An honest, consistent visual treatment for "we don't have this yet" (monthly
  quota, per-point sales, 2 unlocated PDV) that reads as intentional design,
  not a bug — part of the design challenge is making incompleteness look good.
- Clear hierarchy for three roles with different levels of detail, without
  building three separate apps.

DELIVERABLE
Desktop mockups of: (a) map/coverage view, (b) sales view (including its empty
states for monthly quota and per-point sales), (c) alerts view. Include a
general empty state and an active-alert state. Base component system: KPI card
(with its "N/A" variant), PDV status chip, alert row.