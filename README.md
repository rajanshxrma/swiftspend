# SwiftSpend

A personal-finance tracker for iOS: log transactions, see spending by
category, and track a monthly budget. Built as two pieces — a pure Swift
logic package with a real test suite, and a SwiftUI/SwiftData app on top of
it — to keep the money math testable without a simulator, a database, or a
UI.

## Why This Exists

Most tutorial-grade budgeting apps put the arithmetic straight into a
SwiftUI view or a SwiftData model, which means the only way to check "does
`percentUsed` handle a zero budget correctly" is to run the whole app in a
simulator and look at a progress bar. SwiftSpend splits that math out into
`SwiftSpendKit`, a standalone Swift package with no UI or persistence
dependency, so every edge case — divide-by-zero budgets, month-boundary
inclusivity, un-budgeted categories, refunds that flip a category's total
negative — gets a real, fast, `swift test` assertion instead of a manual
tap-through.

## Architecture

```
SwiftSpendKit/            Swift Package -- pure domain logic, zero UI/SwiftData deps
  Sources/SwiftSpendKit/
    Transaction.swift          value type: id, amount (Decimal), category, date, note
    CategoryAggregator.swift   groups + sums transactions by category
    DateRangeFilter.swift      inclusive date-range / calendar-month filtering
    BudgetCalculator.swift     budget vs. spend status, percent used, over/under
  Tests/SwiftSpendKitTests/    32 Swift Testing cases covering the edge cases below

SwiftSpend/                iOS app target (SwiftUI + SwiftData)
  Models/
    TransactionRecord.swift    @Model, persisted; maps to/from SwiftSpendKit.Transaction
    CategoryBudget.swift       @Model, per-category monthly limit
    SummaryExporter.swift      renders a CategoryAggregator/BudgetCalculator result to text
  Persistence/
    PersistenceController.swift   ModelContainer setup (on-disk + in-memory variants)
  Views/
    DashboardView.swift        Charts donut + budget progress, built on SwiftSpendKit output
    TransactionListView.swift  list + swipe-to-delete
    AddTransactionView.swift   entry form
  UIKitInterop/
    ShareSheet.swift           UIViewControllerRepresentable wrapping UIActivityViewController
```

The app never computes a total, percentage, or sort order itself. Every
number that reaches a view came out of `SwiftSpendKit`; the app layer's job
is persistence (SwiftData `@Model` <-> `Transaction` mapping) and
presentation only.

## Quickstart

Requires Xcode 16+ (iOS 17 SDK) and [XcodeGen](https://github.com/yonaskolb/XcodeGen)
(`brew install xcodegen`). The `.xcodeproj` is generated, not checked in —
`project.yml` is the source of truth.

```bash
git clone https://github.com/rajanshxrma/swiftspend.git
cd swiftspend

# Logic package: pure SPM, no Xcode project needed
cd SwiftSpendKit && swift test && cd ..

# App: generate the Xcode project, then open or build it
xcodegen generate
open SwiftSpend.xcodeproj
```

## Results

What's actually been verified, and how:

- **`swift test` in `SwiftSpendKit/`: 32 tests, 32 passed, 0 failed.** Covers
  `percentUsed` at a zero budget (0%), a negative budget (0%/100%, never NaN
  or infinity), an exactly-at-budget spend, category totals tie-broken
  alphabetically, refunds that push a category's total negative,
  `monthRange` across a non-leap and a leap February, a transaction dated at
  the last instant of a month (included) vs. the first instant of the next
  month (excluded), and un-budgeted / zero-transaction category statuses.
- **`xcodebuild build` of the `SwiftSpend` app target for
  `-destination 'generic/platform=iOS'` succeeds cleanly** (device-generic
  build, the same one Xcode uses to produce an archive candidate --
  it compiles and links against the real iOS SDK without booting or
  targeting any specific device or simulator). Confirmed locally and in
  CI. `xcrun simctl list devices` shows nothing booted before or after.
- **CI runs both of the above on GitHub-hosted macOS runners** on every
  push -- see the badge/Actions tab for the current run.

## How It Works

`CategoryAggregator.totals(for:)` groups transactions by category, sums
`Decimal` amounts (never `Double`, so no floating-point cent drift), and
sorts by total descending with category-name as an alphabetical tiebreaker
-- that ordering is what the dashboard list and donut chart both rely on
without re-sorting themselves.

`DateRangeFilter.monthRange(containing:)` builds an inclusive
`[start, end]` range for a calendar month. `Calendar.dateInterval(of:.month:)`
returns a half-open `[start, end)` range whose `end` is midnight of the
*next* month, so the filter subtracts one second to land the inclusive
upper bound on the last real instant of the last day -- otherwise a
transaction logged at 11:45pm on the 30th would silently fall outside "this
month." Leap Februaries are handled by `Calendar` itself, not hardcoded.

`BudgetCalculator.percentUsed` guards the zero/negative-budget case
explicitly: 0% if nothing was spent, 100% if anything was, and never a
division by zero that could hand a SwiftUI `ProgressView` a NaN.
`categoryStatuses` reports categories with spend but no configured budget
as `budget: 0` (immediately over) rather than dropping them, so an
unbudgeted category can't silently hide overspending on the dashboard.

The one UIKit bridge in the app, `ShareSheet`, wraps
`UIActivityViewController` -- SwiftUI has no native share-sheet API as of
iOS 17, so the dashboard's "Share Summary" button goes through this
`UIViewControllerRepresentable` to hand a `SummaryExporter`-rendered text
summary to Mail, Messages, Files, AirDrop, etc.

## Limitations & Roadmap

- **No simulator-based UI or SwiftData integration testing.** This machine
  has a standing rule to never boot the iOS Simulator, so nothing here
  exercises the actual view hierarchy, SwiftData migrations against a real
  on-disk store, or `TransactionRecord` <-> `Transaction` round-tripping at
  runtime. Those paths got a careful manual code review instead of a test
  run -- a real gap, not a hidden one. `generic/platform=iOS` proves the
  app *compiles and links* against the real SDK; it proves nothing about
  runtime behavior.
- **No app-level (XCTest/XCUITest) test target.** Only the logic package has
  automated tests. Given the simulator constraint above, an app-level test
  target would need to run in CI (which has no such restriction) to be
  worth adding -- reasonable next step if this app grows past a portfolio
  piece.
- No iCloud/CloudKit sync, no recurring transactions, no multi-currency
  support, no data export beyond the plain-text share summary.
- Never submitted to TestFlight or App Store Connect, and won't be as part
  of this project -- build-and-verify only.

## Development

```bash
cd SwiftSpendKit
swift test                    # run the logic package's tests
xcodegen generate             # regenerate SwiftSpend.xcodeproj after editing project.yml
```

## License

MIT -- see [LICENSE](LICENSE).
