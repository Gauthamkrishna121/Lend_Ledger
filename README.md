# LendLedger

A modern, mobile-first money lending business management application built for individual lenders and small lending businesses.

## Overview

LendLedger is a dedicated lending ledger system—not a generic expense tracker. It manages borrowers, negotiated loan terms, repayments, outstanding balances, transaction histories, and business reports.

Each user connects their own Google account, and LendLedger automatically creates and manages a dedicated Google Spreadsheet in their Google Drive, keeping every user's financial data isolated.

## Target Audience & UX Principles

Designed for users aged **40+**:
- Simple, predictable 5-tab navigation (`Home`, `People`, `Loans`, `Reports`, `Settings`)
- Large, readable typography (`Inter`) with **Standard**, **Large**, and **Extra Large** font-size preferences
- Minimum `48dp` touch targets and strong light-theme contrast
- No hidden gestures, excessive animations, or cluttered dashboards

## Tech Stack

- **Mobile:** Flutter & Dart (Material 3, Android first, iOS-compatible)
- **Backend:** Python & FastAPI (REST API)
- **Storage:**
  - **Google Sheets API** (per-user financial ledger in their own Google Drive)
  - **PostgreSQL** (platform metadata, account management, encrypted OAuth tokens)
  - **SQLite** (mobile offline cache & sync outbox queue)
- **Auth:** Google OAuth 2.0 (least-privilege `drive.file` scope)

## Planned Project Structure

```text
├── lib/
│   ├── core/          # Constants, theme, routing, utils, services
│   ├── features/      # Auth, onboarding, dashboard, borrowers, loans, transactions, reports, settings, sync
│   └── shared/        # Reusable widgets and models
└── backend/
    └── app/           # FastAPI routes, schemas, services, repositories, Google Sheets integration, tests
```

## Development Roadmap

1. **Phase 1: Project Foundation** — Flutter/FastAPI setup, design system, 5-tab navigation, Dashboard, Borrower Directory, Borrower Profile (sample data)
2. **Phase 2: Borrower Management** — Add Borrower, duplicate detection, search & filters
3. **Phase 3: Loan Management** — Guided loan creation, custom terms, versioned agreements
4. **Phase 4: Repayments & Ledger** — Payment allocation preview, receipts, transaction history, append-only audit trail
5. **Phase 5: Google Integration** — OAuth 2.0, automatic spreadsheet & worksheet initialization, backend sync
6. **Phase 6: Offline & Reliability** — SQLite outbox queue, idempotent sync, conflict handling
7. **Phase 7: Reports & Hardening** — Financial reports, CSV/PDF export, unit/integration/UI tests, Android release build
8. **Phase 8: Public Launch Prep** — Multi-user onboarding, Google OAuth verification, compliance review, iOS compatibility
