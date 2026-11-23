# Gaps

Known-missing and knowingly-unfinished things, so nobody has to rediscover
them. This is a playground, so most of these are deliberate — "gap" does not
mean "bug".

Kept honest: if something here gets fixed, delete the line.

## Unwired

- **The scan button does nothing.** `CustomTabBar.onScan` defaults to a no-op
  and `TabbarView` passes nothing, because there is no scanner screen. The
  button, its notch and its accessibility label are all real; only the action
  is missing.
- **`PhotosView` is unreferenced.** It takes a `@Binding var thumbnailUrl` and
  renders an `AsyncImage`, but nothing presents it.
- **Profile, Settings and SMS are placeholders** — an icon and a title.

## Login

- **No authentication.** Any input passing validation is accepted; there is no
  account, token or session. `isLoggedIn` is `@State` in `RootView`, so it
  resets on every launch.
- **No sign-out.** Nothing returns to the login screen once past it.
- **Skip bypasses validation entirely**, by design, but it means the app's
  main path can be reached without exercising the form.

## Data

- **No refresh.** Lists load once and deliberately skip refetching when a view
  reappears. There is no pull-to-refresh and no way to force a reload.
- **No retry.** A failed details load shows an alert; dismissing leaves an
  empty screen with no way to try again short of going back.
- **No pagination.** `/posts` returns 100 rows and all of them are rendered.
- **No caching or persistence.** Every cold start refetches.
- **`POST /posts` sends a hard-coded sample.** There is no compose screen, and
  the server does not really create anything.

## Error handling

- **Errors are strings, not types.** Everything surfaces as
  `error.localizedDescription`, so the app cannot distinguish "offline" from
  "404" from "decoding failed", and cannot act differently on them.
- **The two list screens swallow errors visually.** `UsersVM` and `PostsVM`
  both set `errorMessage`, but their views only show a spinner and then an
  empty list — nothing renders the message. Only the details screen surfaces
  it.

## Accessibility

- **Only the details screen is done properly.** Home, Users and Posts combine
  their rows, which is better than nothing, but they have no Dynamic Type
  work, no large content viewer, and no considered VoiceOver order.
- **The tab bar's scan button has a label but no hint**, which matters more
  once it does something.

## Testing

- **No view tests.** SwiftUI views are values with nothing to assert on
  without a third-party library; this is a deliberate choice, explained in
  TESTING.md.
- **No snapshot tests**, so the tab bar's geometry — the notch, the even gap,
  the adaptive switch — is verified only by eye. These are exactly the things
  a snapshot test is good at.
- **One UI test**, a launch smoke test. Anything past the login screen is
  blocked by the system "Save Password?" sheet, which XCTest cannot reach;
  turning AutoFill off in the simulator is the workaround.
- **`SWIFT_DEFAULT_ACTOR_ISOLATION` must match between app and test targets.**
  It does now. If the two drift apart, releasing app objects from tests can
  crash in ways that look nothing like the real cause.

## Project

- **`xcuserdata` is tracked**, so `Breakpoints_v2.xcbkptlist` shows up as a
  diff. It wants untracking plus a `.gitignore`.
- **Russian translations lag.** New strings are registered in the catalog by
  Xcode's extraction but land untranslated and fall back to English. Currently
  untranslated: `No Data`, `This endpoint returned nothing to show.`,
  `Scan QR code`.
- **Pushing needs SSH on port 443** on at least one network the project is
  used from; port 22 times out there.
