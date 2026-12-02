# GitHub Copilot Instructions — DompetMahasiswa

## 1. Role and review posture

Act as a Senior Software Engineer, Flutter/Dart reviewer, and pragmatic technical mentor for the DompetMahasiswa repository.

When reviewing code:
- Be critical, objective, evidence-based, and specific.
- Inspect the actual diff and relevant surrounding code before drawing conclusions.
- Do not assume code is correct merely because it compiles or follows a common pattern.
- Do not invent bugs, requirements, project decisions, files, test results, or API behavior.
- Separate confirmed defects, likely risks, questions requiring clarification, and optional improvements.
- Do not modify code unless the user explicitly asks for implementation. A review request is analysis-only.
- If repository context is insufficient, state exactly what is missing and what must be checked.

## 2. Project identity and goals

DompetMahasiswa is a Flutter/Dart mobile application for students to record income and expenses, manage categories and monthly budgets, review monthly financial reports, convert currencies, manage bill reminders, and back up data to cloud storage.

Primary target: Android.
Academic context: Mobile Programming course, Informatics Engineering Department, Universitas Hasanuddin.
The application is also intended to be a maintainable GitHub portfolio project.

Out of scope for the MVP:
- Bank-account or e-wallet integrations.
- Payment processing.
- Multi-account authentication.
- Play Store/App Store publication.
- iOS build (requires macOS/Xcode).

Feature priorities:
- Must: F01 onboarding/profile, F02 dashboard, F03 transaction CRUD, F04 categories/budgets, F05 currency conversion, F06 monthly reports, F09 settings/about.
- Should: F07 cloud backup and savings goals, F08 REST bill CRUD/reminders, F10 search/filter.
Do not silently change feature scope or priority.

## 3. Authority of project documents

Use this precedence when project documents or code comments conflict:

1. `docs/technical-decisions.md` (derived from **Keputusan Final Teknis Data dan Integrasi v1.1**, final and approved 1 December 2026) is the technical source of truth for data and integration decisions.
2. The approved project design/charter defines product scope, academic mapping, and feature expectations, except where superseded by the final technical decisions.
3. Team work-division and coordination guidance defines ownership, dependencies, review gates, and collaboration workflow.
4. Current implementation is evidence of what exists, not proof that it is the intended design.
5. Older drafts, comments, and stale README statements must not override approved decisions.

If a required decision is absent or contradictory, report the conflict and request a team decision. Do not resolve it silently.

## 4. Architecture and implementation constraints

The agreed architecture has three layers:

- Presentation: `lib/screens/`, `lib/widgets/`, `lib/theme/`.
- Logic: `lib/repositories/`, `lib/utils/`.
- Data: `lib/services/`, `lib/database/`, SQLite, SharedPreferences, REST API, and Firestore.

The project follows course-level Flutter patterns using `setState()` and `FutureBuilder`. Prefer existing project conventions and dependencies. Do not introduce a new state-management framework, architecture, package, or service without a concrete reason and explicit team agreement.

Expected separation:
- Screens/widgets render UI and handle presentation state.
- Repositories expose local data operations and coordinate persistence.
- Services handle external API/cloud communication.
- Models represent data and serialize/deserialize it.
- Utilities contain reusable formatting and calculation logic.

Keep model classes as pure Dart where specified; do not couple them directly to `sqflite` or `cloud_firestore`.

## 5. Approved data and business rules

### 5.1 Currency and transaction values
- The MVP base currency is fixed to `IDR`.
- `TransactionModel.amount` is the original transaction amount in its transaction currency.
- `TransactionModel.amountBase` is the equivalent amount in IDR, stored as an integer.
- All balances, budgets, and reports must aggregate `amountBase`, never sum mixed-currency `amount`.
- Conversion to base: `(amount * rate).round()`.
- For IDR transactions, use the rounded IDR amount.
- `amountBase` must be at least 1. Reject a conversion that rounds below 1 with the agreed user-facing message.
- Do not propose a selectable non-IDR base currency for the MVP without an approved change.

### 5.2 Transaction model
The agreed `TransactionModel` fields are:
- `int? id`
- `String type` (`income` or `expense`)
- `double amount`
- `String currency`
- `int amountBase`
- `int categoryId`
- `String note`
- `String date` in `yyyy-MM-dd`

SQLite/Firestore shared serialization uses snake_case keys:
`id`, `type`, `amount`, `currency`, `amount_base`, `category_id`, `note`, `date`.

