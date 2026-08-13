@extends('layouts.admin')

@section('title', 'FoodDash Admin - Zomato 2 Payouts Management')

@section('content')
<!-- Page Header -->
<div class="mb-4">
    <h2 class="h4 mb-1">Payouts Management</h2>
    <p class="text-secondary mb-0">Track and settle payments for restaurants and delivery partners.</p>
</div>

<!-- KPI Cards -->
<div class="row g-3 mb-4">
    <div class="col-12 col-md-6">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(252, 128, 25, 0.1); color: var(--secondary); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined fill">pending_actions</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 12px;">Total Payouts Pending</small>
                <h4 class="h4 mb-0 font-weight-bold text-warning">₹{{ number_format($totalPending, 2) }}</h4>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-6">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(46, 125, 50, 0.1); color: var(--success); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined fill">payments</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 12px;">Total Paid This Month</small>
                <h4 class="h4 mb-0 font-weight-bold text-success">₹{{ number_format($totalPaid, 2) }}</h4>
            </div>
        </div>
    </div>
</div>

<!-- Tab Switcher -->
<div class="mb-4">
    <ul class="nav nav-tabs border-bottom">
        <li class="nav-item">
            <a class="nav-link font-weight-bold py-2 px-4 {{ $tab == 'restaurant' ? 'active text-danger border-danger border-bottom-2' : 'text-secondary border-0' }}" href="{{ url('/finance/payouts?tab=restaurant') }}" style="font-size: 14px; border-bottom: 2px solid {{ $tab == 'restaurant' ? 'var(--primary)' : 'transparent' }};">
                Restaurant Payouts
            </a>
        </li>
        <li class="nav-item">
            <a class="nav-link font-weight-bold py-2 px-4 {{ $tab == 'delivery' ? 'active text-danger border-danger border-bottom-2' : 'text-secondary border-0' }}" href="{{ url('/finance/payouts?tab=delivery') }}" style="font-size: 14px; border-bottom: 2px solid {{ $tab == 'delivery' ? 'var(--primary)' : 'transparent' }};">
                Delivery Partner Payouts
            </a>
        </li>
    </ul>
</div>

<!-- Payout Ledger Table -->
<div class="card shadow-sm border mb-4" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead>
                <tr class="table-light" style="font-size: 13px;">
                    <th class="px-4 py-3 text-secondary font-weight-medium">Name</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Billing Period</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">{{ $tab == 'restaurant' ? 'Total Orders' : 'Total Deliveries' }}</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-end">Gross Amount</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-end">Commission Deducted</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-end">Net Payout</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">Status</th>
                    <th class="px-4 py-3 text-center text-secondary font-weight-medium">Invoice</th>
                </tr>
            </thead>
            <tbody style="font-size: 14px;">
                @foreach($payouts as $payout)
                <tr>
                    <td class="px-4 py-3">
                        <div class="d-flex align-items-center gap-2">
                            <div class="rounded-circle bg-danger-subtle text-danger d-flex align-items-center justify-content-center font-weight-bold" style="width: 32px; height: 32px; font-size: 12px; justify-content: center; align-items: center; display: flex;">
                                {{ strtoupper(substr($payout['name'], 0, 2)) }}
                            </div>
                            <span class="font-weight-bold text-dark">{{ $payout['name'] }}</span>
                        </div>
                    </td>
                    <td class="px-3 py-3 text-secondary">{{ $payout['period'] }}</td>
                    <td class="px-3 py-3 text-center font-weight-bold">{{ $payout['orders'] ?? $payout['deliveries'] }}</td>
                    <td class="px-3 py-3 text-end text-secondary">₹{{ number_format($payout['gross'], 2) }}</td>
                    <td class="px-3 py-3 text-end text-danger">-₹{{ number_format($payout['commission'], 2) }}</td>
                    <td class="px-3 py-3 text-end font-weight-bold text-dark">₹{{ number_format($payout['net'], 2) }}</td>
                    <td class="px-3 py-3 text-center">
                        @if($payout['status'] == 'Paid')
                        <span class="badge bg-success-subtle text-success py-2 px-3 rounded-pill font-weight-bold">Paid</span>
                        @elseif($payout['status'] == 'Processing')
                        <span class="badge bg-primary-subtle text-primary py-2 px-3 rounded-pill font-weight-bold">Processing</span>
                        @else
                        <span class="badge bg-danger-subtle text-danger py-2 px-3 rounded-pill font-weight-bold">Failed</span>
                        @endif
                    </td>
                    <td class="px-4 py-3 text-center">
                        <a href="{{ url('/finance/payouts/download/' . $tab . '/' . urlencode($payout['name'])) }}" class="btn btn-link text-secondary p-0" title="Download Invoice PDF">
                            <span class="material-symbols-outlined" style="font-size: 20px;">download</span>
                        </a>
                    </td>
                </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>
@endsection
