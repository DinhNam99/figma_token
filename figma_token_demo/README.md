# figma_token_demo

Automotive UI demo app for the [`figma_token`](../) design-token package.

Demo screens compose the token-driven component library (`AutoAppBar`,
`AutoButton`, `AutoKeyboard`, `AutoCheckbox`, `AutoScrollBar`, `AutoList`,
`AutoTextField`, `AutoCard`, `AutoMenu`, `AutoQuickControl`) and adapt to the
three target panels defined in `lib/panel.dart`:

- 12.3″ — 1920×720
- 14.3″ — 2240×820
- 14.6″ — 1920×1080

## Run

```sh
flutter pub get
flutter run          # resize the window to a target panel size
```

## Test

```sh
flutter test         # demo screens render on every panel without overflow
```