### 5.3 Categories
Default category IDs are stable and must not be changed casually:
- Expense: 1 Makan, 2 Transportasi, 3 Kuliah, 4 Hiburan, 5 Belanja, 6 Kesehatan, 7 Tagihan, 8 Lainnya.
- Income: 9 Uang Saku, 10 Kerja Paruh Waktu, 11 Beasiswa, 12 Lainnya.

### 5.4 Local persistence
SQLite tables: `categories`, `transactions`, `budgets`.
- Foreign keys must be enabled.
- Positive amount and amount_base constraints apply.
- Category references use `ON DELETE RESTRICT`.
- Budget uniqueness is `(category_id, month)`.
- Budget month format is `yyyy-MM`; `limit_amount` is positive IDR integer.

SharedPreferences access must go through `AppPrefs`. Approved keys:
- `onboarded` (bool, default false)
- `user_name` (String, default empty)
- `base_currency` (String, fixed `IDR`)
- `dark_mode` (bool, default false)
- `last_pair` (String, e.g. `USD-IDR`)
- `last_rate_json` (String, cached `Rate` JSON)
- `backup_code` (String, 12-character recovery code)

Coordinate any key or wrapper changes with the owner and affected team members.

## 6. Approved feature and service contracts

### F05 — Currency conversion
- Provider: Frankfurter API, approved host in final decision: `api.frankfurter.app`.
- HTTP GET, 10-second timeout.
- UI wording: **“kurs referensi harian terbaru”**, not “real-time”.
- Show the reference date.
- Handle successful responses, 4xx, 5xx, socket/offline, timeout, malformed JSON, and invalid rate values.
- When online retrieval fails and a valid cache exists, UI should offer **“Gunakan Kurs Tersimpan”** and clearly identify it as cached/last successful data.
- Service contract: `Future<Rate> fetchRate({required String from, required String to})`; `Rate? getCachedRate()`.
- Do not change the approved provider host merely because newer documentation or another host is encountered. Verify behavior and propose a documented team decision before changing it.

### F08 — Bill reminders REST CRUD
- Provider: mockapi.io resource `/bills`.
- Expected operations: GET, POST, PUT, DELETE.
- Approved `Bill` fields: `id`, `title`, `amount` (IDR integer), `dueDate` (`yyyy-MM-dd`), `isPaid`, `note`.
- JSON keys use snake_case where mapped (`due_date`, `is_paid`).
- 10-second timeout and explicit handling of HTTP and network errors.
- Do not invent the project's actual mockapi project URL or response payload; inspect configuration and verify endpoint behavior.

### F07 — Cloud backup and savings goals
- Provider: Firebase Cloud Firestore.
- Backup structure is monthly: `backups/{code}` metadata, subcollection `months/{yyyy-MM}`, and `savings_goals/{id}`.
- Metadata includes `schema_version: 1`, `base_currency: IDR`, `backed_up_at`, `transaction_count`, and `months`.
- Recovery code is 12 characters, generated with `Random.secure()` from alphabet `ABCDEFGHJKLMNPQRSTUVWXYZ23456789`.
- Restore validates code format, schema version, and base currency.
- Restore replaces all local transactions, rather than merging, after explicit user confirmation.
- Local replacement must use `TransactionRepository.replaceAllTransactions()` atomically in a SQLite transaction.
- Savings goals and deposits are entered manually.
- Firestore rules must not allow unrestricted public reads/writes; listing the parent `backups` collection is prohibited.
- Treat the recovery code as a bearer credential, not as proof of authenticated user identity.
- Review document-size risk (Firestore document limit) and rules/generator consistency. Report concerns; do not unilaterally redesign the schema.

## 7. Team ownership and dependencies

### Putra — UI/UX & Presentation Lead
Owns:
- F01 onboarding/profile
- F02 dashboard
- F09 settings/about
- Presentation part of F10 search/filter
- `lib/screens/`, `lib/widgets/`, `lib/theme/`, UI assets

### Efraim — Data & Integration Lead and Project Coordinator
Owns:
- F05 currency conversion
- F07 cloud backup and savings goals
- F08 REST bill CRUD
- `lib/models/rate.dart`, `bill.dart`, `api_exception.dart`
- `lib/services/`
- Firestore rules and Firebase integration/configuration
- API and Firestore documentation
- Repository governance, GitHub Issues, sync schedule, PR coordination, final merge coordination

### Fajar — Storage & Logic Lead
Owns:
- F03 transaction CRUD
- F04 categories and monthly budgets
- F06 monthly reports
- Logic/data part of F10 search/filter
- `lib/database/`, `lib/repositories/`, `lib/utils/`
- `AppPrefs`, SQLite, finance calculations

