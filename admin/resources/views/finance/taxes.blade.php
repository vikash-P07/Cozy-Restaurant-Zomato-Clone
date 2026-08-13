@extends('layouts.admin')

@section('title', 'FoodDash Admin - Tax Reports')

@section('content')
<!-- Page Header -->
<div class="mb-4">
    <h2 class="h4 mb-1">Tax Reports</h2>
    <p class="text-secondary mb-0">Monitor goods & services tax (GST) collection logs and export filing statements.</p>
</div>

<!-- Top Row: Summary Card -->
<div class="row g-3 mb-4">
    <div class="col-12 col-md-6 col-lg-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(226, 55, 68, 0.1); color: var(--primary); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">account_balance</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 12px;">Total GST Collected</small>
                <h4 class="h4 mb-0 font-weight-bold text-dark d-flex align-items-center gap-2">
                    ₹{{ number_format($totalGst, 2) }}
                    <span class="badge bg-success-subtle text-success font-weight-bold" style="font-size: 11px;">+5.2% MTD</span>
                </h4>
            </div>
        </div>
    </div>
</div>

<!-- Action Bar / Date Picker -->
<div class="card p-3 mb-4 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
    <form class="row g-3 align-items-center" method="GET" action="{{ url('/finance/taxes/report') }}">
        <div class="col-12 col-md-4">
            <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Start Date</label>
            <input type="date" class="form-control form-control-sm bg-light" name="start_date" value="{{ now()->subDays(30)->toDateString() }}" required style="border-radius: 6px;">
        </div>
        <div class="col-12 col-md-4">
            <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">End Date</label>
            <input type="date" class="form-control form-control-sm bg-light" name="end_date" value="{{ now()->toDateString() }}" required style="border-radius: 6px;">
        </div>
        <div class="col-12 col-md-4 d-grid mt-md-4 pt-md-2">
            <button type="submit" class="btn btn-danger btn-sm d-flex align-items-center justify-content-center gap-1" style="background-color: var(--primary); border-color: var(--primary); font-size: 13px; height: 38px; border-radius: 8px;">
                <span class="material-symbols-outlined" style="font-size: 18px;">analytics</span>
                Generate Tax Report (CSV)
            </button>
        </div>
    </form>
</div>

<!-- Tax Ledger Sheet -->
<div class="card shadow-sm border mb-4" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead>
                <tr class="table-light" style="font-size: 13px;">
                    <th class="px-4 py-3 text-secondary font-weight-medium">Restaurant</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">GSTIN</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-end">Taxable Amount</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-end">GST Collected (5%)</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Filing Period</th>
                    <th class="px-4 py-3 text-center text-secondary font-weight-medium">Filing Status</th>
                </tr>
            </thead>
            <tbody style="font-size: 14px;">
                @foreach($taxRecords as $record)
                <tr>
                    <td class="px-4 py-3">
                        <div class="d-flex align-items-center gap-2">
                            <div class="rounded-circle bg-danger-subtle text-danger d-flex align-items-center justify-content-center font-weight-bold" style="width: 32px; height: 32px; font-size: 12px; justify-content: center; align-items: center; display: flex;">
                                {{ strtoupper(substr($record['restaurant'], 0, 2)) }}
                            </div>
                            <span class="font-weight-bold text-dark">{{ $record['restaurant'] }}</span>
                        </div>
                    </td>
                    <td class="px-3 py-3 font-weight-mono text-secondary" style="font-size: 13px;">{{ $record['gstin'] }}</td>
                    <td class="px-3 py-3 text-end font-weight-bold text-dark">₹{{ number_format($record['taxable'], 2) }}</td>
                    <td class="px-3 py-3 text-end font-weight-bold text-danger">₹{{ number_format($record['gst'], 2) }}</td>
                    <td class="px-3 py-3 text-secondary">{{ $record['period'] }}</td>
                    <td class="px-4 py-3 text-center">
                        @if($record['status'] == 'Filed')
                        <span class="badge bg-success-subtle text-success py-2 px-3 rounded-pill font-weight-bold">Filed</span>
                        @else
                        <span class="badge bg-warning-subtle text-warning py-2 px-3 rounded-pill font-weight-bold">Pending</span>
                        @endif
                    </td>
                </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>
@endsection
