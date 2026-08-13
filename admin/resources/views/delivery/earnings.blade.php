@extends('layouts.admin')

@section('title', 'FoodDash Admin - Delivery Partner Earnings')

@section('extra-css')
<style>
    .sticky-bar {
        position: sticky;
        bottom: 0;
        background-color: #FFFFFF;
        border-top: 1px solid var(--border);
        margin: 20px -24px -24px -24px;
        padding: 16px 24px;
        z-index: 10;
        box-shadow: 0 -4px 12px rgba(0,0,0,0.03);
    }
</style>
@endsection

@section('content')
<!-- Page Header -->
<div class="mb-4">
    <h2 class="h4 mb-1">Earnings Management</h2>
    <p class="text-secondary mb-0">Monitor delivery partner earnings, process payouts, and view history.</p>
</div>

<!-- Stat Cards -->
<div class="row g-3 mb-4">
    <!-- Total Payouts -->
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(46, 125, 50, 0.1); color: var(--success); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined fill">payments</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 12px;">Total Payouts This Week</small>
                <h4 class="h4 mb-0 font-weight-bold text-success">₹<span id="stat-total-paid">{{ number_format($totalPaid, 2) }}</span></h4>
            </div>
        </div>
    </div>
    <!-- Pending Payouts -->
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(252, 128, 25, 0.1); color: var(--secondary); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined fill">pending_actions</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 12px;">Pending Payouts</small>
                <h4 class="h4 mb-0 font-weight-bold text-warning">₹<span id="stat-total-pending">{{ number_format($totalPending, 2) }}</span></h4>
            </div>
        </div>
    </div>
    <!-- Avg Earning per Delivery -->
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(226, 55, 68, 0.1); color: var(--primary); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">trending_up</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 12px;">Average Earning / Delivery</small>
                <h4 class="h4 mb-0 font-weight-bold text-danger">₹<span>{{ number_format($avgEarning, 2) }}</span></h4>
            </div>
        </div>
    </div>
</div>

<!-- Partner Earnings Spreadsheet Table -->
<div class="card shadow-sm border mb-5" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead>
                <tr class="table-light" style="font-size: 13px;">
                    <th class="px-4 py-3 text-secondary font-weight-medium">Partner Name</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">Deliveries Completed</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-end">Base Pay</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-end">Incentives</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-end">Deductions</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-end">Total Earnings</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">Payout Status</th>
                    <th class="px-4 py-3 text-center text-secondary font-weight-medium">Actions</th>
                </tr>
            </thead>
            <tbody style="font-size: 14px;">
                @foreach($partners as $partner)
                <tr id="row-{{ $partner->id }}" data-earnings="{{ $partner->total_earnings }}">
                    <td class="px-4 py-3 font-weight-bold text-dark">
                        {{ $partner->name }}
                        <small class="text-muted d-block font-weight-normal">ID: #DP-{{ 202300 + $partner->id }}</small>
                    </td>
                    <td class="px-3 py-3 text-center font-weight-bold">{{ $partner->deliveries }}</td>
                    <td class="px-3 py-3 text-end text-secondary">₹{{ number_format($partner->base_pay, 2) }}</td>
                    <td class="px-3 py-3 text-end text-success">+₹{{ number_format($partner->incentives, 2) }}</td>
                    <td class="px-3 py-3 text-end text-danger">-₹{{ number_format($partner->deductions, 2) }}</td>
                    <td class="px-3 py-3 text-end font-weight-bold text-danger">₹{{ number_format($partner->total_earnings, 2) }}</td>
                    <td class="px-3 py-3 text-center">
                        <span class="badge {{ $partner->payout_status == 'Paid' ? 'bg-success-subtle text-success' : 'bg-warning-subtle text-warning' }} py-2 px-3 rounded-pill font-weight-bold payout-badge">
                            {{ $partner->payout_status }}
                        </span>
                    </td>
                    <td class="px-4 py-3 text-center action-cell">
                        @if($partner->payout_status == 'Pending')
                        <button class="btn btn-danger btn-sm px-3 process-btn" onclick="processPayout({{ $partner->id }})" style="background-color: var(--primary); border-color: var(--primary); font-size: 13px; border-radius: 6px;">
                            Process Payout
                        </button>
                        @else
                        <button class="btn btn-light btn-sm text-secondary border px-3" disabled style="font-size: 13px; border-radius: 6px;">
                            Processed
                        </button>
                        @endif
                    </td>
                </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>

