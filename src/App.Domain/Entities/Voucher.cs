using System;
using System.Collections.Generic;
using System.Linq;

namespace App.Domain.Entities;

public enum VoucherType
{
    Journal = 1,
    Sales = 2,
    Purchase = 3,
    Receipt = 4,
    Payment = 5,
    Contra = 6
}

public sealed class Voucher
{
    public long Id { get; init; }
    public long CompanyId { get; init; }
    public VoucherType Type { get; init; }
    public DateOnly PostingDate { get; init; }
    public required string VoucherNumber { get; init; }
    public string? Narration { get; init; }
    public IReadOnlyList<VoucherLine> Lines { get; init; } = Array.Empty<VoucherLine>();

    public decimal TotalDebit => Lines.Sum(x => x.Debit);
    public decimal TotalCredit => Lines.Sum(x => x.Credit);
}
