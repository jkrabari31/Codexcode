PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS companies (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    base_currency TEXT NOT NULL,
    financial_year_start TEXT NOT NULL,
    financial_year_end TEXT NOT NULL,
    created_at_utc TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS ledgers (
    id INTEGER PRIMARY KEY,
    company_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    ledger_type INTEGER NOT NULL,
    is_system_ledger INTEGER NOT NULL DEFAULT 0,
    created_at_utc TEXT NOT NULL DEFAULT (datetime('now')),
    UNIQUE(company_id, name),
    FOREIGN KEY (company_id) REFERENCES companies(id)
);

CREATE TABLE IF NOT EXISTS vouchers (
    id INTEGER PRIMARY KEY,
    company_id INTEGER NOT NULL,
    voucher_type INTEGER NOT NULL,
    voucher_number TEXT NOT NULL,
    posting_date TEXT NOT NULL,
    narration TEXT,
    created_at_utc TEXT NOT NULL DEFAULT (datetime('now')),
    UNIQUE(company_id, voucher_number, posting_date),
    FOREIGN KEY (company_id) REFERENCES companies(id)
);

CREATE TABLE IF NOT EXISTS voucher_lines (
    id INTEGER PRIMARY KEY,
    voucher_id INTEGER NOT NULL,
    ledger_id INTEGER NOT NULL,
    debit NUMERIC NOT NULL DEFAULT 0,
    credit NUMERIC NOT NULL DEFAULT 0,
    narration TEXT,
    CHECK (debit >= 0),
    CHECK (credit >= 0),
    CHECK ((debit = 0 AND credit > 0) OR (credit = 0 AND debit > 0)),
    FOREIGN KEY (voucher_id) REFERENCES vouchers(id),
    FOREIGN KEY (ledger_id) REFERENCES ledgers(id)
);

CREATE INDEX IF NOT EXISTS idx_ledgers_company_id ON ledgers(company_id);
CREATE INDEX IF NOT EXISTS idx_vouchers_company_date ON vouchers(company_id, posting_date);
CREATE INDEX IF NOT EXISTS idx_voucher_lines_voucher_id ON voucher_lines(voucher_id);
CREATE INDEX IF NOT EXISTS idx_voucher_lines_ledger_id ON voucher_lines(ledger_id);
