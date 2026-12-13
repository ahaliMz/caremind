> Read this file fully before writing any code.
> MUST / MUST NOT rules are non-negotiable.
> The Decision Record (Section 1) decides WHICH technology is used. The MUST / MUST NOT rules decide HOW it is used.
> If a task instruction from the user conflicts with a MUST / MUST NOT rule, do not silently pick one side. State the conflict and ask.
> If any Decision Record field is empty, ASK the user. Do not pick silently.

---

## 1. Decision Record (fill BEFORE any code is written)

Once filled, these choices are FINAL. Do not swap or mix alternatives without explicit user approval.

- App name, purpose, target users: CareMind — offline-capable AI memory, medicine and safety assistant for elderly people with memory problems. Users: Elderly (patient), Caregiver (family), Doctor (read-only), Admin.
- Platforms (Android / iOS / Web / Desktop): Android only (existing iOS/Web/Desktop folders are not maintained targets).
- Tablet / foldable support (yes/no): no (phones only; layouts must still survive split-screen and small windows, Section 9A-D).
- Orientation (portrait locked / both): portrait locked.
- Flutter & Dart version (use FVM: yes/no): Flutter 3.38.9 / Dart 3.10.8, FVM yes (`apps/mobile/.fvmrc`; prefix every command with `fvm`).
- Org / bundle ID / package name: keep existing — `app.caremind.caremind` (Android applicationId and namespace).
- Flavors (dev / staging / prod): production only (single flavor).
- State management (Riverpod / Bloc / Provider / other): Riverpod (replaces the current `provider` package during migration).
- Architecture (feature-first Clean Architecture / MVVM / other): feature-first Clean Architecture.
- Routing: `go_router` (FIXED for every new project, not a choice; see Sections 9B and 9C)
- Typed paths (`AppPaths` path-builder functions / `go_router_builder` typed routes): `AppPaths` path-builder functions.
- Bottom navigation tabs (names, order, max 5; the first tab is the main/home tab): keep existing. Caregiver: Home (হোম), Medicine (ওষুধ), Memory (স্মৃতি), More (আরও). Elderly: no bottom nav (single home screen + drawer), as today.
- Drawer (none / start / end / both; which screens show the menu button): keep existing — start drawer on the Elderly home and Admin home screens.
- Android back behaviour at a non-first tab root (go to first tab first / exit app): go to first tab first.
- Screens that hide the bottom nav (final list after migration, 2026-12-13, see Section 9B): caregiver AI assistant chat and chat search, caregiver weekly mood view; outside the caregiver shell: splash, sign-in/sign-up (forgot password is a dialog), the whole elderly app (single home, no bottom nav), the admin panel and the elderly/admin profile. Dialogs, sheets and drawers (SOS alarm, medical card, dose sheet, menus) are modal routes that always cover the bar. The adherence report, members and elderly profile keep the bar.
- Push notifications provider (FCM / OneSignal / none): FCM (existing `firebase_messaging` + `flutter_local_notifications` for alarms).
- External deep links (custom scheme / Android App Links + iOS Universal Links domains / none): none (notification taps still route through the internal deep link resolver, Section 9C-F).
- Notification tap targets (user requirement, 2026-12-13): tapping ANY push or local notification MUST open the exact related place — a screen, bottom sheet, dialog or alert dialog — through the deep link resolver, in foreground, background and terminated states, with the full parent stack so back works level by level. Planned mapping (finalize paths in `AppPaths` during migration):
  - `EMERGENCY_SOS_ALARM` (caregiver) -> `/caregiver/home/alerts/sos/<alert_id>` (alerts screen + SOS alarm dialog: acknowledge / call patient). In the foreground the alarm rings and this dialog opens at once, like an incoming call.
  - `MISSED_DOSE_ALERT` (caregiver) -> `/caregiver/home/alerts/missed/<log_id>` (alerts screen + missed-dose detail sheet)
  - `CONFUSION_ALERT` (caregiver) -> `/caregiver/home/alerts/confusion/<event_id>` (alerts screen + confusion detail sheet; the server sends `event_id` since 2026-12-13)
  - `MEDICINE_REMINDER_DUE` (elderly) -> today's medicines + "take this dose" sheet for that `log_id`
  - `HEALTH_REMINDER_DUE` (elderly) -> reminders screen + reminder dialog for that `reminder_id`
  - `PASSWORD_RESET_OTP` (caregiver) -> `/caregiver/home/alerts/reset-code?code=<6 digits>&name=<elderly name>` (alerts screen + dialog showing the code; the server sends `code` and `elderly_name`)
  - `MOOD_LOW_ALERT` (caregiver; low mood on 2 of the last 3 days, at most once a day) -> `/caregiver/home/mood/week?elderly=<elderly_id>`
  All of these are implemented in `core/navigation/deep_link_resolver.dart`.
  - `SYNC_REMINDERS` is silent (data only): it never shows a notification and has no tap target.
  Payload ids are untrusted input: validate against the allow-list and fall back to the parent screen when the item no longer exists.
