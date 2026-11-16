# Rawq Apple-inspired redesign audit

Baseline: `ab9bf41`, existing branch `download/rawq-android-20261104`.
Working branch: `design/apple-ui-20261116`.

## Existing architecture and functionality

Flutter 3.47.9 (the existing CI version), Dart >=3.10.0. MaterialApp, ChangeNotifier RawqController, http client, Flutter Secure Storage sessions and local demo snapshot. Node/SQLite backend. No routing package: five destination tabs and CupertinoPageRoute for Notifications; modal editors/details and confirmation dialogs. Dependencies: cupertino_icons, http, flutter_secure_storage, intl, image_picker, share_plus, cross_file, flutter_localizations. Keep these versions and architecture.

Screen inventory: sign in/register, debug API connection dialog, Home, booking calendar and property filter, day details, booking details/cancellation, Properties with explicit paging and seasonal pricing menu, season list, Expenses and expense details/delete, Reports and paged chalet performance, CSV export, Notifications, account sheet/logout/demo switch, password-confirmed account deletion. Editors: property/photo/weekday-weekend pricing, booking or maintenance/date/quote/notes, expense/category/date, seasonal rate/date. All must remain available.

## Findings

Colors are fixed light-only constants, panels use inconsistent radii, controls and alerts largely use generic Material styling, horizontal calendar arrows assume RTL, and repeated labels have inconsistent sizes. The app declares English but forces Arabic and embeds Arabic strings throughout presentation. There is no language/appearance control. Reduced-motion duration helper exists; retain and extend it. Non-scroll Properties and Reports must remain bounded rather than becoming long lists. Business categories are Arabic API values and must not be translated in requests. User content must not be translated.

## Implementation boundaries

Change presentation only: themes/tokens, localized UI labels and date formatting, adaptive widgets, forms/menus/sheets/dialogs, tab styling and interactions. Keep API, controller, demo repository, models, backend and monetary/date business rules intact. Existing optional offline demo remains unchanged and no new fake data is introduced.

Glass: use clipped Flutter BackdropFilter on the navigation/control layer with an opaque high-contrast/accessibility fallback. This is simulated glass, not native SwiftUI Liquid Glass. No platform bridge or shader/package is introduced.

References: https://developer.apple.com/documentation/swiftui , https://developer.apple.com/design/human-interface-guidelines/materials , https://developer.apple.com/design/human-interface-guidelines/accessibility .

## Scope updates from the owner

The owner subsequently requested the real application without demo mode. Demo UI, its sample loader and reserved credential bypass are removed. Then the owner requested a real test username. This adds backward-compatible username authentication and an explicit server-side account setup script, without changing pricing, booking, expense, report or account-ownership rules.
