# CSS and Tailwind CSS Study Notes

Concise reference notes for plain CSS and for Tailwind CSS utility classes. From `Misc/Tutorials Imp Info/CSS-Tailwindcss.md` (2025).

## CSS

### Basics

- **Definition:** Cascading Style Sheets describe how HTML elements are displayed.
- **Where:** inline (`style=""`), internal (`<style>`), external (`.css` file).
- **Cascade and specificity:** inline > ID > class > element.
- **Inheritance:** some properties inherit (`color`, `font-family`); others do not (`margin`, `border`).

### Selectors

| Kind | Example |
|---|---|
| Universal | `* {}` |
| Type | `h1 {}` |
| Class | `.btn {}` |
| ID | `#nav {}` |
| Attribute | `input[type="text"] {}` |
| Pseudo-class | `a:hover`, `:first-child`, `:nth-child(2n)` |
| Pseudo-element | `p::first-line`, `::before`, `::after` |

### Box model

Content (text, image) inside **padding**, inside **border**, inside **margin**.

### Common properties

- **Typography:** `font-family`, `font-size`, `font-style`, `font-weight`, `line-height`, `letter-spacing`, `text-align`, `text-transform`.
- **Colour and background:** `color`, `background-color`, `background-image`, `background-size`.
- **Layout:** `display: block | inline | inline-block | flex | grid`; `position: static | relative | absolute | fixed | sticky`; `z-index`.
- **Spacing:** `margin`, `padding`, `gap`.
- **Borders:** `border-width`, `border-style`, `border-color`, `border-radius`.

### Flexbox

- Parent (`display: flex`): `flex-direction`, `justify-content`, `align-items`.
- Child: `flex-grow`, `flex-shrink`, `flex-basis`, `align-self`.

### Grid

- Parent (`display: grid`): `grid-template-columns`, `grid-template-rows`, `gap`.
- Child: `grid-column`, `grid-row`, `place-self`.

### Transitions and animations

```css
.button { transition: all 0.3s ease; }

@keyframes slide {
  from { transform: translateX(0); }
  to   { transform: translateX(100px); }
}
div { animation: slide 2s infinite; }
```

### Responsive design

```css
@media (max-width: 768px) {
  body { font-size: 14px; }
}
```

Units: relative (`%`, `em`, `rem`, `vh`, `vw`) and absolute (`px`, `cm`, `in`).

## Tailwind CSS

### Basics

- Utility-first: style in the markup with predefined classes.
- Mobile-first and responsive by breakpoint prefixes.
- Customise colours, fonts and spacing in `tailwind.config.js`.

### Typography

- Size: `text-xs`, `text-sm`, `text-lg`, `text-2xl`
- Weight: `font-light`, `font-normal`, `font-bold`
- Line height: `leading-none`, `leading-relaxed`
- Letter spacing: `tracking-tight`, `tracking-wide`
- Alignment: `text-left`, `text-center`, `text-right`

### Colour

- Text: `text-gray-700`, `text-red-500`
- Background: `bg-blue-500`, `bg-gradient-to-r from-green-400 to-blue-500`
- Border: `border`, `border-2 border-red-400`
- Opacity: `opacity-25`, `opacity-75`

### Spacing and sizing

- Padding/margin: `p-4`, `px-2`, `py-3`, `m-5`
- Width/height: `w-10`, `w-1/2`, `w-full`, `h-16`, `max-w-lg`
- Gaps between children: `space-x-4`, `space-y-2`

### Layout

- Flex parent: `flex`, `flex-col`, `justify-between`, `items-center`; child: `flex-1`, `self-end`
- Grid parent: `grid`, `grid-cols-3`, `gap-4`; child: `col-span-2`, `row-span-1`
- Position: `relative`, `absolute`, `top-0`, `right-5`, `z-10`

### Borders and effects

- Borders: `border`, `border-dashed`, `rounded-lg`, `rounded-full`
- Shadows: `shadow-sm`, `shadow-lg`
- Transitions and hover: `transition`, `hover:bg-blue-700`, `hover:scale-105`

### Breakpoints

| Prefix | Min width |
|---|---|
| `sm:` | 640px |
| `md:` | 768px |
| `lg:` | 1024px |
| `xl:` | 1280px |
| `2xl:` | 1536px |

Example: `sm:w-full md:w-1/2 lg:w-1/3`.

### Advanced

- Dark mode: `dark:bg-gray-900 dark:text-white`
- Variants: `hover:`, `focus:`, `active:`, `group-hover:`, `disabled:`
- Animations: `animate-bounce`, `animate-spin`
- Plugins: forms, typography, aspect-ratio
