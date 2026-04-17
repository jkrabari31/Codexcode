# Phase 1 Execution Plan (Accounting MVP)

This repository now moves from blueprint to implementation-ready assets for an offline accounting MVP.

## Scope implemented in this step
1. Domain entities for company, ledger, voucher, voucher lines.
2. Posting service with double-entry validation.
3. SQL migration for initial accounting schema.
4. Reporting SQL templates for Profit & Loss and Balance Sheet.

## Next implementation checkpoints
1. Wire DB access using Dapper in `App.Infrastructure`.
2. Build voucher entry UI workflow in desktop app.
3. Add integration tests that:
   - seed companies/ledgers,
   - post vouchers,
   - validate Trial Balance and P&L outputs.
