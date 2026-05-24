---
name: SQUIG
colors:
  surface: '#0d1515'
  surface-dim: '#0d1515'
  surface-bright: '#323b3b'
  surface-container-lowest: '#071010'
  surface-container-low: '#151d1d'
  surface-container: '#192121'
  surface-container-high: '#232c2b'
  surface-container-highest: '#2e3636'
  on-surface: '#dbe4e3'
  on-surface-variant: '#b9cac9'
  inverse-surface: '#dbe4e3'
  inverse-on-surface: '#293232'
  outline: '#839493'
  outline-variant: '#3a4a49'
  surface-tint: '#00dddd'
  primary: '#ffffff'
  on-primary: '#003737'
  primary-container: '#00fbfb'
  on-primary-container: '#007070'
  inverse-primary: '#006a6a'
  secondary: '#c6c6c6'
  on-secondary: '#2f3131'
  secondary-container: '#484949'
  on-secondary-container: '#b8b8b8'
  tertiary: '#ffffff'
  on-tertiary: '#383100'
  tertiary-container: '#fce442'
  on-tertiary-container: '#716500'
  error: '#ffb4ab'
  on-error: '#690005'
  error-container: '#93000a'
  on-error-container: '#ffdad6'
  primary-fixed: '#00fbfb'
  primary-fixed-dim: '#00dddd'
  on-primary-fixed: '#002020'
  on-primary-fixed-variant: '#004f4f'
  secondary-fixed: '#e3e2e2'
  secondary-fixed-dim: '#c6c6c6'
  on-secondary-fixed: '#1a1c1c'
  on-secondary-fixed-variant: '#464747'
  tertiary-fixed: '#fce442'
  tertiary-fixed-dim: '#dec723'
  on-tertiary-fixed: '#201c00'
  on-tertiary-fixed-variant: '#504700'
  background: '#0d1515'
  on-background: '#dbe4e3'
  surface-variant: '#2e3636'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 48px
    fontWeight: '700'
    lineHeight: 56px
    letterSpacing: -0.02em
  headline-md:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-md-mobile:
    fontFamily: Inter
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 32px
  body-lg:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-sm:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-caps:
    fontFamily: JetBrains Mono
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.1em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  unit: 8px
  container-margin: 24px
  gutter: 16px
  element-gap: 12px
---

## Brand & Style
The design system focuses on a "Neon Zen" aesthetic, merging the absolute void of AMOLED black with the high-energy precision of liquid neon. It targets a sophisticated audience seeking a meditative yet high-tech puzzle experience.

The style is a hybrid of **Minimalism** and **Glassmorphism**, specifically optimized for high-contrast OLED displays. Elements appear as if they are floating in deep space, constructed from translucent "liquid glass" that refracts light from the neon cyan core. The emotional response is one of calm focus, high-tech precision, and tactile satisfaction. Visual interest is driven by procedural topological contour lines that glow faintly in the background, suggesting depth and organic movement within a rigid digital framework.

## Colors
This design system utilizes a "Void-Centric" palette. The background is strictly `#000000` to maximize battery efficiency and contrast. 

- **Primary (Neon Cyan):** Used for interactive puzzle elements, progress indicators, and primary actions. It should always carry a soft outer glow.
- **Secondary (Silver/Metallic):** Used for inactive states, structural borders, and secondary text. It provides a grounded, premium feel against the vibrant cyan.
- **Tertiary (Surface):** A deep charcoal (`#1A1A1A`) used for card containers and elevated surfaces to create a subtle distinction from the true black background.
- **Accents:** High-transparency cyan blurs are used behind glass layers to simulate "liquid glass" refraction.

## Typography
The typography is utilitarian and precise. **Inter** serves as the primary typeface for its exceptional legibility and neutral character, allowing the neon visuals to remain the focus. 

For technical data, level numbers, and system labels, **JetBrains Mono** is introduced to reinforce the high-tech, "designed" nature of the game. Headlines should use tight letter-spacing to feel impactful, while labels use wide tracking for a premium, architectural look. All type should be rendered with high anti-aliasing to maintain the "liquid" feel.

## Layout & Spacing
The layout follows a **Fixed Grid** philosophy centered within the viewport. To maintain a "Zen" feel, whitespace (or "void-space") is used aggressively. 

- **Mobile:** A 4-column grid with 24px side margins. 
- **Desktop/Tablet:** A centered 8-column layout with a maximum content width of 1200px.
- **Rhythm:** All spacing is derived from an 8px base unit. 
- **Composition:** Puzzle elements are prioritized in the vertical center, with UI controls relegated to the bottom "thumb zone" or the extreme top corners to keep the interaction area clean.

## Elevation & Depth
Depth is not communicated through traditional drop shadows, but through **Tonal Layers** and **Backdrop Blurs**.

- **Level 0 (The Void):** Pure `#000000`. Background for topological lines.
- **Level 1 (Glass Surfaces):** Semi-transparent black (`rgba(25, 25, 25, 0.7)`) with a 20px backdrop-blur. 
- **Level 2 (Active Elements):** Primary Cyan with a "diffusion" glow. Instead of a shadow, use a `box-shadow: 0 0 15px rgba(0, 255, 255, 0.4)`.
- **Topological Lines:** Rendered at 5% - 10% opacity in Cyan or Silver, appearing to sit "behind" the UI glass but "above" the black void.

## Shapes
The shape language is "Squircle-centric," reflecting the name "SQUIG." 

Standard components use a 0.5rem (8px) radius, while interactive puzzle tiles and large containers use 1rem (16px) or 1.5rem (24px) to feel softer and more tactile. Avoid sharp 90-degree corners to maintain the fluid, "liquid glass" aesthetic. Buttons and chips should feel like polished stones or molded glass.

## Components
- **Liquid Buttons:** Buttons are primary cyan with a slight inner gradient. On press, they should "bloom," increasing their outer glow and slightly scaling up (1.02x) to provide a tactile, squishy feedback.
- **Glass Cards:** Used for menus and level selections. They feature a 1px silver border (`#C0C0C0` at 20% opacity) and heavy backdrop-blur.
- **Puzzle Tiles:** The core component. These use "Liquid Glass" textures—subtle internal highlight arcs that make them look 3D and translucent.
- **Glow-Slats:** Instead of traditional progress bars, use segmented "slats" that light up in neon cyan as the player progresses.
- **Topological Overlays:** Non-interactive background elements. These should slowly animate (pulse/wave) to keep the screen from feeling static.
- **Selection Rings:** When a puzzle element is focused, a high-contrast 2px neon cyan ring appears with a "breathing" animation.