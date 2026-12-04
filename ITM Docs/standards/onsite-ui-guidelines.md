# OnSite Application — Visual & UI Guidelines

> **Status (4 Dec 2026):** this is the May 2026 guide. Its sizing specs (buttons,
> tables, title bar) still apply. Its orange, green and font choices were replaced
> by the Onsite brand standard of 10 Sep 2026, which lives in the Onsite Live repo at
> `Web/fuse-angular/Agents.Frontend.md`. Where they disagree, the brand standard wins.
> The rendered companion page is [onsite-visual-guidelines.html](onsite-visual-guidelines.html)
> (note: it uses red `#D32F2F`; this document uses `#D20303`).

> Consolidated from 5 page snapshots of the OnSite Visual Guidelines site
> (Overview, Color Palette, UI Components, Page Layouts). The Typography tab
> was not fully captured in the source snapshots — only the values referenced
> on the Overview page are included below. Where a value is uncertain or
> missing, it is explicitly flagged as `[NOT IN SOURCE]`.
>
> This document is structured for ingestion by an AI coding/design agent:
> stable headings, explicit specs, design tokens at the top, and prescriptive
> ("must use") wording preserved from the original.

---

## 1. Overview

This document provides comprehensive visual guidelines for the **OnSite**
application, ensuring consistency across all interfaces. It covers:

- Color palette
- Typography
- UI components (buttons, forms, tables, title bars, status indicators)
- Page layouts (List View, Detail View, Slide-out Panel)

### Logo

- The OnSite logo is paired with the company name.
- **The OnSite logo must always be displayed in white when placed on the
  primary blue background.**

---

## 2. Design Tokens (Quick Reference)

Use these as the single source of truth. Every other section in this
document derives from them.

### 2.1 Color tokens

| Token              | Role                        | HEX       | RGB             |
| ------------------ | --------------------------- | --------- | --------------- |
| `color.primary`    | Primary Blue                | `#002D62` | `0, 45, 98`     |
| `color.accent`     | Orange                      | `#F05A22` | `240, 90, 34`   |
| `color.neutral`    | Grey (text / neutral UI)    | `#414141` | `65, 65, 65`    |
| `color.warning`    | Light Orange                | `#EAA300` | `234, 163, 0`   |
| `color.success`    | Green                       | `#12AE00` | `18, 174, 0`    |
| `color.info`       | Light Blue                  | `#9CC8EB` | `157, 201, 235` |
| `color.danger`    | Red (Reject / errors)       | `#D20303` | `210, 3, 3`     |

> Note: Red is not listed in the Color Palette section of the source but is
> introduced in the Buttons and Status Indicators sections. It is included
> here because it is required by the spec for Reject buttons and Rejected
> status badges.

### 2.2 Typography tokens

| Token              | Value          | Notes                                              |
| ------------------ | -------------- | -------------------------------------------------- |
| `font.family`      | Inter          | Sans-serif. Used app-wide.                         |
| `font.size.heading`| 24px           | From Overview tab.                                 |
| `font.size.body`   | 14px           | From Overview tab.                                 |
| `font.weight.bold` | Bold           | Used for table headers (see §4.3).                 |

> The Typography tab itself was not captured in the source snapshots, so
> additional weights, line-heights, and hierarchy levels are `[NOT IN SOURCE]`.

### 2.3 Spacing & sizing tokens

| Token                  | Value       | Source spec                  |
| ---------------------- | ----------- | ---------------------------- |
| `button.size`          | 100 × 32 px | Action buttons               |
| `button.padding`       | 6px 12px    | Action buttons               |
| `table.row.height`     | 34 px       | Data table column row        |
| `table.cell.padding`   | 7 px        | Data table cells             |
| `titlebar.height`      | 41 px       | Title bar (all layouts)      |
| `titlebar.padding`     | 2px 20px 0px 0px | Title bar                |

---

## 3. Color Palette

### 3.1 Primary colors

| Name | HEX | RGB |
| ---- | --- | --- |
| Blue   | `#002D62` | `0, 45, 98`   |
| Orange | `#F05A22` | `240, 90, 34` |
| Grey   | `#414141` | `65, 65, 65`  |

### 3.2 Secondary colors

| Name         | HEX       | RGB             |
| ------------ | --------- | --------------- |
| Light Orange | `#EAA300` | `234, 163, 0`   |
| Green        | `#12AE00` | `18, 174, 0`    |
| Light Blue   | `#9CC8EB` | `157, 201, 235` |

### 3.3 Color usage rules

**Primary Blue (`#002D62`)**
- Main navigation background
- Header backgrounds
- Primary buttons
- Table headers

**Orange (`#F05A22`)**
- Accent elements
- Secondary buttons
- Highlight indicators

**Grey (`#414141`)**
- Text color
- Neutral UI elements
- Borders and dividers
- Cancel buttons

**Light Orange (`#EAA300`)** — Hover states, notifications
**Green (`#12AE00`)** — Success states, approved indicators
**Light Blue (`#9CC8EB`)** — Information states, selection indicators

---

## 4. UI Components

### 4.1 Buttons

#### Action Buttons — specifications

- **Size:** 100px × 32px
- **Padding:** 6px 12px

#### Action Buttons — color rules (prescriptive)

| Button       | Required color | HEX       | RGB             |
| ------------ | -------------- | --------- | --------------- |
| Approve      | Green          | `#12AE00` | `18, 174, 0`    |
| Submit       | Blue           | `#002D62` | `0, 45, 98`     |
| Reject       | Red            | `#D20303` | `210, 3, 3`     |
| Cancel       | Grey           | `#414141` | `65, 65, 65`    |
| OK           | Blue           | `#002D62` | `0, 45, 98`     |
| Request Info | Light Orange   | `#EAA300` | `234, 163, 0`   |

