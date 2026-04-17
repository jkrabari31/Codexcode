using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using App.Domain.Entities;

namespace App.Application.Services;

public interface IPostingRepository
{
    Task<bool> CompanyExistsAsync(long companyId, CancellationToken cancellationToken);
    Task<bool> LedgersExistAsync(long companyId, IReadOnlyCollection<long> ledgerIds, CancellationToken cancellationToken);
    Task<long> SaveVoucherAsync(Voucher voucher, CancellationToken cancellationToken);
}

public sealed class PostingService
{
    private readonly IPostingRepository _repository;

    public PostingService(IPostingRepository repository)
    {
        _repository = repository;
    }

    public async Task<long> PostVoucherAsync(Voucher voucher, CancellationToken cancellationToken = default)
    {
        if (voucher.Lines.Count < 2)
        {
            throw new InvalidOperationException("Voucher must contain at least two lines.");
        }

        if (voucher.TotalDebit <= 0 || voucher.TotalCredit <= 0)
        {
            throw new InvalidOperationException("Voucher totals must be greater than zero.");
        }

        if (voucher.TotalDebit != voucher.TotalCredit)
        {
            throw new InvalidOperationException("Voucher is not balanced. Total debit must equal total credit.");
        }

        if (!await _repository.CompanyExistsAsync(voucher.CompanyId, cancellationToken))
        {
            throw new InvalidOperationException("Company does not exist.");
        }

        var ledgerIds = voucher.Lines.Select(x => x.LedgerId).Distinct().ToArray();
        if (!await _repository.LedgersExistAsync(voucher.CompanyId, ledgerIds, cancellationToken))
        {
            throw new InvalidOperationException("One or more ledgers do not exist for this company.");
        }

        return await _repository.SaveVoucherAsync(voucher, cancellationToken);
    }
}