<!-- Bulk Actions Action Bar -->
<div class="sticky-bar d-flex justify-content-between align-items-center">
    <div>
        <p class="mb-0 text-secondary" style="font-size: 14px;">
            Total Pending: <strong class="text-dark"><span id="sticky-pending-count">{{ $partners->where('payout_status', 'Pending')->count() }}</span> partners</strong> | 
            Amount: <strong class="text-danger">₹<span id="sticky-pending-amount">{{ number_format($totalPending, 2) }}</span></strong>
        </p>
    </div>
    <button class="btn btn-danger px-4 py-2" onclick="processPayoutBulk()" id="bulk-payout-btn" style="font-size: 14px; background-color: var(--primary); border-color: var(--primary); border-radius: 8px;" {{ $partners->where('payout_status', 'Pending')->count() == 0 ? 'disabled' : '' }}>
        Process All Pending Payouts
    </button>
</div>
@endsection

@section('extra-js')
<script>
    function processPayout(id) {
        if (!confirm('Are you sure you want to process payout for this partner?')) return;

        fetch(`/api/delivery/${id}/payout`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            }
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                const row = document.getElementById('row-' + id);
                const earnings = parseFloat(row.getAttribute('data-earnings'));

                // Update row badges
                const badge = row.querySelector('.payout-badge');
                badge.textContent = 'Paid';
                badge.className = 'badge bg-success-subtle text-success py-2 px-3 rounded-pill font-weight-bold payout-badge';

                row.querySelector('.action-cell').innerHTML = `
                    <button class="btn btn-light btn-sm text-secondary border px-3" disabled style="font-size: 13px; border-radius: 6px;">
                        Processed
                    </button>
                `;

                // Update Stats
                const paidStat = document.getElementById('stat-total-paid');
                const pendingStat = document.getElementById('stat-total-pending');
                const stickyCount = document.getElementById('sticky-pending-count');
                const stickyAmount = document.getElementById('sticky-pending-amount');

                let totalPaid = parseFloat(paidStat.textContent.replace(/,/g, ''));
                let totalPending = parseFloat(pendingStat.textContent.replace(/,/g, ''));
                let pendingCount = parseInt(stickyCount.textContent);

                totalPaid += earnings;
                totalPending -= earnings;
                pendingCount -= 1;

                paidStat.textContent = totalPaid.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
                pendingStat.textContent = totalPending.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
                stickyCount.textContent = pendingCount;
                stickyAmount.textContent = totalPending.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });

                if (pendingCount === 0) {
                    document.getElementById('bulk-payout-btn').disabled = true;
                }

                alert(res.message);
            }
        });
    }

    function processPayoutBulk() {
        if (!confirm('Are you sure you want to process all pending payouts in bulk?')) return;

        fetch(`/api/delivery/payout-bulk`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            }
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                // Update all pending badges and actions
                document.querySelectorAll('.payout-badge').forEach(badge => {
                    badge.textContent = 'Paid';
                    badge.className = 'badge bg-success-subtle text-success py-2 px-3 rounded-pill font-weight-bold payout-badge';
                });

                document.querySelectorAll('.action-cell').forEach(cell => {
                    cell.innerHTML = `
                        <button class="btn btn-light btn-sm text-secondary border px-3" disabled style="font-size: 13px; border-radius: 6px;">
                            Processed
                        </button>
                    `;
                });

                // Update Stats
                const paidStat = document.getElementById('stat-total-paid');
                const pendingStat = document.getElementById('stat-total-pending');
                const stickyCount = document.getElementById('sticky-pending-count');
                const stickyAmount = document.getElementById('sticky-pending-amount');

                let totalPaid = parseFloat(paidStat.textContent.replace(/,/g, ''));
                let totalPending = parseFloat(pendingStat.textContent.replace(/,/g, ''));

                totalPaid += totalPending;
                totalPending = 0;

                paidStat.textContent = totalPaid.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
                pendingStat.textContent = '0.00';
                stickyCount.textContent = '0';
                stickyAmount.textContent = '0.00';

                document.getElementById('bulk-payout-btn').disabled = true;

                alert(res.message);
            }
        });
    }
</script>
@endsection