Wording in the spec is **"must use"** — these mappings are not suggestions.

#### Icon Buttons

- Search icon button is provided.
- Other icon-button variants: `[NOT IN SOURCE]`.

### 4.2 Form Elements

**Text Inputs**
- Standard Input
- Search Input

**Checkboxes**
- Pattern: checkbox followed by an "Option Label".

> Detailed dimensions, border, focus, and disabled-state specs for form
> elements are `[NOT IN SOURCE]`.

### 4.3 Tables

#### Data Table — specifications

- **Column row height:** 34px
- **Cell padding:** 7px
- **Table headers must use Blue (`#002D62`) with Inter Bold font.**

#### Example columns

`ID`, `Date & Time`, `Type`, `Status`

#### Example rows

| ID  | Date & Time         | Type           | Status   |
| --- | ------------------- | -------------- | -------- |
| 001 | 01/05/2023 09:30 AM | Request Type 1 | Approved |
| 002 | 02/05/2023 10:15 AM | Request Type 2 | Rejected |
| 003 | 03/05/2023 11:45 AM | Request Type 1 | Pending  |

### 4.4 Title Bar

- **Height:** 41px
- **Padding:** 2px 20px 0px 0px
- Contains: Application Title, Menu, Help
- Content area sits directly below the title bar.

### 4.5 Status Indicators (Status Badges)

| Status   | Required color | HEX       | RGB             |
| -------- | -------------- | --------- | --------------- |
| Approved | Green          | `#12AE00` | `18, 174, 0`    |
| Rejected | Red            | `#D20303` | `210, 3, 3`     |
| Pending  | Light Orange   | `#EAA300` | `234, 163, 0`   |
| Inactive | Grey           | `#414141` | `65, 65, 65`    |

Wording in the spec is **"must use"**.

---

## 5. Page Layouts

### 5.1 List View Layout

**Top bar (title bar, 41px height):**
- Logo + Company Name (left)
- Action Center, Reset All, Refresh, Close (right-side actions)

**Left navigation menu:**
- Menu Item 1
- Menu Item 2
- Menu Item 3
- Menu Item 4

**Main content area:**
- Total Count indicator (e.g. `Total Count: 123`)
- Grouping affordance: *"Drag a column header here to group by that column"*
- Data table with columns: `ID`, `Date & Time`, `Type`, `Status`

Example rows (same dataset as §4.3):
| ID  | Date & Time         | Type           | Status   |
| --- | ------------------- | -------------- | -------- |
| 001 | 01/05/2023 09:30 AM | Request Type 1 | Approved |
| 002 | 02/05/2023 10:15 AM | Request Type 2 | Rejected |

### 5.2 Detail View Layout

**Top bar (title bar, 41px height):**
- Logo + Company Name (left)
- Item Details (title)
- Actions (right): `Save`, `Save & New`, `Save & Close`, `Close`

**Item details fields:**
- `ID`
- `Name`
- `Type`
- `Start Date`
- `End Date`
- `Status`

**Related Items section** (uses Blue `#002D62` styling for headers):

| ID  | Description        | Category   | Status   |
| --- | ------------------ | ---------- | -------- |
| 001 | Item Description 1 | Category A | Active   |
| 002 | Item Description 2 | Category B | Inactive |

### 5.3 Slide-out Panel Layout

- Triggered over the main content area; main content remains visible behind.
- Panel header: `NEW ITEM` with a close button (`×`).
- Title bar height: 41px.

**Section: Item Details**
- Field 1
- Field 2
- Field 3
- Field 4

**Panel actions:**
- `Reject` — Red (`#D20303`, `RGB 210/3/3`)
- `Approve` — Green (`#12AE00`, `RGB 18/174/0`)

---

## 6. Rules Summary (for quick agent lookup)

These are the prescriptive rules a code-generation or design agent should
never violate:

1. **Logo on blue background → must be white.**
2. **Approve button → must be Green `#12AE00`.**
3. **Submit button → must be Blue `#002D62`.**
4. **Reject button → must be Red `#D20303`.**
5. **Cancel button → must be Grey `#414141`.**
6. **OK button → must be Blue `#002D62`.**
7. **Request Info button → must be Light Orange `#EAA300`.**
8. **Action buttons → 100×32px, padding 6px 12px.**
9. **Table headers → Blue `#002D62` background, Inter Bold font.**
10. **Table rows → 34px height, 7px cell padding.**
11. **Title bar → 41px height, padding 2px 20px 0px 0px.**
12. **Status badges → Approved Green, Rejected Red, Pending Light Orange, Inactive Grey.**

---

## 7. Gaps in source material

The following were referenced but not fully captured in the snapshots
and should be retrieved from the live source before relying on them:

- **Typography tab** — full type scale, weights, line-heights, hierarchy.
- **Icon button variants** beyond the Search icon.
- **Form element details** — input dimensions, focus/hover/disabled states,
  checkbox styling specifics.
- **Hover, focus, active, and disabled states** for buttons.
- **Accessibility specs** — contrast ratios, focus rings, ARIA patterns.
- **Spacing scale** beyond the per-component paddings listed above.
- **Iconography** — icon set, sizes, stroke widths.
- **Breakpoints / responsive behaviour.**

---

*Source: OnSite Visual Guidelines (v0.dev preview), snapshots v0/v2/v3/v4/v5.*
*v2.html and v3.html are duplicates of the Color Palette tab.*
