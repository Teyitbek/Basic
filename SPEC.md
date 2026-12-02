# Spec

What the app does, as behaviour rather than code. If an answer is not here,
the code is the source of truth and this file is out of date.

The app is a front end for [jsonplaceholder](https://jsonplaceholder.typicode.com):
sign in, pick an endpoint, see what it returns. It exists to try techniques, so
the features are deliberately small — see [gaps.md](gaps.md) for what is
knowingly missing.

## Screens

### Login

The first screen. Three fields — name, email, password — plus **Login** and
**Skip**.

Validation runs on submit, not while typing, and checks all three fields at
once so fixing one does not hide problems in the others.

| Field | Rules | Message |
|---|---|---|
| Name | required, ≥ 2 characters, trimmed | `Name is required` / `Name must be at least 2 characters` |
| Email | required, trimmed, matches `[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}` | `Email is required` / `Enter a valid email` |
| Password | required, ≥ 6 characters, at least one letter and one digit | `Password is required` / `Password must be at least 6 characters` / `Password must contain a letter and a number` |

A failing field turns its border red and shows its message underneath. Passing
all three enters the app. **Skip** enters without validating.

There is no account and no credential check — any input that passes validation
is accepted.

**Entering the app replaces the root; it does not push.** The tab bar must not
have a back button, and the login screen must not be reachable again.

The form stays vertically centred while it fits, and scrolls once it does not —
in landscape, or with the keyboard up. It never squashes or clips.

### Tab bar

Four tabs — Home, Profile, Settings, SMS — plus a round scan button in the
middle. Five equal slots, labels under the icons.

The scan button is an **action, not a tab**: it never changes the selected tab.
Its action is currently unwired.

The bar sits across the bottom, or becomes a rail down the trailing edge when
the screen is wide enough (see [ARCHITECTURE.md](ARCHITECTURE.md#adaptive-layout)).

### Home

Lists the four endpoints the app knows about. Each row shows the method and
path in a monospaced font with the full URL underneath, and opens a screen:

| Row | Opens |
|---|---|
| `GET /users` | Users list |
| `GET /posts` | Posts list |
| `GET /posts/1` | Details for that post, fetched |
| `POST /posts` | Creates a sample post, then shows the result |

### Users / Posts

Plain lists. Tapping a row opens the details screen with data already in hand,
so no loading state appears.

Each list loads once. Returning to it does not refetch.

### Endpoint details

One screen renders any entity. It takes a `Details` value — icon, title,
subtitle, and sections of label/value rows — so adding a new entity means
adding a mapping, not a screen.

Three states:

1. **Loading** — a skeleton of the real layout, shimmering. Shown only when
   data has to be fetched. It stays up for at least one full shimmer sweep
   (1 second) so a fast response does not flash it.
2. **Content** — header plus grouped sections.
3. **Empty** — `No Data`, when the load finished with nothing to show.

A failed load shows an alert with the system's error description. Dismissing it
leaves the empty state behind; it does not pop the screen.

### Profile / Settings / SMS

Placeholders.

## Cross-cutting rules

**Accessibility** (details screen is the reference implementation):

- The header is one VoiceOver element, labelled `"<title>, <subtitle>"`, with
  the header trait. The icon is decorative and hidden.
- Each row splits into label (the field name) and value (the content), so it
  reads as "Username, Bret".
- Dynamic Type is supported; the long-press magnifier is offered via
  `accessibilityShowsLargeContentViewer`.
- The skeleton announces itself as `Loading` rather than reading out empty
  shapes.
- Reduce Motion stops the shimmer; the static blocks remain.

**Localization** — English is the source language, Russian is translated. User-
facing strings go through the string catalog.

**Orientation** — portrait and both landscape sides; upside-down portrait is
not supported. Rotating to landscape turns the tab bar into its trailing-edge
rail, by the same width-to-height rule that catches an unfolded iPhone Duo, so
landscape needed no layout code of its own.

## Out of scope

No auth, no persistence, no offline support, no pagination, no refresh. The API
is a public fake; `POST /posts` does not really create anything.
