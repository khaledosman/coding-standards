# Accessibility

- Every input has a visible label.
- Icon-only buttons have an accessible name (`aria-label`) from i18n.
- Touch targets are at least 44px. Design system defaults usually meet this. Do not shrink them.
- Never rely on color alone. Status and feedback show an icon or text too.
- Text contrast at least 4.5:1 with its background, 3:1 for large text.
- Respect `prefers-reduced-motion` (see rendering-and-animation.md).
- Test any new flow with a screen reader (VoiceOver, TalkBack) before release.
