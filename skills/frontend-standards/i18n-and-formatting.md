# i18n and Formatting

## App text vs content
App text (buttons, labels, errors, headers) goes through i18n. Content (what users or an AI wrote, data from the API) is shown as is. Never pass content through the translate function. Never hard-code app text.

## Setup
- One i18n library, set up in `src/shared/i18n/`.
- Locale files: `src/shared/i18n/locales/<language>/<namespace>.json`. One namespace per feature (`tasks.json`, `billing.json`) plus `common.json`.
- English (`en`) is the source and the fallback. Add new keys to `en` first.
- Load non-English locales lazily.
- The UI language comes from the user's profile, or the device language before login.

## Keys and strings
- Keys are camelCase and describe the meaning, not the words: `tasks.archiveButton`, `billing.daysLeft`.
- Never build sentences by joining strings. Use interpolation: `t("billing.daysLeft", { count })`.
- Use the translation library's plural forms (all CLDR plural categories, not only "one" and "other") for anything with a count.
- Error messages come from error codes: ``t(`errors.${code}`)``. Every error code has a key.
- Keep strings short. Phone screens are small and some languages are 30% longer than English.
- Native permission texts (iOS `Info.plist`, Android strings) are translated too (see mobile-web.md).

## Right-to-left
- Support right-to-left when any supported language needs it.
- Set `dir` and `lang` on `<html>` when the UI language changes.
- Use logical CSS properties (see theming.md). Icons that show direction (back, forward) must flip.
- User content can have a different direction than the UI. Set `dir="auto"` on elements that show it.

## Formatting numbers and dates
All formatting goes through one helpers module (`src/shared/helpers/format`). Add a helper there before formatting anything in a component.
- Use the platform's locale-aware formatters (`Intl.NumberFormat`, `Intl.DateTimeFormat`, `Intl.RelativeTimeFormat`, `Intl.PluralRules` on the web) with the current UI language.
- Create each formatter once per language and reuse it. Not one per render.
- Never format with string math (`"$" + value.toFixed(2)`).
- Prices that the payment provider already formatted for the user's country are shown as is. Do not reformat them.
- Dates from the API are UTC ISO strings. Format them for display only (see code-standards, functions-and-data.md for calendar dates).