- Networking (Dio / http / GraphQL / Firebase): Dio (replaces `http`).
- Local storage (Hive / Isar / Drift / SharedPreferences / none): keep existing — `flutter_secure_storage` (tokens, user-scoped offline cache and offline queues).
- Offline & caching policy (online-only / stale-while-revalidate / offline-first): offline-first for today's medicines, reminders, memories and care contacts (cached + offline write queue); online-only for auth, admin and reports.
- DI (get_it + injectable / Riverpod / manual): Riverpod.
- Models & codegen (freezed + json_serializable / manual): freezed + json_serializable.
- Generated files committed to git (yes/no): yes.
- Localization (languages + approach, RTL needed yes/no): Bangla (default) + English via `flutter_localizations` + `intl` ARB files; RTL not needed.
- Responsive approach (plain Flutter layout / flutter_screenutil for spacing, radius and icons only / other): plain Flutter layout (no flutter_screenutil).
- Platform adaptation (see Section 9, "Platform-Adaptive Native Behavior"): "brand UI + native behavior" (Android only).
- Skeleton / shimmer loading (skeletonizer / custom / none): skeletonizer.
- Motion (the default set in Section 9D / custom / none): the default set in Section 9D.
- Max text scale clamp (default 1.5): 1.5.
- Backend/API contract (Swagger / Postman / none yet): none yet (the Node/Express routes in `server/src/routes` are the source of truth).
- Design source (Figma link / design system): none (the current app's look is the reference).
- Crash reporting / analytics: none.
- CI/CD: none for the app. Pushing to `main` on GitHub auto-deploys the API and AI engine to Render (with TiDB Cloud); treat `main` as production.

Work order agreed with the user (2026-12-12): first finish AI quality (server `ask.js` + `ai_engine`), then migrate the Flutter app to this architecture feature by feature (core layer + one sample slice first, Section 2 steps 3-10, then the remaining screens). The existing app is migrated in place, not re-created with `flutter create`.

If the user has no preference, propose a recommended set with one-line reasons for each, then WAIT for approval.

---

## 2. Bootstrap Workflow

Follow this order. Do not skip steps. Report after each phase.

1. **Confirm** the Decision Record.
2. **Create** the project with `flutter create` (correct org, platforms, name).
3. **Configure tooling**: FVM (if used), `analysis_options.yaml` (strict, with `flutter_lints` or `very_good_analysis`), `.gitignore`, `.editorconfig`.
4. **Add dependencies** (only those in the Decision Record). Use `flutter pub add`. Never hand-write versions from memory.
5. **Create the folder structure** (Section 3).
6. **Create the core layer**: theme (including `PageTransitionsTheme` and tokens, and the motion tokens + shared animation widgets of Section 9D), constants, error/failure types, logger, network client, DI setup, localization, environment/flavor config, breakpoints helper, global text-scale clamp, shared base widgets (app bars, buttons with inline loaders, text fields/inputs, network image/avatar wrappers, empty/error/offline views, skeleton wrapper if the Decision Record uses one, dialog/bottom sheet content widgets, feedback helpers), **`go_router` router with the persistent tab shell, `appRoute`, `appTabRoutes`, the modal route helpers (dialog, sheet, drawer), `AppPaths`, and the deep link resolver (Sections 9B, 9C)**. If the Decision Record lists external deep links, set up their native config (intent filters, associated domains) here.
7. **Create app entry**: `main.dart`, `bootstrap` (including reading the notification launch payload before the router is created, Section 9C-F), global error handler, `App` widget.
8. **Add one thin vertical slice** (a sample feature) end to end to prove the architecture. It MUST include a tab root screen, a nested detail screen with two in-page tabs, each with its own path (nav bar stays), one full-screen route (`showBottomNav: false`), one dialog route, one bottom sheet route at least 3 levels deep, one search screen with `?q=`, the drawer route (if the Decision Record has a drawer), and one deep link mapping in the resolver that opens that bottom sheet directly. This becomes the template for all future features.
9. **Set up tests**: folder mirrors `lib/`, with one unit test, one widget test (including a size x text-scale test), one navigation test, and one deep-link test (cold start directly into the sheet, then back pops level by level) for the sample feature.
10. **Verify**: `dart format .`, `flutter analyze`, `flutter test`, and run the app on Android and iOS where available. Report results.
11. **Write `README.md`** with setup, run, flavor, and codegen commands.

Do NOT build real features until steps 1–10 are complete and approved.

---

## 3. Architecture & Folder Structure

Default (feature-first) unless the Decision Record says otherwise:

```
lib/
  main.dart / main_<flavor>.dart
  app/                 # App widget, DI bootstrap
  core/
    constants/
    error/             # Failure types, exceptions
    network/           # Client, interceptors
    storage/
    utils/
    responsive/        # Breakpoints, text-scale helpers
    navigation/        # Router, AppPaths, appRoute, appTabRoutes, modal route helpers, tab shell, deep link resolver
    widgets/           # Shared UI primitives (Section 8)
    animations/        # Shared animation widgets: page transition, fade-through, reveal, press scale, count-up (Section 9D)
    theme/             # Theme, colors, text styles, spacing tokens
    l10n/
  features/
    <feature>/
      data/            # datasources, models, repository impl
      domain/          # entities, repository contracts, use cases
      presentation/    # pages, widgets (feature-specific), state holders
```

Rules:
- Dependency direction: `presentation -> domain <- data`.
- `domain` MUST NOT import Flutter UI or data-layer code.
- Features MUST NOT import from each other's internals. Share via `core/` or public interfaces.
- One major class per file.

---

## 4. Agent Behaviour Rules

**Before coding**
- MUST propose a short plan before any new feature, architectural change, or change touching more than 3 files.
- MUST ask if a requirement is ambiguous. Do NOT guess.
- MUST check the Decision Record before choosing any tool, package, or pattern.
- For every NEW screen, MUST decide and state: its owner tab, its parent route and full path, its in-page tab paths (if any), its linkable query parameters (if any), and whether it shows the bottom nav (Sections 9B, 9C).
- For every NEW dialog, bottom sheet, or drawer, MUST decide and state: its owner screen and full path, and whether it belongs in the deep link allow-list (Section 9C).

**While coding**
- MUST keep each change focused on the requested task.
- MUST NOT invent APIs, packages, parameters, or file paths. Verify on pub.dev / official docs.
- MUST NOT add a package that is not in the Decision Record without asking.
- MUST NOT use deprecated APIs.
- MUST NOT leave `TODO`, commented-out code, or fake data in production code unless asked.
- MUST NOT delete files or tests without confirmation.

**After coding**
- MUST run `dart format .`, `flutter analyze`, and relevant tests.
- MUST report: what changed, files touched, analyze/test results, anything unverified.

---

## 5. State Management (Common Rules)

- Use ONLY the solution in the Decision Record. Never mix another one.
- `setState` only for small local UI state (toggle, animation, focus).
- Business logic lives outside widgets.
- State is immutable. Model loading / success / error / empty explicitly.
- Dispose or close controllers, streams, timers, subscriptions.
- No side effects (navigation, dialogs, snackbars) inside `build()`.
- Guard async user actions (submit, pay, delete) against double-taps with explicit loading/disabled state, and preserve form input on failure.
- Debounce rapid inputs (search, filters) and cancel or discard stale out-of-order responses.

---

## 6. Networking & Data

- Configure the HTTP client in ONE place (base URL, headers, interceptors, timeouts).
- Repository pattern. UI never calls data sources directly.
- JSON parsing happens in models only.
- Convert exceptions to typed failures at the repository boundary. Never leak raw exceptions to the UI.
- Handle: no internet, timeout, 401/403, 4xx, 5xx, malformed response.
- Tokens and secrets go in secure storage only. Never log them.
- Centralize token refresh and 401 handling in an interceptor.
- The Decision Record's "Offline & caching policy" decides how much of the next two rules applies. If it says online-only, skip caching but still show clear offline/retry states.
  - Offline UX: when offline or when a background refresh fails, keep showing valid cached content with a non-blocking indicator/retry instead of wiping the screen. Show a full offline/retry state only when no usable cached data exists.
  - Caching & invalidation: keep the cache-vs-network policy in repositories (for example, stale-while-revalidate for feeds/profiles, network-only for transactional/sensitive data). Invalidate or update affected caches on mutations. On logout, clear all user-scoped cache and storage (not app-level settings such as language or theme).
- Pagination & pull-to-refresh: model `hasMore`, `isLoadingMore`, and `loadMoreError` explicitly; prevent duplicate concurrent page requests; show an inline bottom loader/retry for next pages instead of replacing the whole list; keep existing items visible during pull-to-refresh.
- Optimistic updates & cancellation: optimistic UI changes (such as toggles or bookmarks) MUST roll back cleanly and notify the user on failure. Cancel in-flight requests on dispose or query change when supported.

---

## 7. Dart & Code Style

- Follow Effective Dart and `analysis_options.yaml`.
- Files `snake_case`, types `PascalCase`, members `camelCase`, privates start with `_`.
- Sound null safety. Avoid `!` without a justification comment. Avoid `dynamic`.
- Prefer `final`, `const`, explicit types on public APIs, early returns, small functions.
- `async/await` over `.then()` chains. Check `context.mounted` after `await` before using `BuildContext`.
- Use `enum`, `sealed class`, and pattern matching where they improve safety.
- Comments explain WHY, not WHAT. Public APIs get `///` docs.
- No `print()`. Use the project logger.

---

## 8. Widget Rules

- `const` constructors wherever possible.
- MUST NOT use helper methods that return widgets (`_buildHeader()`). Create small widget classes.
- Keep `build()` small (split beyond roughly 80–100 lines).
- Prefer `StatelessWidget`. `StatefulWidget` only for real local lifecycle.
- Long lists: `ListView.builder` / `GridView.builder` / slivers, with stable `Key`s.
- No heavy work and no object creation (controllers, futures, streams) inside `build()`.
- Responsive rules are in Section 9A and apply to every widget. Navigation rules are in Sections 9B and 9C.

### Shared UI primitives (`core/widgets/`)
- Any UI primitive or pattern shared by 2+ features, or defining the app's visual language, MUST be built once in `core/widgets/` and reused everywhere. This includes: app bars, custom buttons (with `isLoading` / disabled states), text fields / dropdowns / search bars, cached network image and avatar wrappers, status badges / chips, base cards, empty / error / offline state views, pagination footers, confirmation dialog, scrollable bottom sheet, and app drawer content widgets (presented only through modal routes, Section 9C), and snackbar / toast helpers.
- Widgets used by only ONE feature stay in that feature's `presentation/` folder. Move them to `core/widgets/` when a second feature needs them.
- Screens MUST compose from these primitives instead of scattering raw Material widgets (`ElevatedButton`, `TextFormField`, `Image.network`, `AlertDialog`, ad-hoc empty/error layouts) per feature. Raw widgets are allowed only inside the primitives themselves.
- The primitives MUST themselves obey Section 9A: no fixed heights on text containers, minimum 48 dp touch target via `minimumSize` / `ConstrainedBox(minHeight)`, multi-line labels allowed, colors / text styles / strings from theme and localization.

### Loading states
- Button-triggered API calls MUST show an inline loader inside the button and disable repeat taps. Keep the button's size stable by keeping the label laid out (for example `Stack` with the label hidden via `Visibility(maintainSize: true, maintainAnimation: true, maintainState: true, visible: !isLoading)` and the loader centered on top). Do NOT use `fixedSize` or a hardcoded height to achieve stability.
- Do NOT show a blocking full-screen / centered overlay spinner (EasyLoading-style modal) on normal button actions. Rare critical operations may use one only with explicit user approval.
- Initial page, card, and list loading SHOULD use skeleton/shimmer placeholders matching the screen layout, using the Decision Record choice (for example `skeletonizer` or a custom shimmer). If the Decision Record says "none", use a simple adaptive progress indicator inside the content area.
- Skeletons MUST be built from the real layout (or flexible shapes), never fixed-height boxes mimicking text at one scale. They MUST NOT overflow at text scale 2.0, MUST stop animating or render static when `MediaQuery.disableAnimations` is true, and MUST be hidden from screen readers (`ExcludeSemantics`).

---

## 9. UI, Theme, Localization

- MUST NOT hardcode colors, text styles, or user-facing strings.
- Sizes, spacing, and radius come from design tokens in `core/theme/` (one spacing scale, for example 4/8/12/16/24). Number literals live in the token files, not scattered in screens. Layout ratios such as `flex` values are fine.
- Use `Theme`, `ColorScheme`, `TextTheme` for all styling.
- Use the localization system for all strings. No string concatenation for translations. Use `intl` for dates, numbers, currency.
- Minimum 48x48 touch targets (define one token). Add `Semantics` for icons, images, custom controls.
- Images: always through the shared network image wrapper (Section 8): placeholder + `errorBuilder`, proper sizing, caching.

### Platform-Adaptive Native Behavior (Android & iOS)
Give Android a native Android feel and iOS a native iOS feel to the fullest extent Flutter supports. The Decision Record choice sets the level:
- Always (both choices): the bullets below on transitions/back icon, adaptive controls/refresh/dialogs, scroll physics, and haptics.
- Only for "strict Material + Cupertino": additionally use Cupertino-styled components on iOS (for example `CupertinoDatePicker`, `CupertinoActionSheet`, Cupertino navigation components), always wrapped inside `core/widgets/` so screens never branch on platform. Modal ones (action sheets, picker sheets) are still presented only through modal routes (Section 9C-E).
- For "brand UI + native behavior": keep one brand-styled look on both platforms. Do not swap in Cupertino-looking components.

Details:
- Navigation chrome & transitions: use `Icons.adaptive.*` (such as `Icons.adaptive.arrow_back`: arrow on Android, chevron on iOS) or `Theme.of(context).platform` inside shared `core/widgets/` app bars rather than hardcoding a single platform's back icon. Configure `PageTransitionsTheme` and platform title alignment in `core/theme/`. Default: the slide-fade page transition of Section 9D on both platforms, with the iOS edge swipe-back. If the Decision Record says "strict Material + Cupertino", use Cupertino transitions on iOS (working edge-swipe back) and standard Material transitions on Android instead, and keep the rest of Section 9D.
- Adaptive controls, refresh & dialogs: prefer `.adaptive` constructors inside `core/widgets/`: `RefreshIndicator.adaptive` (or `CupertinoSliverRefreshControl` inside `CustomScrollView` on iOS), `Switch.adaptive`, `Slider.adaptive`, `CircularProgressIndicator.adaptive`, and `AlertDialog.adaptive` as dialog content. Dialogs are presented only through the `DialogPage` route (Section 9C-E), which already uses the platform's dialog route (Cupertino on iOS/macOS, Material elsewhere). Do NOT call `showAdaptiveDialog` directly.
- Scroll physics & haptics: preserve Flutter's default platform scroll physics (`BouncingScrollPhysics` on iOS, `ClampingScrollPhysics` with stretch overscroll on Android). Never force one platform's physics onto the other globally. Use subtle `HapticFeedback` (`selectionClick`, `lightImpact`) only on meaningful interactions (toggles, tab changes, key confirmations), not on every tap.
- Frosted glass / translucency: where translucent glass surfaces are designed (blurred app bars, bottom bars, sheets, overlays), use `ClipRect` + `BackdropFilter(filter: ImageFilter.blur(...))` with a theme-aware translucent tint instead of flat opacity. Blur strength and tint come from theme tokens. Fall back to an opaque surface when `MediaQuery.highContrast` is true. Keep `BackdropFilter` limited to bounded chrome/overlays and never inside long scrolling list items, so 60/120 fps holds. A translucent bar that content scrolls beneath changes bottom/top padding rules, see 9A-B rule 9.

---

## 9A. Responsive & Adaptive UI (MUST follow for every screen)

> Goal: the same code MUST look correct on every device, every system font size, and every display size. Never tune a layout to one phone or one screenshot.

### A. Why the same code looks different on different devices
Flutter works in logical pixels (dp), not physical pixels. These vary per device and per user, and the layout MUST survive all of them:
1. Screen width in dp (roughly 320 to 480+ on phones, 600+ on tablets/foldables).
2. System **Font size** (`MediaQuery.textScaler`), user range is roughly 0.85 to 2.0+.
3. System **Display size / Screen zoom** (changes dp width and density together).
4. **Bold text** accessibility setting (`MediaQuery.boldText`).
5. OEM system fonts and different default font metrics.
6. Orientation, split-screen / multi-window, foldables, desktop/web window resize.
7. Safe areas: notch, punch-hole, gesture bar vs 3-button navigation, edge-to-edge.
8. Keyboard (`viewInsets`), RTL, longer translations, long user-generated content.

A physically bigger screen does NOT mean a bigger dp width. Never assume layout size from physical size, brand, or model.

### B. Hard rules (MUST / MUST NOT)
1. MUST NOT hardcode `height` on any container that holds text (cards, tiles, buttons, banners, list items). Use padding + content height, with `ConstrainedBox(minHeight: ...)` if a minimum is needed.
2. MUST NOT size text from screen width or height (`width * 0.04`). Font sizes come from `TextTheme` in fixed dp.
3. If `flutter_screenutil` (or similar) is used: allowed ONLY for spacing, radius, and icon size. MUST NOT use `.sp` / `.h` for font size or for the height of any box that contains text. MUST NOT use it for image sizes (use `AspectRatio` / constraints, rule 12). Never use it to scale UI up on large screens.
4. MUST NOT use `MediaQuery.of(context).size.height * x` for widget heights. Use flexible layout (`Expanded`, `Flexible`, slivers). When size is needed, use `MediaQuery.sizeOf(context)` or `LayoutBuilder`.
5. Text rules:
   - App-controlled primary text (headings, labels, prices, button text): wrapping allowed, `maxLines: 2` or more. NEVER ellipsis on it.
   - User-generated primary text (names, titles) in list/card previews: `maxLines` (2 to 3) + `TextOverflow.ellipsis` is allowed. The full text MUST be visible (wrapped) on its detail screen.
   - Secondary text (address, description, subtitle): `maxLines` + `TextOverflow.ellipsis` is allowed.
   - Short fixed labels (chips, tab labels, badges): `FittedBox(fit: BoxFit.scaleDown)` or `Flexible`.
   - A `Text` inside a `Row` MUST be wrapped in `Expanded` or `Flexible`, unless its content is guaranteed short and fixed and has been verified at text scale 2.0.
   - `AutoSizeText` only for rare cases (single-line hero numbers/headings), never as a global fix, and only if the package is approved (Section 13).
6. Rows or grids with 2+ text/icon groups MUST use `Wrap`, a content-sized grid, or switch to a column when width is small or text scale is large. No fixed-height cells.
7. Text and images:
   - Text placed beside an image: give the text a bounded width (for example `Expanded(flex: 6)`) and the image its own space (`Expanded(flex: 4)` / `Align`). Text MUST NOT overlap the main subject of the image.
   - Text overlaid on a background image (for example a title on a thumbnail) is allowed using `Stack` + `Align`/`Padding` (never hardcoded `left`/`top`), a scrim for contrast, and a test at text scale 2.0.
8. Any screen whose content can exceed the viewport MUST be scrollable (`ListView`, `CustomScrollView`, `SingleChildScrollView`). Never rely on content "fitting" a screen.
9. Bottom nav / FAB / sticky bar:
   - Content going below the visible area on short screens is NORMAL as long as the screen scrolls. Do NOT treat it as a bug and do NOT squeeze content to fit one screen.
   - The only thing to verify: when scrolled to the END, the last item MUST be fully visible above any overlapping bar / FAB / safe area. Add bottom padding equal to the overlapping element's height + `MediaQuery.paddingOf(context).bottom`.
   - Screens inside the persistent tab shell (Section 9B) already end above the bottom nav bar. They MUST NOT add the nav bar height again. Add padding only for overlapping FABs or sticky bars.
   - Exception: if the design uses a translucent (frosted) bar with `extendBody: true` (or `extendBodyBehindAppBar: true` for the top), content scrolls beneath it. Then scrollable content MUST add padding equal to that bar's height, and the last item MUST still be fully visible above it when scrolled to the end.
   - If the screen is NOT scrollable and content is cut off by a bottom bar, that IS a bug. Make it scrollable.
10. Always use `SafeArea` (or `MediaQuery.paddingOf`) for system insets. Support edge-to-edge without content hidden under system bars.
11. Keyboard: forms MUST scroll and keep the focused field visible (screen-level `Scaffold` with `resizeToAvoidBottomInset: true`, scrollable body, `MediaQuery.viewInsetsOf`). The only exception is the tab shell scaffold (see Section 9B-F).
12. Images: always use `AspectRatio` or a constrained size with `BoxFit`. No fixed size that assumes a width. Use `cacheWidth`/`cacheHeight` for large images.
13. Tap targets at least 48x48 dp. Icons paired with text may follow text scale via `IconTheme`.
14. `IntrinsicHeight` / `IntrinsicWidth` only when unavoidable. Never inside long lists.
15. Do not use `Spacer`, or large fixed `SizedBox` heights, for vertical positioning or centering on screens that can scroll or overflow. Use `Center`, `Flexible`, or `SliverFillRemaining`. Small gaps from the spacing scale (`SizedBox(height: AppSpacing.md)`) are fine.

### C. System font size & display size (user settings)
- The app MUST respond to the system text scale. Disabling it (`TextScaler.noScaling`) globally or per screen is forbidden.
- Layouts MUST remain usable (no overflow, no clipped or unreachable content) from text scale **0.85 to 2.0**, and down to **320 dp** width. The layout itself must survive this. Do NOT rely on the clamp below to make it pass, and tests MUST render WITHOUT the clamp.
- Set ONE global clamp in `MaterialApp.builder` (single place only, never per screen) as a runtime safety net:
```dart
builder: (context, child) {
  final mq = MediaQuery.of(context);
  return MediaQuery(
    data: mq.copyWith(
      textScaler: mq.textScaler.clamp(minScaleFactor: 0.85, maxScaleFactor: 1.5),
    ),
    child: child!,
  );
},
```
- Max clamp value comes from the Decision Record (default 1.5).
- Fixed-size UI (bottom nav labels, tab bars, small badges) may use a tighter local clamp through ONE shared helper widget in `core/responsive/`. Never copy-paste local clamps. A clamp is not "disabling" text scaling.
- Respect `MediaQuery.boldText`: bold text is wider, do not assume widths.
- Never use deprecated `textScaleFactor`. Use `TextScaler`.

### D. Adaptive layout (breakpoints)
Use window size classes based on the width available to the widget (`LayoutBuilder` / `MediaQuery.sizeOf`), not device type or orientation alone:
- Compact: width < 600 dp (phones)
- Medium: 600 to 839 dp (large landscape phones, foldables, small tablets)
- Expanded: width >= 840 dp (tablets, desktop, web)

Rules:
- Define breakpoints ONCE in `core/responsive/`. No scattered magic numbers.
- Within Compact, ONE flexible layout. No per-brand or per-model layouts. Only small tweaks (padding, column count).
- If tablet/desktop/web is supported (Decision Record): constrain max content width (about 600 to 840 dp) and use multi-column or master-detail. Do not just stretch the phone UI.
- Always handle size changes (split-screen, foldable, window resize). Never cache screen size in `initState`.
- Even if portrait is locked, the UI must survive small windows and split-screen.

### E. Localization, RTL, content length
- Layouts MUST survive text about 40 percent longer than English.
- Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `TextAlign.start/end` (not left/right).
- Treat all user-generated content (names, titles, addresses, descriptions) as unbounded: bound it per rule B.5, and test very long strings, very short strings, emoji, and non-Latin scripts.
- Use `intl` for numbers, prices, dates. Reserve flexible width for them.

### F. Other scenarios to always consider
- Very small phones (320x568), very large phones (430+), tablets, foldables (folded and unfolded), desktop windows (if supported).
- Landscape (if not locked): vertical space is tiny, so content must scroll and headers must not be fixed tall.
- Display cutouts and rounded corners: no tappable items at the extreme edges.
- Dark mode and high contrast: colors from theme, check contrast.
- Reduce motion (`MediaQuery.disableAnimations`): UI must be understandable without animation. Shimmer and decorative animations stop or render static.
- Loading (including skeletons), error, and empty states MUST also be tested at large text scale (they often overflow).
- Dialogs, bottom sheets, dropdowns, snackbars: scrollable or height-constrained at large text scale. `AlertDialog` content MUST be scrollable.
- Buttons: allow multi-line labels. Use `minimumSize`, not `fixedSize`.
- `AppBar` / `NavigationBar` labels: verify no clipping at large text scale, shorten labels if needed.
- Bundle the app font as an asset. Do not depend on system font metrics.
- Test both Android and iOS: default fonts and safe areas differ.

### G. Mandatory verification for every UI change
Before saying a UI task is done, check the screen in this matrix (emulator, widget/golden test, or `device_preview` only if that package is already approved):
- Sizes (dp): 320x568, 360x640, 393x852, 412x915 (+ 600x960 if tablets/foldables are supported)
- Text scale: 0.85, 1.0, 1.3, 2.0 (without the global clamp)
- At least one run with long text / long user content (+ RTL if supported)
- No `RenderFlex overflowed` errors in the debug console. Any overflow is a bug.
- Scroll to the end on the shortest size: last item fully visible above bottom nav / FAB.
- Keyboard does not hide the focused field.

Test pattern (wrap `TargetScreen` with the project's providers and localization as needed):
```dart
Widget testApp(Widget home, double scale) => MaterialApp(
      // No global clamp on purpose: the layout itself must survive 2.0.
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home,
    );

testWidgets('Screen has no overflow across sizes and text scales', (tester) async {
  addTearDown(tester.view.reset);
  for (final size in const [Size(320, 568), Size(360, 640), Size(412, 915)]) {
    for (final scale in const [0.85, 1.0, 1.3, 2.0]) {
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      await tester.pumpWidget(testApp(const TargetScreen(), scale));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  }
});
```
If you cannot run an emulator or test, say so clearly in your report. Do NOT claim the UI is responsive without verification.

### H. Anti-patterns (never do these)
- `Container(height: 120, child: Text(...))`
- Font size scaled by screen width (for example `fontSize: 14.sp` where `.sp` follows width)
- `Row(children: [Text(long), Text(long)])` without `Expanded`/`Flexible`
- `MediaQuery.of(context).size.width * 0.5` as a general-purpose width
- Text and image in a `Stack` with hardcoded `left`/`top`
- `Spacer()` in a non-scrollable column that can overflow
- Disabling text scaling to hide overflow
- Fixing a layout only for the one device or screenshot being discussed

---

## 9B. Navigation & Persistent Bottom Navigation (MUST follow for every screen)

> Goal: the user always knows where they are. Drilling into nested screens inside a tab MUST keep the bottom nav visible and the selected tab unchanged. Screens that need full focus hide it. The experience MUST never flicker, jump, lose state, or break the back button.
> Section 9C (paths for every screen, dialog, and bottom sheet, and deep links) builds on this section. Read both.

### A. Core model
1. ONE tab shell at the root holds the bottom nav (`NavigationBar` / `BottomNavigationBar`) and nothing else. Tabs come from the Decision Record (max 5).
2. Each tab has its OWN navigation stack. Opening a card, detail, sub-list, or sub-sub-screen inside a tab pushes onto THAT tab's stack. The bottom nav stays and the selected index never changes.
3. Switching tabs preserves each tab's stack, scroll position, and entered form data. Do NOT rebuild or refetch a tab just because the user switched back to it.
4. Tapping the already-selected tab pops that tab to its root. If it is already at root, scroll its main list to top.
5. A screen NEVER builds its own bottom nav bar. Only the shell does.
6. Routing is `go_router`: use `StatefulShellRoute.indexedStack` with one `StatefulShellBranch` per tab. Never hand-roll tab navigation next to the router.

### B. The `showBottomNav` flag (default `true`)
- Every screen route is registered through ONE helper, `appRoute` in `core/navigation/`, with a `showBottomNav` parameter. Default is `true`. (Screens with in-page tabs use `appTabRoutes`, which builds on `appRoute`. Dialogs, bottom sheets, and drawers use the modal helpers in Section 9C-E.)
- `true`: the screen lives inside its tab's stack and the nav bar stays visible.
- `false`: the screen opens on the ROOT navigator above the shell. The shell and all tab state stay alive underneath. Back returns to the exact previous tab, stack, and scroll position.
- Children of a `showBottomNav: false` route MUST also be on the root navigator (`showBottomNav: false`, or a modal route). A route can never bring the nav bar back under a full-screen parent. The helper asserts this.
- Full-screen dialogs (slide-up screens with a close button) are screens: `appRoute(showBottomNav: false, fullscreenDialog: true)`.
- Only auth, onboarding, and splash are top-level routes outside the shell (plus the `errorBuilder` page). Register them through the same helper with `showBottomNav: false` for clarity. Every other route lives under a tab branch (Section 9C-C).
- The flag is decided per route in the route table. It is NOT toggled at runtime with `setState`, `Visibility`, `Offstage`, or an animation controller. Runtime hiding causes flicker, layout jumps, and rebuilds.

`go_router` reference:
```dart
final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRoute appRoute({
  required String path,
  String? name,
  required GoRouterWidgetBuilder builder,
  bool showBottomNav = true,
  bool fullscreenDialog = false,
  List<RouteBase> routes = const [],
}) {
  assert(!fullscreenDialog || !showBottomNav, 'A full-screen dialog always hides the nav bar.');
  assert(
    showBottomNav ||
        routes.every((r) => r is GoRoute && r.parentNavigatorKey == rootNavigatorKey),
    'Children of a showBottomNav: false route must also use the root navigator.',
  );
  return GoRoute(
    path: path,
    name: name,
    parentNavigatorKey: showBottomNav ? null : rootNavigatorKey,
    pageBuilder: (context, state) => MaterialPage<Object?>(
      key: state.pageKey,
      fullscreenDialog: fullscreenDialog,
      child: builder(context, state),
    ),
    routes: routes,
  );
}
```
Usage (the compose screen is nested under the details screen, so a deep link rebuilds Items → Item → Compose):
```dart
appRoute(
  path: AppPaths.items,
  builder: (_, __) => const ItemsPage(),
  routes: [
    appRoute(
      path: ':itemId',
      // Non-null: guaranteed by the route pattern.
      builder: (_, s) => ItemDetailsPage(itemId: s.pathParameters['itemId']!),
      routes: [
        appRoute(
          path: 'compose',
          showBottomNav: false,
          builder: (_, s) => ComposePage(itemId: s.pathParameters['itemId']!),
        ),
      ],
    ),
  ],
),
```
Shell reference:
```dart
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
        // Tabs and order come from the Decision Record.
        // Labels come from localization (so this list is not const).
        destinations: [/* NavigationDestination(icon: ..., label: l10n.xxx) */],
      ),
    );
  }
}
```

### C. Which screens hide the bottom nav
Default is SHOW (`true`). Set `showBottomNav: false` only when the screen needs the user's full focus or has its own bottom controls. Typical cases:
- Text-input-centered flows: a conversation / chat view, message or post composer, long forms and multi-step wizards. (The list of conversations is a tab root and keeps the nav bar. Only the open conversation hides it.)
- Immersive content: full-screen media player, camera, scanner, image/video viewer, map navigation mode
- Transactional flows: checkout, payment, confirmation steps
- Screens with their own persistent bottom action bar (sticky primary button), where two bottom bars would clutter the UI
- Auth, onboarding, splash (these live OUTSIDE the shell)

Final list for this project: Depend on Project Scope (Decision Record). If unsure for a new screen, ASK the user. Do not guess. Keep every `showBottomNav: false` route documented in the Decision Record list.

Dialogs, bottom sheets, and drawers are modal routes on the root navigator (Section 9C-E). They always cover the nav bar.

### D. Navigation calls
- All locations come from `AppPaths` (Section 9C-C). No hardcoded route strings in widgets.
- Within the same tab: `context.push(...)` to a sub-route of the current screen (or to the same route with different parameters, for example a related item from an item's details), so the tab stack grows and back pops one level.
- Jumping to a destination in another tab (quick actions), a notification tap, or a link: `context.go(...)` / `router.go(...)` to the FULL path of the target. The router switches to the correct tab, builds its stack, and the nav bar highlights that tab. Never fake it by pushing a copy of the screen onto the current tab. (A screen deliberately mounted under several tabs per Section 9C-C rule 5 is not a copy.)
- Dialogs, bottom sheets, and drawers: `context.push(...)` to their modal route (Section 9C-E).
- In-page tab switches and linkable view-state updates (search text, filters, sort, pager item, modal step): `context.replace(...)` (Section 9C-D), so no back-history entry is added.
- Close and back buttons call `context.pop()` when `context.canPop()` is true, otherwise `context.go(...)` to the parent path. Never assume a page beneath.
- MUST NOT use `Navigator.push(MaterialPageRoute(...))`, `Navigator.of(context, rootNavigator: true)`, or `show*` modal functions next to the router. Use the router's API only.
- Pass IDs in the path and optional linkable state in query parameters. Never pass data through `extra` (Section 9C-C).
- Every screen, dialog, and bottom sheet has its own path (Section 9C), so cold-start and warm-start links open the correct tab and stack.
- Auth redirects live in ONE central `redirect` (with `refreshListenable`). Never check login state inside individual screens.
- Provide an error/not-found page (`errorBuilder`).

### E. Back behaviour
- Inside a tab: back pops one level of that tab's stack.
- At a non-first tab root: behaviour from the Decision Record (default: go to the first tab, and exit on the next back). Implement with `PopScope` in the shell. Check the project's Flutter version for the current `PopScope` callback signature (do not use the deprecated `WillPopScope`).
- At a full-screen (`showBottomNav: false`) route: back returns to the exact screen and tab it was opened from.
- A dialog, bottom sheet, or drawer: back closes it and returns to the screen beneath it.
- In-page tab switches add no back history: back leaves the screen from whichever in-page tab is selected (Section 9C-D).
- A deep-linked stack pops exactly like an in-app stack (Section 9C-G): one level per back, through every parent, to the tab root, then the rule above.
- iOS edge-swipe back MUST work on every pushed screen. Do not block it without a reason.

### F. UX requirements (strict, a violation is a bug)
- Nav bar MUST NOT flicker, shift, resize, or re-animate on its own when drilling down inside a tab or when going back.
- Full-screen routes open above the shell with the platform's standard transition. The nav bar MUST NOT animate, resize, or disappear separately from that transition, and it MUST be fully covered once the transition completes. On back, the nav bar reappears exactly as it was.
- Selected tab MUST match the screen the user sees at all times, including after deep links, notification taps, and back navigation.
- Tab switching MUST feel instant: no full-page re-fetch spinner when returning to a visited tab (use cached state). Refresh only by explicit pull-to-refresh or stale-data rules. Tab switch animation: none or a subtle fade.
- Keyboard: the nav bar MUST stay hidden behind the keyboard and MUST NOT float above it. If the shell causes this, set `resizeToAvoidBottomInset: false` on the SHELL scaffold only, then verify inner screens (which keep `resizeToAvoidBottomInset: true`) keep the focused field visible with no extra gap. Prefer `showBottomNav: false` for screens centered on text input.
- Max 5 tabs. Labels short, fit at text scale 2.0 (Section 9A), icons plus labels, touch targets at least 48 dp, `Semantics` labels, selected state not communicated by color alone.
- Badges (unread counts, etc.) come from state management through the shared destination widget, never per screen.
- Tablet / Expanded width (if supported): swap the bottom nav for a `NavigationRail` / adaptive scaffold using the SAME shell and branches. Do not duplicate navigation logic.
- Inside the shell, the body already ends above the nav bar. Do NOT add the nav bar height as extra padding, except for a translucent bar with `extendBody: true` (see 9A-B rule 9).
- Keep tab pages light at first build so the first visit to each tab is fast. Initialize data through state management, not in `build()`.

### G. Mandatory verification for navigation changes
Check on emulator/device (or widget/integration test) and report:
1. Select each tab, drill down at least 3 levels: nav bar stays, selected tab never changes.
2. Switch tabs and come back: stack, scroll position, and entered input are preserved.
3. Re-tap the selected tab: pops to root, then scrolls to top.
4. Open a `showBottomNav: false` screen: nav bar is covered with no separate flicker. Back returns to the exact previous tab, stack, and scroll.
5. Android back and iOS swipe-back behave as specified in Section E at every level.
6. Deep link / notification: cold start and app in background both land on the correct tab and stack with the correct nav highlight (full checks in Section 9C-H).
7. Keyboard open on a tab screen and on a full-screen route: no nav bar floating above the keyboard, no gaps, no hidden field.
8. Text scale 2.0 and 320 dp width: tab labels do not clip or overflow.
9. Rotation / window resize (if supported): selected tab and stacks survive.
If something cannot be verified, say so. Do NOT claim the navigation works without verification.

### H. Anti-patterns (never do these)
- Building a `BottomNavigationBar` inside individual screens
- Hiding the nav bar with a runtime boolean, `Visibility`, `Offstage`, or animation
- Using `Navigator.push` / `MaterialPageRoute` next to the router
- Pushing a duplicate screen onto the wrong tab to "simulate" cross-tab navigation
- Full-screen screens registered inside a tab with the nav bar still showing
- Rebuilding or refetching a tab on every tab switch
- Hardcoded route strings, hardcoded tab labels
- Login checks inside screens instead of the central redirect
- More than 5 tabs, or tabs whose labels clip at large text scale

---

## 9C. Route-Addressable Navigation & Deep Links (MUST follow for every tab, screen, dialog, bottom sheet, and drawer)

> Goal: URL-first navigation, like a well-built web app. Everything the user can be taken to is addressable. Every bottom-nav tab, screen, in-page tab, dialog, bottom sheet, and drawer has its own path in ONE route tree, and linkable view state (search text, filters, sort, pager item, modal step) lives in query parameters. Any of them can be opened directly, from any place in the app, a push notification, or a link, at any nesting depth, with every parent screen already built beneath it. The user never sees the intermediate levels. Back pops one level at a time to the tab root, then follows Section 9B-E (by default ending on the first tab, home).
> How deep the nesting goes: Depend on Project Scope. These rules apply at every depth.

### A. Core principles
1. The route tree IS the app's screen hierarchy. If the user drills into screen B from screen A inside the same tab, B is a sub-route of A, and B's path starts with A's path. A screen reached by a cross-tab jump keeps its place in its own owner tab's hierarchy (C.5). Re-opening the same route with different parameters (for example a related item) is pushed on top without nesting (9B-D).
2. A location (path + query) alone MUST be enough to rebuild the whole UI state that matters: the selected bottom-nav tab, the stack, the selected in-page tab, any open dialog, sheet, or drawer, and the linkable view state. Every page and modal loads its own data from its path and query parameters.
3. The same location gives the same result whether the user tapped through the app or arrived from a notification or link. Any code can navigate anywhere with `context.go` / `router.go` and a location from `AppPaths`.
4. ONE `GoRouter` instance for the whole app: created once at startup (DI singleton) with `navigatorKey: rootNavigatorKey`, never inside `build()`. Code without a `BuildContext` (notification handlers) navigates through this instance.
5. If Web is a platform (Decision Record), set `GoRouter.optionURLReflectsImperativeAPIs = true` once, before the router is created, so the browser URL also follows `push` and `replace`.
6. Screen-view analytics (if used) are logged once, centrally, from route changes, using the route template (`GoRouterState.fullPath`, for example `/services/:serviceId`). Never raw IDs, never per screen.

### B. What is addressable
Own path (no exceptions for "small" ones):
- Every bottom-nav tab root (9B-A)
- Every screen: details, sub-lists, forms, full-screen flows, full-screen dialogs, search screens, and every step of a multi-step flow (D.3)
- Every in-page tab: `TabBar` tabs, and segmented controls or chips that switch whole content panes (D.1)
- Every dialog: alert, confirmation, input dialog
- Every modal bottom sheet and action sheet (Material or Cupertino)
- Every drawer and end drawer (E.7)
- Every modally presented picker (date, time, country, filter, sort). For date and time, put Flutter's `DatePickerDialog` / `TimePickerDialog` (or a custom picker) inside a modal route.

Query parameter on the current path (linkable view state, D.4):
- Search text, active filters and sort, the selected item of a pager or gallery, and the current step inside a multi-step dialog or sheet (E.6). Other view state (expanded sections, scroll position) only when the user or product asks for it.

Never addressable (transient feedback, or anchored to a widget, so a link has nothing to open):
- Snackbars, toasts, banners (feedback helpers, Section 8)
- Tooltips, anchored menus (`PopupMenuButton`, `DropdownMenu`, `MenuAnchor`), autocomplete overlays. If a menu's choices must be linkable, design it as a bottom sheet route instead.
- In-button loaders, skeletons, and the approved blocking overlay (Section 8; build it with `Overlay` / `Stack` in `core/widgets/`, never with a dialog route or `showDialog`)
- System UI opened by plugins: share sheet, image/file pickers, permission prompts
- Permanently visible navigation on wide layouts (a `NavigationRail` or a permanent drawer is layout, not a route)

If you are unsure whether something needs a path, it needs one.

### C. Route tree & path rules
1. Path segments are lowercase kebab-case (`/services/:serviceId/reviews/filter`). Top-level and tab-root paths start with `/`. Sub-route paths are relative (no leading `/`). No trailing `/`.
2. Path parameters carry IDs only. Parameter names MUST be unique within a full path (`:serviceId`, `:reviewId`; never two `:id`).
3. Every route a signed-in user can reach is nested under a tab branch (Section 9B). Use `showBottomNav: false` where the nav bar must hide. Only auth, onboarding, and splash are top-level. This guarantees that back from any deep-linked screen ends at a tab root and never exits the app from a deep screen.
4. Dialog, sheet, and drawer routes are sub-routes of the screen that owns them, never top-level, so a link always shows the correct screen behind the modal.
5. A screen or modal used from several places: write ONE route-builder function (for example `GoRoute reportSheetRoute()`, built with `appRoute` / `appSheetRoute` inside) and mount it under each owner. Each mount has its own full path. A screen belongs to ONE owner tab by default, and cross-tab jumps use `go` (9B-D). Mount a screen under several tabs only when the design says it opens inside the current tab (for example a user profile opened from any tab), and state that decision in the plan. The deep link resolver (F) uses one canonical mount.
6. When a literal segment and a parameter compete at the same level (`search` vs `:serviceId`), declare the literal route FIRST. The route table test (H.1) covers it.
7. Every location comes from `AppPaths` in `core/navigation/` (or `go_router_builder` typed routes if the Decision Record chooses them). No path string outside `core/navigation/`. Builders encode path parameter values with `Uri.encodeComponent` (go_router decodes them) and add query parameters with `Uri(path: ..., queryParameters: ...)`, never by string concatenation.
8. Route `name`s are optional. If used, they MUST be globally unique, so a route mounted in several places gets a different name per mount, or no name.
9. MUST NOT pass data through `extra`: it is lost on cold start, deep links, and web refresh. Pass IDs. The target loads its data through state management (showing an already-cached value instantly is fine).
10. Children of a `showBottomNav: false` route are on the root navigator as well (9B-B).
11. Access rules (roles, feature flags, required onboarding, prerequisites of a later step) live in route-level `redirect`s on the route itself, next to the central auth `redirect` (9B-D). Never inside pages.

`AppPaths` reference:
```dart
enum ServiceTab {
  overview('overview'),
  reviews('reviews');

  const ServiceTab(this.segment);
  final String segment;
}

abstract final class AppPaths {
  static const home = '/home';
  static const homeMenu = '$home/menu'; // drawer
  static const services = '/services';
  static const messages = '/messages';

  static String servicesSearch({String query = ''}) => Uri(
        path: '$services/search',
        queryParameters: query.isEmpty ? null : {'q': query},
      ).toString();
  // The bare service path redirects to its default (first) tab.
  static String service(String serviceId) => '$services/${Uri.encodeComponent(serviceId)}';
  static String serviceTab(String serviceId, ServiceTab tab) =>
      '${service(serviceId)}/${tab.segment}';
  static String serviceDelete(String serviceId) =>
      '${serviceTab(serviceId, ServiceTab.overview)}/delete';
  static String serviceReviewsFilter(String serviceId) =>
      '${serviceTab(serviceId, ServiceTab.reviews)}/filter';
  static String chat(String chatId) => '$messages/chat/${Uri.encodeComponent(chatId)}';
}
```
Route tree reference (one bottom-nav tab branch):
```dart
StatefulShellBranch(
  routes: [
    appRoute(
      path: AppPaths.services, // bottom-nav tab root
      builder: (_, __) => const ServicesPage(),
      routes: [
        appRoute(
          path: 'search', // literal declared before the :serviceId parameter (C.6)
          builder: (_, s) => ServicesSearchPage(query: s.uri.queryParameters['q'] ?? ''),
        ),
        ...appTabRoutes(
          path: ':serviceId',
          // Non-null: guaranteed by the route pattern (same below).
          builder: (_, s, tabIndex) => ServiceDetailsPage(
            serviceId: s.pathParameters['serviceId']!,
            tab: ServiceTab.values[tabIndex],
          ),
          tabs: [
            // Same order as ServiceTab.values.
            AppTab(ServiceTab.overview.segment, routes: [
              appDialogRoute(
                path: 'delete',
                builder: (_, s) => DeleteServiceDialog(serviceId: s.pathParameters['serviceId']!),
              ),
            ]),
            AppTab(ServiceTab.reviews.segment, routes: [
              appSheetRoute(
                path: 'filter',
                builder: (_, s) => ReviewFilterSheet(serviceId: s.pathParameters['serviceId']!),
              ),
            ]),
          ],
        ),
      ],
    ),
  ],
),
```
`router.go(AppPaths.serviceReviewsFilter('42'))` builds Services → Service 42 (on its Reviews tab) → Filter sheet, with the Services bottom-nav tab selected. `router.go(AppPaths.service('42'))` opens Service 42 on its Overview tab.

### D. In-page tabs, multi-step flows, search & view state
1. In-page tabs (`TabBar`, segmented controls or chips that switch whole content panes): ONE host screen, ONE path per tab, registered with `appTabRoutes` (below). The bare host path redirects to the first (default) tab. Each tab's drill-down routes are sub-routes of that tab's path, so back from a detail returns to the same tab.
2. Switching in-page tabs (tap or swipe) calls `context.replace(AppPaths.xTab(...))`. `replace` reuses the page key: the host keeps its state, no page transition plays, and no back-history entry is added (back leaves the screen and does not step through tabs). The host syncs its `TabController` from the route in `didUpdateWidget`, and calls `replace` only when the index actually changed (no loops). Each tab keeps its scroll position while the host is alive (keep-alive).
3. Multi-step flows (checkout, long forms, wizards): every step is its own screen route, a sub-route of the previous step, opened with `context.push`, so back walks the steps. A route-level `redirect` (C.11) sends a link for a later step to the first incomplete step. Step data lives in state management as a draft, never in `extra`.
4. Linkable view state (B) lives in query parameters on the current path, for example `?q=` for search text, filter and sort keys, `?item=` for a pager. Update it with `context.replace(...)` (debounce text input, Section 5), so the location always matches the screen without adding back history. On open, the page restores the state from its query parameters, with safe defaults for missing or invalid values.
5. Search is a screen route with its text in `?q=`. Never use `showSearch` (it bypasses the router).

Reference:
```dart
/// One in-page tab: its path segment and the routes drilled into from it.
class AppTab {
  const AppTab(this.segment, {this.routes = const []});
  final String segment;
  final List<RouteBase> routes;
}

/// In-page tabs with one path per tab. tabs.first is the default tab.
/// Switch tabs with context.replace so the host page is reused (no transition, no back entry).
List<RouteBase> appTabRoutes({
  required String path,
  required List<AppTab> tabs,
  required Widget Function(BuildContext context, GoRouterState state, int tabIndex) builder,
  bool showBottomNav = true,
}) {
  return [
    // The bare host path opens the default tab and keeps any query parameters.
    GoRoute(
      path: path,
      redirect: (context, state) =>
          state.uri.replace(path: '${state.uri.path}/${tabs.first.segment}').toString(),
    ),
    for (final (index, tab) in tabs.indexed)
      appRoute(
        path: '$path/${tab.segment}',
        showBottomNav: showBottomNav,
        builder: (context, state) => builder(context, state, index),
        routes: tab.routes,
      ),
  ];
}
```

### E. Modal routes (dialogs, bottom sheets, drawers)
1. Modal routes are created ONLY through `appDialogRoute` / `appSheetRoute` / `appDrawerRoute` in `core/navigation/`. For "strict Material + Cupertino", add one equivalent action-sheet helper there using `CupertinoModalPopupRoute`. Modal routes always use the root navigator, so they cover the nav bar.
2. MUST NOT call `showDialog`, `showAdaptiveDialog`, `showModalBottomSheet`, `showCupertinoModalPopup`, `showGeneralDialog`, `showDatePicker`, `showTimePicker`, or `showSearch`, and MUST NOT use `Scaffold.drawer`, `Scaffold.endDrawer`, or `ScaffoldState.openDrawer`. The page classes below are the only place that creates dialog, sheet, and drawer routes.
3. Open in-app with `final result = await context.push<T>(AppPaths.x(...));`, then check `context.mounted`. Close with `context.pop(result)`. Barrier tap, back, and swipe-down close with `null`. Callers MUST handle `null`.
4. Every modal MUST work standalone, because a link opens it with no awaiting caller. It reads its IDs from the path, loads what it needs, and performs its action (submit, delete, apply filter) through state management. The returned result is only a convenience for in-app callers. Never pass callbacks or objects into a modal.
5. A modal whose only job is returning a value to an in-progress form (for example a color picker) still has a path, but is NOT added to the deep link allow-list (F).
6. Multi-step content inside ONE dialog or sheet (for example "choose plan" → "confirm"): one modal route, the current step in a `?step=` query parameter (default: first step), switched with `context.replace` so the same modal stays open without re-animating. The modal shows its own back control between steps. System back closes the modal. A link to a later step falls back to the first incomplete step.
7. Drawers: a start or end drawer is a route (`appDrawerRoute`) mounted under the screen that shows the menu button (through one shared route-builder when several screens show it, C.5). Open it with `context.push(AppPaths.xMenu)`. It closes on back, scrim tap, and a swipe toward its edge (handled once in the shared drawer widget). Drawer destinations use `context.go(fullPath)`, which also removes the drawer. Modals opened from the drawer (for example a logout confirmation) are sub-routes of the drawer route. Where the drawer is permanently visible on wide layouts (if supported), it is layout, and its path redirects to the owning screen.
8. Non-dismissible modals (rare, critical) set `barrierDismissible: false` / `isDismissible: false` and MUST still offer an explicit cancel or close action.
9. Content uses shared `core/widgets/` content widgets and obeys 9A (scrollable at text scale 2.0, safe area, keyboard).
10. Custom page classes MUST read their child from the CURRENT page (`route.settings`), not from a value captured when the route was created. Otherwise `context.replace` (new step or query) would keep showing old content.

Reference:
```dart
/// A dialog presented as a route: Cupertino dialog route on iOS/macOS, Material elsewhere.
class DialogPage<T> extends Page<T> {
  const DialogPage({required this.child, this.barrierDismissible = true, super.key});
  final Widget child;
  final bool barrierDismissible;

  @override
  Route<T> createRoute(BuildContext context) {
    final platform = Theme.of(context).platform;
    final isApple = platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
    late final ModalRoute<T> route;
    // Read the child from the current page so `replace` updates the content (E.10).
    Widget currentChild(BuildContext _) => (route.settings as DialogPage<T>).child;
    route = isApple
        ? CupertinoDialogRoute<T>(
            context: context,
            settings: this,
            barrierDismissible: barrierDismissible,
            builder: currentChild,
          )
        : DialogRoute<T>(
            context: context,
            settings: this,
            barrierDismissible: barrierDismissible,
            builder: currentChild,
          );
    return route;
  }
}

/// A modal bottom sheet presented as a route.
class BottomSheetPage<T> extends Page<T> {
  const BottomSheetPage({required this.child, this.isDismissible = true, super.key});
  final Widget child;
  final bool isDismissible;

  @override
  Route<T> createRoute(BuildContext context) {
    late final ModalBottomSheetRoute<T> route;
    route = ModalBottomSheetRoute<T>(
      settings: this,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: isDismissible,
      enableDrag: isDismissible,
      builder: (_) => (route.settings as BottomSheetPage<T>).child,
    );
    return route;
  }
}

/// A drawer presented as a route, sliding in from the start (or end) edge. RTL-aware.
class DrawerPage<T> extends Page<T> {
  const DrawerPage({required this.child, this.fromEnd = false, super.key});
  final Widget child; // the shared app drawer widget (built on `Drawer`)
  final bool fromEnd;

  @override
  Route<T> createRoute(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final fromLeft = fromEnd == isRtl; // start = left in LTR, right in RTL
    late final RawDialogRoute<T> route;
    route = RawDialogRoute<T>(
      settings: this,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Theme.of(context).drawerTheme.scrimColor, // token set in core/theme
      transitionDuration: AppMotion.drawer, // motion token from core/theme
      pageBuilder: (_, __, ___) => Align(
        alignment: fromLeft ? Alignment.centerLeft : Alignment.centerRight,
        child: (route.settings as DrawerPage<T>).child,
      ),
      transitionBuilder: (_, animation, __, page) => SlideTransition(
        position: Tween<Offset>(begin: Offset(fromLeft ? -1 : 1, 0), end: Offset.zero)
            .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
        child: page,
      ),
    );
    return route;
  }
}

GoRoute appDialogRoute({
  required String path,
  required GoRouterWidgetBuilder builder,
  bool barrierDismissible = true,
  List<RouteBase> routes = const [],
}) {
  return GoRoute(
    path: path,
    parentNavigatorKey: rootNavigatorKey,
    pageBuilder: (context, state) => DialogPage<Object?>(
      key: state.pageKey,
      barrierDismissible: barrierDismissible,
      child: builder(context, state),
    ),
    routes: routes,
  );
}

GoRoute appSheetRoute({
  required String path,
  required GoRouterWidgetBuilder builder,
  bool isDismissible = true,
  List<RouteBase> routes = const [],
}) {
  return GoRoute(
    path: path,
    parentNavigatorKey: rootNavigatorKey,
    pageBuilder: (context, state) => BottomSheetPage<Object?>(
      key: state.pageKey,
      isDismissible: isDismissible,
      child: builder(context, state),
    ),
    routes: routes,
  );
}

GoRoute appDrawerRoute({
  required String path,
  required GoRouterWidgetBuilder builder,
  bool fromEnd = false,
  List<RouteBase> routes = const [],
}) {
  return GoRoute(
    path: path,
    parentNavigatorKey: rootNavigatorKey,
    pageBuilder: (context, state) => DrawerPage<Object?>(
      key: state.pageKey,
      fromEnd: fromEnd,
      child: builder(context, state),
    ),
    routes: routes,
  );
}
```
Check these constructors against the project's Flutter and go_router versions before first use.

### F. Deep links & push notifications
1. ONE resolver in `core/navigation/` maps a notification payload to a location. It uses an explicit allow-list of payload `type`s, validates every ID, and returns `null` for anything unknown or malformed. A `null` result navigates nowhere (on cold start the app opens at `AppPaths.home`). Never navigate to a raw path taken from a payload.
2. Notification taps ALWAYS use `router.go(location)`, never `push`. `go` replaces the target tab's stack with the full hierarchy, and other tabs keep their stacks.
3. Handle all three app states through the same resolver:
   - Terminated (cold start): read the launch payload in `bootstrap` BEFORE the router is created and pass the resolved location as `initialLocation`. The app opens directly on the target: no home-screen flash, no delayed second navigation.
   - Background: the provider's "notification opened" stream → `router.go(location)`.
   - Foreground: show an in-app or local notification. Its tap callback → `router.go(location)`. Never navigate without a tap.
4. Auth: the central `redirect` (9B-D) sends a signed-out user to login and keeps the intended location in a `from` query parameter. After sign-in, `go` to `from` only if it is an internal path (starts with a single `/`) that matches the route tree. Otherwise go to `AppPaths.home`. An in-app splash route, if any, forwards to the pending location the same way, never to a hardcoded home.
5. Stale or invalid IDs (deleted item, no access): the target page or modal shows its not-found / error state with a way back. Never crash, never a blank screen.
6. Draft safety: screens with long user input keep their draft in state management, so a `go` from a notification tap never silently loses input.
7. External links (custom scheme, App Links, Universal Links): Depend on Project Scope (Decision Record). When used, links use the SAME paths as `AppPaths`. go_router matches them against the route tree, unknown paths land on the `errorBuilder` page, and the central `redirect` still applies auth.
8. Provider-specific code (FCM, OneSignal, local notifications) lives behind one notification service in the data layer. The resolver only sees plain payload data.

Reference:
```dart
/// Allow-listed payload -> location. Returns null for anything unknown or malformed.
String? resolveDeepLink(Map<String, Object?> data) {
  final id = data['id'];
  if (id is! String || id.isEmpty) return null;
  return switch (data['type']) {
    'chat' => AppPaths.chat(id), // /messages/chat/:chatId (nav hidden, back -> messages list)
    'service_reviews' => AppPaths.serviceTab(id, ServiceTab.reviews),
    'review_filter' => AppPaths.serviceReviewsFilter(id),
    _ => null,
  };
}

// bootstrap, before the router exists (cold start):
final launchData = await notificationService.launchPayload();
final router = createRouter(
  initialLocation: resolveDeepLink(launchData ?? const {}) ?? AppPaths.home,
);

// background and foreground taps:
notificationService.onTap.listen((data) {
  final location = resolveDeepLink(data);
  if (location != null) router.go(location);
});
```

### G. UX requirements (strict, a violation is a bug)
- A deep link lands with at most ONE transition (none on cold start). Intermediate parents MUST NOT flash, animate in sequence, or appear one by one. MUST NOT fake deep links with chained `push` calls, `Future.delayed`, or post-frame callbacks.
- Parent pages under a deep-linked target are built offstage and start loading their own data, so going back shows them ready or with their skeleton, never empty. Keep their first build light (Section 10).
- Offstage pages MUST NOT trigger navigation, dialogs, or snackbars on their own (for example "open a dialog when data loads"). Side-effect navigation runs only while the page is the current route (`ModalRoute.of(context)?.isCurrent == true`).
- Back from a deep-linked target pops exactly like an in-app stack: one level per back, every parent in order, to the tab root, then Section 9B-E.
- Selected bottom-nav tab, selected in-page tab, and nav bar visibility match the location immediately (9B-F).
- In-page tab switches, query updates, and modal step changes play no page transition, keep the host's state, and add no back-history entries.
- The drawer slides in from the correct edge (RTL-aware) over a scrim, and closes with back, scrim tap, and swipe.
- Opening the same notification again while already on that location MUST NOT stack duplicates (`go` guarantees this, `push` does not).

### H. Mandatory verification for routing changes
1. Route table test: `go` to every registered path (with sample parameters, including every in-page tab and the bare host path). The expected page, tab, or modal shows, with no exception and no "no routes for location" error. Literal segments (`search`) are not captured by a sibling parameter.
2. For every allow-listed deep link, cold start (`initialLocation`) and warm start (app running on another tab): target shown, every parent present beneath it (`find.byType(ParentPage, skipOffstage: false)`), correct bottom-nav tab and in-page tab selected, correct nav bar visibility.
3. Back from each deep-linked target pops one level at a time through every parent to the tab root, then follows 9B-E. The app never exits from a deep screen.
4. In-page tabs: tapping and swiping update the location with no back entry and no transition; back from a tab's detail returns to the same tab; scroll position is kept per tab.
5. Dialog, sheet, and drawer routes: in-app `push` returns the result; barrier, back, and swipe return `null` without errors; a standalone open (deep link) performs its action; a `?step=` change updates the content without re-animating.
6. Search, filters, sort, pager: opening a link with query parameters restores that state; invalid values fall back to defaults.
7. Signed-out deep link: login, then land on the original target.
8. Unknown, malformed, or stale payloads: nothing crashes. The resolver returns `null` or the page shows not-found.
9. Every new tab host, dialog, sheet, and drawer passes the 9A-G matrix (text scale 2.0, 320 dp).
If something cannot be verified, say so. Do NOT claim the routing works without verification.

### I. Anti-patterns (never do these)
- `showDialog` / `showAdaptiveDialog` / `showModalBottomSheet` / `showCupertinoModalPopup` / `showGeneralDialog` / `showDatePicker` / `showTimePicker` / `showSearch` called directly
- `Scaffold.drawer` / `Scaffold.endDrawer` / `openDrawer` instead of a drawer route
- In-page tabs driven only by a `TabController`, without a path per tab
- A tab, screen, dialog, sheet, or drawer without its own path
- `push` (or `go`) for in-page tab switches or query updates (use `replace`)
- Flat routes where the hierarchy needs nesting (a deep link would show only the last screen, with nothing beneath it)
- Dialog, sheet, or drawer routes registered top-level, or deep screens registered top-level (back exits the app)
- `push` for notification taps or links
- Chained or delayed navigation to fake a deep link
- Passing data through `extra`, or callbacks into modals
- Custom page classes that capture their child when the route is created (breaks `replace`)
- Path strings outside `core/navigation/`, duplicate route names, duplicate parameter names in one path, a parameter route declared before a competing literal
- Navigating to a raw path from a payload without the resolver's allow-list
- Creating `GoRouter` inside `build()`

---

## 9D. Motion & Micro-Animations (for all new and changed UI)

> A small, subtle, consistent motion set: one curve, a few duration tokens, and six building blocks. Motion supports orientation (what is new, what changed, where I came from), never decoration. Build it in the core layer during bootstrap (Section 2, step 6) unless the Decision Record says "none". Everything below is plain Flutter SDK: do NOT add an animation package (`animations`, `flutter_animate`, `lottie`, ...) without approval (Section 13).

### A. Motion tokens (one file: `core/theme/app_motion.dart`, `AppMotion`)
- ONE curve for every animation: Material 3 emphasized decelerate, `Easing.emphasizedDecelerate` (`Cubic(0.05, 0.7, 0.1, 1.0)`). Reversed motion (back, closing) uses `curve.flipped`.
- Widgets read durations, curves, offsets, and scales from the tokens. No literal `Duration(...)` / `Curves.*` for motion inside screens.

| Token | Value | Used by |
|---|---|---|
| `curve` | `Easing.emphasizedDecelerate` | everything |
| `pageTransition` | 380 ms | page open (push) |
| `pageTransitionReverse` | 250 ms, with `curve.flipped` | page back (pop) |
| `fadeThroughOutgoingFade` | 90 ms | tab / pane switch: old content fades out |
| `fadeThroughIncomingDelay` | 70 ms | tab / pane switch: new content waits |
| `fadeThroughIncomingFade` | 260 ms | tab / pane switch: new content fades in |
| `fadeThroughIncomingScale` | 320 ms, from `fadeThroughStartScale` 0.96 | tab / pane switch: new content grows to 100 % |
| `drawer` | 246 ms | route-based drawer slide (same as `Scaffold.drawer`) |
| `reveal` | 520 ms | first appearance of content |
| `revealStagger` / `revealMaxSteps` | 55 ms / 8 steps | delay between items revealed in the same frame |
| `revealOffsetY` / `revealStartScale` | 32 px / 0.97 | reveal rises 32 px and grows from 97 % |
| `pressedScale` | 0.96 (held at least 110 ms) | press feedback |
| `countUp` | 900 ms | numbers counting up |

```dart
abstract final class AppMotion {
  static const Curve curve = Easing.emphasizedDecelerate;

  static const Duration pageTransition = Duration(milliseconds: 380);
  /// Back is shorter and eased the other way (starts fast, settles), so it
  /// never feels like it hesitates first.
  static const Duration pageTransitionReverse = Duration(milliseconds: 250);

  static const Duration fadeThroughOutgoingFade = Duration(milliseconds: 90);
  static const Duration fadeThroughIncomingDelay = Duration(milliseconds: 70);
  static const Duration fadeThroughIncomingFade = Duration(milliseconds: 260);
  static const Duration fadeThroughIncomingScale = Duration(milliseconds: 320);
  static const double fadeThroughStartScale = 0.96;

  static const Duration drawer = Duration(milliseconds: 246);

  static const Duration reveal = Duration(milliseconds: 520);
  static const Duration revealStagger = Duration(milliseconds: 55);
  static const int revealMaxSteps = 8;
  static const double revealOffsetY = 32;
  static const double revealStartScale = 0.97;

  static const double pressedScale = 0.96;

  static const Duration countUp = Duration(milliseconds: 900);
}
```

### B. The six building blocks (shared widgets in `core/animations/`)
1. **Page transition** (`SlideFadePageTransitionsBuilder`, set once in the theme's `PageTransitionsTheme` for Android and iOS): the new page slides in from 1/3 of the width on the right while fading in; the page below drifts 1/6 of the width to the left while fading out. Open: `pageTransition` with `curve`. Back: `pageTransitionReverse` (`reverseTransitionDuration`) with `CurvedAnimation(reverseCurve: curve.flipped)`, so back starts moving at once. On iOS the builder adds an edge swipe-back that follows the finger 1:1 (linear while dragging); release or a fling decides between finishing the pop and settling back. Route-based dialogs, sheets, and drawers keep their own modal transitions.
2. **Tab switch** (`FadeThroughIndexedStack`, the tab shell's `navigatorContainerBuilder`): Material fade-through (old tab out in 90 ms; new tab waits 70 ms, fades in over 260 ms, grows 96 % → 100 % over 320 ms) while every tab stays mounted, so each tab keeps its stack, scroll position, and input. In-page panes (segmented tabs, chips that swap a whole pane) use the same motion through `FadeThroughSwitcher(index: ..., child: ...)`, which removes the outgoing pane once faded so the page height follows the new pane.
3. **First appearance** (`StaggeredReveal`, or `StaggeredReveal.wrapAll(children)` for a `Column` / `Row` / box `ListView`): the content fades in, rises 32 px, and grows from 97 % over 520 ms. Every reveal mounted in the same frame gets the next 55 ms slot in build order (max 8 slots; `index:` forces a slot). `wrapAll` leaves spacing `SizedBox`es, `Spacer`, `Divider`, and `Flexible` / `Expanded` unwrapped (wrapping a `Flexible` breaks its parent data). Items built because the user is scrolling (lazy list rows) appear at once.
4. **Press feedback** (`PressableScale`): a tappable card shrinks to 96 % while pressed (held at least 110 ms so quick taps are visible) and springs back. It listens with a raw `Listener`, so it never competes with the child's `InkWell` / button / `GestureDetector`, and it cancels as soon as the pointer moves past the touch slop (scrolling never leaves a card shrunk). Mobile only (off on web).
5. **Numbers** (`CountUpText`): the first number in a formatted string counts up from 0 over 900 ms, keeping the prefix and suffix, the decimals, and the thousands separators (`"$1,250.50"`, `"12 jobs"`, `"4.8"`). When the value changes later, it counts from the old value. Strings without a number render as-is. Use it for summary figures (balances, counts), not for every number.
6. **Content swaps inside a screen**: a section that switches between skeleton, content, empty, and error cross-fades (`AnimatedSwitcher` keyed by the state, NOT by the data, so a refresh that keeps the data does not animate). A section that appears or disappears (for example when its first data arrives) grows open with `AnimatedSize(duration: reveal, curve: curve, alignment: Alignment.topCenter)` instead of pushing the page down in one jump.

### C. Rules (MUST)
1. **Reduced motion:** every building block checks `MediaQuery.maybeDisableAnimationsOf(context)` and, when true, shows the final state at once (no fade, no stagger, no count-up, `Duration.zero` for `AnimatedSize` / switchers). The UI must be fully understandable without motion.
2. **Same widget tree at every animation value, including the end.** An animation wrapper MUST NOT return a different widget structure once its animation completes (for example `if (t >= 1) return child;` instead of `Opacity(Transform(child))`). Changing the structure makes Flutter rebuild the whole subtree from scratch: its state is lost (text input, scroll position, `TabController`s) and every nested animation plays a second time (a visible second flicker: nested reveals fade in again, counters restart). At the final value, `Opacity(opacity: 1)` and identity transforms paint the child directly and add no layer, so keeping them costs nothing.
3. **Motion only for a first appearance or a real change.** Nothing animates again on a rebuild, a pull-to-refresh that keeps the data, a returned-to tab, or a `replace` (in-page tab / query update). Load-more items appear without a reveal. A refresh keeps showing the existing content (no skeleton flash).
4. **Keep it subtle and fast:** at most `reveal` (520 ms) for one element; no bounce, elastic, or overshoot curves; no parallax or continuous decorative animation in lists; the bottom nav never animates on its own (Section 9B-F). Animations never block input: taps work while content is still revealing.
5. **One reveal level where possible.** A card reveals once; its inner items are either part of the same wave (one `wrapAll` over the list) or not wrapped. Nested reveals are acceptable only because rule 2 keeps their state; do not add them for effect.
6. **Back is never the opening played backwards.** Pops use the shorter reverse duration and the flipped curve. Swipe-back follows the finger linearly.
7. **Clean-up:** animation controllers are disposed, delay timers cancelled, and `mounted` checked before starting a delayed animation.
8. **Tests:** each building block has a widget test for reduced motion (final state at once) and for keeping its child's state when the animation ends (count `initState` calls of a probe child). Page transitions: a test that back starts moving at once and ends at `pageTransitionReverse`.

### D. Verifying motion on a device
- Flicker and double animations are too fast to see at full speed. Slow animations down 10x in a debug run (`flutter run`, then call the VM service extension `ext.flutter.timeDilation` with `timeDilation=10`, or set `timeDilation = 10` temporarily in code), open the screen, and capture frames (`adb shell screencap` in a loop). Every element should fade in once and every number should count once; anything that fades out or restarts is a bug. Reset `timeDilation` to 1 afterwards.
- Also check with the system setting "Remove animations" (Android) / "Reduce Motion" (iOS) on: nothing animates and nothing is missing.

### E. Anti-patterns (never in new code)
- An animation wrapper that returns a different widget tree when its animation ends (remounts the child, replays nested animations)
- Motion durations or curves as literals in screens instead of the tokens
- The opening curve played in reverse for back, or the same long duration for back
- Animations that replay on every rebuild, refresh, tab return, or load-more
- Ignoring `MediaQuery.disableAnimations`
- Bounce / elastic curves, long (> 520 ms) or continuous decorative animations, parallax in lists
- A press effect built on `GestureDetector` / `onTap` that competes with the child's own tap handling
- An animation package added without approval

---

## 10. Performance

- No expensive work in `build()`.
- Heavy computation goes to `compute` / `Isolate.run`.
- Dispose everything disposable.
- Paginate and lazy-load. Resize and compress images.
- `BackdropFilter` and shimmer are allowed only as described in Sections 8 and 9, never inside long list items.
- Pages beneath a deep-linked target are built offstage (Section 9C-G). Keep every page's first build and initial load light.
- Measure (DevTools, profile mode) before claiming a performance fix.

---

## 11. Error Handling & Logging

- Never swallow exceptions (no empty `catch`).
- Friendly, localized messages for users. Technical details in logs only.
- Offer retry on recoverable errors.
- Set a global error handler (`FlutterError.onError`, `PlatformDispatcher.instance.onError`).
- Never log sensitive data.

---

## 12. Security

- MUST NOT commit secrets, keystores, `.env` files, or private config.
- Use `--dart-define` or a git-ignored `.env`.
- Secure storage for tokens. HTTPS only. Never disable certificate validation.
- Validate and sanitize user input.
- Treat notification and deep link payloads as untrusted input: allow-list and validate them (Section 9C-F).
- Request only the permissions that are needed.

---

## 13. Dependencies

- MUST ask before adding any package.
- Packages named as examples anywhere in this file (for example `flutter_screenutil`, `auto_size_text`, `device_preview`, `skeletonizer`, `go_router_builder`, `firebase_messaging`) are NOT pre-approved. Only the Decision Record approves packages (its Routing line approves `go_router`, and its Localization line approves `flutter_localizations` + `intl`, which Section 9 requires).
- Check on pub.dev: maintenance, null safety, popularity, platform support, license, open issues.
- Prefer SDK features or already-used packages over new ones.
- MUST NOT upgrade or downgrade versions on your own.
- Commit `pubspec.lock` for apps.

---

## 14. Code Generation

- MUST NOT hand-edit `*.g.dart`, `*.freezed.dart`, `*.gr.dart`, `*.config.dart`, `*.mocks.dart`.
- Regenerate with: `dart run build_runner build --delete-conflicting-outputs`
- Whether generated files are committed: follow the Decision Record.

---

## 15. Testing

- New business logic MUST have unit tests.
- Repositories, use cases, and state holders SHOULD be unit tested. Important widgets SHOULD have widget tests.
- Navigation: add widget tests for the shell (nav bar present on tab screens and nested screens, absent on `showBottomNav: false` routes, selected index correct, tab state preserved).
- Routing: keep the route table test (every path, every in-page tab), the deep link tests (cold and warm), and the resolver unit tests (known, unknown, and malformed payloads) up to date for every new route (Section 9C-H).
- Test success, failure, and edge cases (including offline, load-more failure, and double-tap on submit).
- Tests are deterministic: no real network, control time and randomness.
- Never delete or weaken tests to make them pass.

---

## 16. Git & PR

- Conventional Commits (`feat:`, `fix:`, `refactor:`, `test:`, `chore:`, `docs:`).
- One logical change per commit, one purpose per PR.
- Do NOT commit or push unless asked.
- PR description: what, why, how tested, risks.

---

## 17. Commands

Prefix with `fvm` if FVM is used.

- `flutter pub get`
- `dart format .`
- `flutter analyze`
- `flutter test`
- `dart run build_runner build --delete-conflicting-outputs`
- Run (single production flavor): `fvm flutter run`; against a local API: `fvm flutter run --dart-define=API_BASE=http://127.0.0.1:4000/api`
- Build: `fvm flutter build apk --release`
- Translations: `fvm flutter gen-l10n`

---

## 18. Definition of Done

- [ ] Compiles and runs
- [ ] `dart format .` applied, `flutter analyze` clean
- [ ] Tests written and passing
- [ ] Loading / error / empty / success states handled
- [ ] Pagination, pull-to-refresh, double-tap guards, and offline/cache/retry behavior verified (where applicable to the Decision Record policy)
- [ ] Shared `core/widgets/` primitives used consistently (buttons with inline loaders and no blocking overlay, inputs, app bars, image/avatar wrappers, dialog/sheet content, empty/error/skeleton states) without copy-pasted UI
- [ ] Skeletons (if used) do not overflow at text scale 2.0 and respect reduce-motion
- [ ] Motion follows Section 9D: tokens (no literals), respects reduced motion, plays once (no replay on rebuild / refresh / animation end), back faster than open
- [ ] Platform-adaptive UX applied per the Decision Record (adaptive back icon/transitions, iOS swipe-back, adaptive pull-to-refresh/controls/dialogs, platform scroll physics, bounded frosted glass where used)
- [ ] No hardcoded strings or colors, and no ad-hoc size literals (tokens used)
- [ ] Controllers and streams disposed
- [ ] No `print()`, dead code, or secrets
- [ ] Follows the sample feature's pattern
- [ ] Verified at 320/360/412 dp widths and text scale 0.85, 1.0, 1.3, 2.0 without the clamp (or clearly reported as unverified)
- [ ] No `RenderFlex overflowed` errors
- [ ] No fixed heights on text containers, no width-scaled fonts, no unscrollable overflow-prone content
- [ ] Scrolled to the end: last item not hidden behind bottom nav / FAB / keyboard
- [ ] Every new screen, in-page tab, dialog, bottom sheet, and drawer has its own path nested under its owner (`appRoute` / `appTabRoutes` / `appDialogRoute` / `appSheetRoute` / `appDrawerRoute`), each screen with an explicit, justified `showBottomNav` decision
- [ ] Linkable view state (search, filters, sort, pager item, modal step) is in query parameters, updated with `replace` and restored from links
- [ ] No direct `show*` modal calls, no `Scaffold.drawer`, no `showSearch`, no `extra`, no path strings outside `core/navigation/`
- [ ] Allow-listed deep links verified cold and warm: full parent stack, at most one transition, back pops level by level to the tab root
- [ ] Route table, deep link, and resolver tests updated
- [ ] Nav bar stays and selected tab is correct on nested screens, deep links, and back navigation
- [ ] Tab state preserved, no flicker, no extra refetch on tab switch
- [ ] Summary and verification results reported

---

## 19. Living Rules (add repeated mistakes here)

- (empty)
