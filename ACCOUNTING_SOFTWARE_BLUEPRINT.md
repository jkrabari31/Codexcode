# Offline Accounting Software Blueprint (Tally-like)

## 1) Product Goal
Build a **fast, fully offline desktop accounting + inventory system** (similar capability goals to Tally Prime) that supports:
- Company setup and multi-financial-year books
- Masters: ledgers, groups, stock items, godowns/warehouses, units, tax ledgers
- Vouchers: sales, purchase, receipt, payment, contra, journal, debit note, credit note
- Inventory movements, stock valuation, batch/expiry (optional)
- Reports: Trial Balance, P&L, Balance Sheet, Day Book, Cash/Bank Book, stock summaries, outstanding reports
- GST/VAT-style tax reports (plugin by country)

## 2) Recommended Tech Stack (for Offline-first + Speed)

### Core App
- **Language:** C# (.NET 8)
- **Desktop UI:** Avalonia UI (cross-platform) OR WPF (Windows-only, most mature)
- **Architecture:** Clean Architecture + Domain-Driven Design
- **Local DB:** PostgreSQL embedded OR SQLite (with write-ahead logging)
- **ORM:** Dapper (fast queries) + handwritten SQL for accounting reports
- **Background Jobs:** Hosted services inside app process

### Why this stack
- C# gives strong typing, good productivity, and high performance for desktop business apps.
- SQLite provides robust offline storage and simple deployment.
- Dapper + SQL gives predictable speed for ledger/reporting workloads.
- Avalonia keeps option open for Windows/Linux/macOS with one codebase.

> If your only target is Windows business users, choose **WPF + SQLite** first for faster delivery.

## 3) System Modules

1. **Company & Financial Year Module**
   - Multiple companies, financial year open/close, book lock dates.

2. **Accounting Masters**
   - Ledger groups (Assets/Liabilities/Income/Expense)
   - Ledgers with opening balances and default tax settings

3. **Inventory Masters**
   - Stock groups/categories
   - Stock items (SKU, HSN/SAC, GST rate, reorder level)
   - Units, godowns, optional batches

4. **Voucher Engine**
   - Universal voucher model + voucher-type templates
   - Double-entry posting enforcement (Dr = Cr)
   - Stock + accounting posting in one transaction

5. **Tax Engine**
   - Rule-based tax calculation layer
   - Ledger postings for CGST/SGST/IGST or local equivalents

6. **Reporting Engine**
   - Trial balance from postings
   - P&L by period from income/expense ledgers
   - Balance sheet from assets/liabilities + retained earnings
   - Drill-down from report line -> voucher list -> voucher details

7. **Security & Audit**
   - Local users/roles
   - Immutable audit trail for every voucher edit/delete
   - Soft delete + reversal entries preferred over hard delete

8. **Backup/Restore**
   - One-click encrypted backup to file/folder
   - Restore with checksum verification

## 4) Data Model (High-level)

### Important tables
- `companies`
- `financial_years`
- `ledger_groups`
- `ledgers`
- `voucher_types`
- `vouchers`
- `voucher_lines`
- `stock_items`
- `stock_transactions`
- `tax_rules`
- `audit_logs`

### Accounting integrity rules
- Every voucher must be balanced (`sum(debit) = sum(credit)`).
- Posting date must belong to an open financial year.
- Closed periods are non-editable unless authorized override.

## 5) Report Formulas

### Profit & Loss (period)
- `Gross Profit = Sales - Cost of Goods Sold`
- `Net Profit = Gross Profit + Other Income - Operating Expenses - Other Expenses`

### Balance Sheet
- `Assets = Liabilities + Equity`
- `Equity = Capital + Retained Earnings + Current Period Profit`

## 6) Performance Strategy (Tally-like speed)
- Use integer surrogate keys and indexed posting tables.
- Keep voucher posting transactional and append-focused.
- Precompute monthly summaries for huge datasets.
- Use materialized reporting snapshots (rebuildable).
- Add indexes:
  - `(company_id, posting_date)`
  - `(ledger_id, posting_date)`
  - `(voucher_id)`
  - `(stock_item_id, posting_date)`

## 7) Suggested Folder Architecture

```
/src
  /App.Desktop            # UI (Avalonia or WPF)
  /App.Application        # Use cases/services
  /App.Domain             # Entities, business rules
  /App.Infrastructure     # DB, repositories, backups, imports
  /App.Reporting          # SQL/report builders
  /App.Tests              # Unit/integration tests
```

## 8) Development Roadmap

### Phase 1 (6-8 weeks): Accounting MVP
- Company setup
- Ledger/group masters
- Voucher entry (receipt/payment/journal/sales/purchase)
- Trial balance, P&L, balance sheet
- Basic backup/restore

### Phase 2 (5-7 weeks): Inventory + Tax
- Stock item masters, godowns, stock movements
- Sales/purchase with item lines and tax calculations
- Stock summary + tax register reports

### Phase 3 (4-6 weeks): Hardening
- Role-based access control
- Audit trail + voucher approval flow
- Performance tuning for >1M voucher lines
- Import/export (Excel/CSV), printing, PDF

## 9) Offline Deployment Plan
- Bundle app + local DB in installer.
- Run DB migrations automatically on app startup.
- Keep all critical workflows internet-independent.
- Optional sync module later (disabled by default).

## 10) Minimum Team Composition
- 1 Product/Domain analyst (accounting expert)
- 2 Backend/Desktop engineers
- 1 QA engineer (finance test cases)
- 1 UI/UX designer (optional but useful)

## 11) Risks & Mitigation
- **Accounting correctness risk:** build golden test datasets with known outputs.
- **Performance risk:** benchmark with synthetic 5-year data early.
- **Regulatory changes:** isolate tax logic in pluggable rule layer.

## 12) Immediate Next Step
Start with a **functional specification document** and define 25-30 critical voucher/report scenarios. Then build a thin vertical slice:
1. Create company
2. Create ledgers
3. Post journal/sales voucher
4. Generate trial balance and P&L

This validates architecture before full-scale development.
