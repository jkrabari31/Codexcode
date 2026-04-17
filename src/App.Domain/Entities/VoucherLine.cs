namespace App.Domain.Entities;

public sealed class VoucherLine
{
    public long LedgerId { get; init; }
    public decimal Debit { get; init; }
    public decimal Credit { get; init; }
    public string? Narration { get; init; }
}
