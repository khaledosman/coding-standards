# Ionic Components

Ionic React is the design system. Its components come with platform styles, touch handling, focus and accessibility.

## Which component to use
| Need | Use |
|---|---|
| Page frame | `IonPage` > `IonHeader` > `IonToolbar` > `IonTitle`, then `IonContent` |
| Button | `IonButton` (`fill`, `expand`, `size`, `color` props). Icon-only: `IonButton` with `IonIcon slot="icon-only"` and `aria-label` |
| Back button | `IonBackButton` inside `IonButtons slot="start"` |
| List and rows | `IonList` with `IonItem`, `IonLabel`, `IonNote` |
| Text input | `IonInput` / `IonTextarea` with `label` and `labelPlacement` |
| Choice | `IonSelect`, `IonRadioGroup`, `IonSegment`, `IonToggle`, `IonCheckbox` |
| Card | `IonCard` |
| Modal or bottom sheet | `IonModal` (sheet: `breakpoints` and `initialBreakpoint`) or `useIonModal` |
| Confirm | `useIonAlert` |
| Short message | `useIonToast` |
| Choose an action | `useIonActionSheet` |
| Loading | `IonSpinner` inline, `IonSkeletonText` for content placeholders. Avoid full-screen `IonLoading` |
| Pull to refresh | `IonRefresher` calling the query's `refetch` |
| Endless list | `IonInfiniteScroll` with `useInfiniteQuery` |
| Icons | `IonIcon` with named imports from `ionicons/icons` (`import { add } from "ionicons/icons"`) |
| Layout grid | Flex or grid in a CSS module. `IonGrid` only for real grids |

## Events
- `IonButton` and other clickable Ionic components use `onClick`.
- `IonInput` and `IonTextarea`: `onIonInput` fires on every keystroke, `onIonChange` when the value is committed (blur). Read `event.detail.value`.
- `IonSelect`, `IonToggle`, `IonSegment`, `IonRadioGroup`: `onIonChange`.
- `IonModal`: `onDidDismiss` to clean up after close.

## Customizing a component
Change the look in this order. Stop at the first step that works.
1. A component prop (`color`, `fill`, `size`, `expand`, `shape`)
2. A theme token or Ionic global variable in `src/theme/variables.css` (changes every use)
3. The component's documented CSS custom properties in a CSS module (`--background`, `--border-radius`, `--padding-start`)
4. A `::part()` selector (last resort, add a comment saying why)

Ionic's internal class names and shadow DOM count as internals (see frontend-standards, components.md).

## Overlays
- Prefer the hooks (`useIonModal`, `useIonAlert`, `useIonToast`, `useIonActionSheet`). They mount only while open.
- An inline `<IonModal isOpen>` is fine when the modal owns form state.

## Forms
- Show errors with the `errorText` prop and the `ion-touched` and `ion-invalid` classes.

## Scrolling
`IonContent` is the scroll container. Do not nest scroll containers inside it.
