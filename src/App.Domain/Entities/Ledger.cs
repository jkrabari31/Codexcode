namespace App.Domain.Entities;

public enum LedgerType
{
    Asset = 1,
    Liability = 2,
    Income = 3,
    Expense = 4,
    Equity = 5
}

public sealed class Ledger
{
    public long Id { get; init; }
    public long CompanyId { get; init; }
    public required string Name { get; init; }
    public LedgerType Type { get; init; }
    public bool IsSystemLedger { get; init; }
}
