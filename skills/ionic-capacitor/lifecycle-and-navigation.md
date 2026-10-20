# Lifecycle and Navigation

## Ionic keeps pages mounted
When you navigate forward, the previous page stays mounted in the stack. Its `useEffect` cleanup does not run. So:
- Start screen work in `useIonViewWillEnter` or `useIonViewDidEnter`.
- Stop it in `useIonViewWillLeave` or `useIonViewDidLeave`.
- Keep `useEffect` cleanup too, for when the page is finally removed.
- This matters most for the microphone, WebSockets, audio and timers. A page that is not visible must not hold the mic.
- A forgotten interval keeps running on hidden pages.

## Routing
- Use `IonReactRouter` and `IonRouterOutlet` from `@ionic/react-router`, with the `react-router` version it lists as a peer dependency. Ionic's outlet owns page transitions and the back stack.
- All routes are declared in `src/app/AppRoutes.tsx` with `<Route path element>`. Redirects use `<Navigate replace>`. Pages are lazy loaded (see react, routing.md).
- Main sections use `IonTabs` with an `IonTabBar` at the bottom.
- Navigate with `routerLink="/path"` on Ionic components, or `useIonRouter().push(path)` in code. Use `routerDirection="back"` or `router.goBack()` for back.
- Paths come only from the paths constants file (see frontend-standards, structure.md).

## Android back button
- `IonBackButton` and the router handle normal back navigation.
- For custom cases (closing a sheet, leaving a live session), use Ionic's `ionBackButton` event with a priority, in one hook in `src/shared/hooks/`.
