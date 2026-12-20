# MINDMATCH brand assets

## Shared visual identity

The app theme is the source of truth for the MINDMATCH 3.0 palette:

| Token | Value |
|---|---|
| Void | `#090817` |
| Surface | `#14112A` |
| Raised | `#201A3B` |
| Violet | `#7957FF` |
| Lilac | `#B8A5FF` |
| Magenta | `#F45BCB` |
| Cyan | `#53DDF2` |
| Gold | `#F5C76A` |
| Success | `#62D6A4` |
| Border | `#39314F` |
| Primary text | `#F7F4FF` |
| Secondary text | `#B9B3CC` |

The MINDMATCH mark uses two interlocking forms to suggest two minds meeting, with a central heart and a small gold accent. Android launcher vectors and the editable iOS SVG use the shared palette above.

## Platform assets

- Android: vector launcher icon and Android 8+ adaptive launcher icon are configured.
- iOS: editable SVG artwork is included in `MindMatchBrand.imageset`.
- Still required for an iOS release: export and configure the required 1024 × 1024 PNG in `AppIcon.appiconset`, then verify in Xcode and on physical devices.

## Illustration status

- The current app uses native Flutter vector icons, gradients, and custom card compositions; it does not yet ship a complete raster illustration pack.
- Story illustration production prompts are content briefs, not generated or integrated artwork.
- Do not describe those briefs as finished image assets.

## Accessibility direction

- Keep interactive targets at least 48dp.
- Use text as well as colour to communicate status.
- Preserve readable contrast, responsive text, and Arabic RTL reading order.
- Keep decorative artwork out of semantic reading order.