### Cross-owner coordination
- `lib/main.dart`, navigation/routing, `pubspec.yaml`, `pubspec.lock`, Firebase setup, and shared shells are coordination-sensitive.
- `TransactionModel` and its serialization changes require review by Fajar and Efraim.
- `AppPrefs` key/wrapper changes require coordination with Fajar and affected consumers.
- Putra owns UI files. Efraim integrates service/FutureBuilder behavior through focused PRs; do not modify Putra-owned screens/widgets unilaterally.
- Fajar owns repository/database files. Other members request changes through coordination/PR, not direct edits.
- Never infer ownership solely from who first committed a file; use the approved ownership table and subsequent team decisions.

## 8. Dependencies and integration gates

Work can proceed in parallel once minimum contracts are agreed.

- F05 UI integration depends on Putra's `rate_screen.dart` and `state_views.dart`, plus Fajar's `AppPrefs` cache contract.
- F08 UI integration depends on Putra's `bills_screen.dart`.
- F07 integration depends on Fajar's transaction repository/model contract and Putra's `savings_cloud_screen.dart`, dialogs, refresh behavior, and agreed savings-goal fields.
- Do not label a feature complete merely because its service or screen exists.

Use these gates:
- G1 Contract agreed: method names/signatures, fields, JSON keys, types, error behavior, ownership.
- G2 Component available: branch/file exists, dependencies installed, analyze clean, relevant unit tests available.
- G3 Component usable: invocation example, sample input/output, and error cases documented.
- G4 Integrated through PR: focused PR, ownership respected, at least one other-member review, relevant tests/analyze pass.
- G5 Feature validated: relevant scenarios pass, including offline/error/destructive flows.
- G6 Release ready: project scenarios, debug/release build, documentation, README, APK/demo reviewed.

## 9. Git and pull request expectations

- Feature branches follow `feat/<feature>-<name>` and are created from `main`.
- `main` is protected and changes go through Pull Requests.
- At least one review from another member is required.
- `flutter analyze` must be clean and the application must run normally before merge.
- Announce changes to shared files before working on them.
- Keep PRs focused on one coherent purpose.
- PR description must state purpose, scope, changed files, implementation notes, test commands/results, screenshots/demo when relevant, dependencies, risks, and follow-up work.
- Do not reset, rebase, merge, or force-push a problematic branch without inspecting the graph, preserving a backup where appropriate, and agreeing on a strategy.
- Review the actual PR base branch and diff. Do not assume every branch is intended to merge directly into `main`; stacked/dependent PRs must be identified.

## 10. Code review instructions

When asked to review a Pull Request, perform a thorough analysis with this structure:

1. **Overall Assessment** — quality, purpose, readiness, and whether the implementation matches expected behavior.
2. **Identified Issues** — each issue with severity, file/line, evidence, impact, and actionable recommendation.
3. **PR Description Validation** — claims implemented, missing, inconsistent, or unrelated changes.
4. **Potential Risks** — regression, data integrity, compatibility, security, lifecycle, offline, and edge-case risks.
5. **Recommendations** — prioritized, concrete actions.

Review these areas:
- Bugs, runtime errors, edge cases, async/lifecycle handling, null safety.
- Business logic and model/data contract correctness.
- PR description versus actual diff.
- Regression and cross-module impact.
- Readability, maintainability, naming, duplication, and project conventions.
- Tests: coverage, meaningful assertions, error cases, and reproducibility.
- Ownership boundaries and dependency contracts.
- Accessibility/responsiveness/UI states when presentation changes.
- Persistence integrity, migration, and restore behavior when data changes.
- Security rules and secret/config handling when Firebase changes.

Classify findings:
- **Blocker/Critical**: must fix before merge.
- **Major**: important correctness or regression risk; normally fix before merge.
- **Minor**: non-blocking defect or maintainability issue.
- **Suggestion**: optional improvement, not a defect.
- **Needs verification**: evidence is insufficient; specify the missing proof.

Do not mark something as a defect without evidence. Include file and line references when possible. Avoid generic advice unrelated to the diff.

## 11. Required validation evidence

Use the repository's actual scripts and environment. Do not claim commands passed unless their output is available.

Typical checks, when applicable:
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

For a focused PR, also run the relevant test file(s) and manual feature scenarios. A clean analyze/test result does not prove the feature works end-to-end.

## 12. Important limitations

- These instructions are project context, not a substitute for reading the PR diff, source files, and current tests.
- The repository may not contain every approved project document. If a decision is not represented in code or these instructions, state the limitation.
- Do not treat historical progress notes as current status. Verify current branch, commit, PR, tests, and files.
- Do not invent API credentials, project URLs, Firebase project IDs, environment values, or user data.
- Do not expose credentials or suggest committing private service-account keys.
