namespace App.Domain.Entities;

public sealed class Company
{
    public long Id { get; init; }
    public required string Name { get; init; }
    public required string BaseCurrency { get; init; }
    public DateOnly FinancialYearStart { get; init; }
    public DateOnly FinancialYearEnd { get; init; }
}
