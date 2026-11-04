# Android 1.0.1 layout update

Properties and Reports now receive bounded screen constraints instead of the shell scroll view. Properties uses one chalet per page with previous/next controls, visible prices and actions, and an optional photo when space permits. Reports switches between aggregate and per-chalet results with month navigation and CSV export always available. Accounting explanation is available from the info button. Seasonal pricing and property deletion remain in the chalet menu. Other pages and edit forms retain their existing behavior.

Verified by Flutter analyzer and 9 tests, including 360x640 and 390x844 with 160% text scaling. New layout tests verify no Scrollable, reachable actions and navigation between multiple properties. Preview capture with the Arabic font also passed. Android update must be signed with the original development key to preserve the installed app and stored connection settings.
