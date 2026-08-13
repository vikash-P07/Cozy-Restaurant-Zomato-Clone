@extends('layouts.admin')

@section('title', 'FoodDash Admin - Refund Management')

@section('content')
<!-- Page Header -->
<div class="mb-4">
    <h2 class="h4 mb-1">Refund Management</h2>
    <p class="text-secondary mb-0">Track customer refund requests, view reason logs, and approve/reject claims.</p>
</div>

<!-- KPI Cards -->
<div class="row g-3 mb-4">
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(226, 55, 68, 0.1); color: var(--primary); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">feedback</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 12px;">Total Refund Requests</small>
                <h4 class="h4 mb-0 font-weight-bold text-dark"><span id="stat-total-requests">{{ $totalRequests }}</span></h4>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(46, 125, 50, 0.1); color: var(--success); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined fill">payments</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 12px;">Total Refunded This Month</small>
                <h4 class="h4 mb-0 font-weight-bold text-success">₹<span id="stat-total-refunded">{{ number_format($totalRefunded, 2) }}</span></h4>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(252, 128, 25, 0.1); color: var(--secondary); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined fill">schedule</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 12px;">Pending Amount</small>
                <h4 class="h4 mb-0 font-weight-bold text-warning">₹<span id="stat-pending-amount">{{ number_format($pendingAmount, 2) }}</span></h4>
            </div>
        </div>
    </div>
</div>

<!-- Refunds Table -->
<div class="card shadow-sm border mb-4" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead>
                <tr class="table-light" style="font-size: 13px;">
                    <th class="px-4 py-3 text-secondary font-weight-medium">Order ID</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Customer Details</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-end">Amount</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Refund Reason</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Requested Date</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">Status</th>
                    <th class="px-4 py-3 text-center text-secondary font-weight-medium">Actions</th>
                </tr>
            </thead>
            <tbody style="font-size: 14px;">
                @foreach($refundRequests as $refund)
                <tr id="row-{{ $refund['id'] ?? 'temp' }}" data-amount="{{ $refund['amount'] }}">
                    <td class="px-4 py-3 font-weight-bold text-dark">{{ $refund['order_id'] }}</td>
                    <td class="px-3 py-3">
                        <div class="d-flex align-items-center gap-2">
                            <div class="rounded-circle bg-danger-subtle text-danger d-flex align-items-center justify-content-center font-weight-bold" style="width: 32px; height: 32px; font-size: 12px; justify-content: center; align-items: center; display: flex;">
                                {{ strtoupper(substr($refund['customer'], 0, 2)) }}
                            </div>
                            <span class="font-weight-bold text-dark">{{ $refund['customer'] }}</span>
                        </div>
                    </td>
                    <td class="px-3 py-3 text-end font-weight-bold text-danger">₹{{ number_format($refund['amount'], 2) }}</td>
                    <td class="px-3 py-3 text-secondary reason-cell" style="max-width: 250px; font-size: 13px;">{{ $refund['reason'] }}</td>
                    <td class="px-3 py-3 text-secondary">{{ $refund['date'] }}</td>
                    <td class="px-3 py-3 text-center">
                        @php
                            $badgeClass = 'bg-warning-subtle text-warning';
                            if ($refund['status'] === 'Approved') $badgeClass = 'bg-success-subtle text-success';
                            if ($refund['status'] === 'Rejected') $badgeClass = 'bg-danger-subtle text-danger';
                        @endphp
                        <span class="badge {{ $badgeClass }} py-2 px-3 rounded-pill font-weight-bold status-badge">
                            {{ $refund['status'] }}
                        </span>
                    </td>
                    <td class="px-4 py-3 text-center action-cell">
                        <div class="d-flex justify-content-center gap-1">
                            @if($refund['status'] == 'Pending' && isset($refund['id']))
                            <button class="btn btn-danger btn-sm px-3" onclick="decideRefund({{ $refund['id'] }}, 'Approved')" style="background-color: var(--primary); border-color: var(--primary); font-size: 13px; border-radius: 6px;" title="Approve Refund Claim">
                                Approve
                            </button>
                            <button class="btn btn-outline-secondary btn-sm px-3" onclick="decideRefund({{ $refund['id'] }}, 'Rejected')" style="font-size: 13px; border-radius: 6px;" title="Reject Refund Claim">
                                Reject
                            </button>
                            @else
                            <button class="btn btn-light btn-sm text-secondary border px-3" disabled style="font-size: 13px; border-radius: 6px;">
                                Processed
                            </button>
                            @endif
                        </div>
                    </td>
                </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    function decideRefund(id, targetStatus) {
        let reason = '';
        if (targetStatus === 'Rejected') {
            reason = prompt('Please enter the reason for rejecting this refund request:');
            if (reason === null) return;
            if (!reason.trim()) {
                alert('A reason is required to reject refund requests.');
                return;
            }
        }

        fetch(`/api/orders/${id}/refund`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({
                status: targetStatus,
                reason: reason
            })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                const row = document.getElementById('row-' + id);
                const amount = parseFloat(row.getAttribute('data-amount'));

                // Update Row Status Badge
                const badge = row.querySelector('.status-badge');
                badge.textContent = targetStatus;
                badge.className = 'badge py-2 px-3 rounded-pill font-weight-bold status-badge ' + 
                    (targetStatus === 'Approved' ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger');

                // Update Action cell buttons
                row.querySelector('.action-cell').innerHTML = `
                    <button class="btn btn-light btn-sm text-secondary border px-3" disabled style="font-size: 13px; border-radius: 6px;">
                        Processed
                    </button>
                `;

                // Update reason text cell if rejected
                if (targetStatus === 'Rejected' && reason) {
                    row.querySelector('.reason-cell').textContent = reason;
                }

                // Update stats counter cards
                const refundedStat = document.getElementById('stat-total-refunded');
                const pendingStat = document.getElementById('stat-pending-amount');

                let totalRefunded = parseFloat(refundedStat.textContent.replace(/,/g, ''));
                let totalPending = parseFloat(pendingStat.textContent.replace(/,/g, ''));

                if (targetStatus === 'Approved') {
                    totalRefunded += amount;
                }
                totalPending -= amount;

                refundedStat.textContent = totalRefunded.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
                pendingStat.textContent = totalPending.toLocaleString('en-IN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });

                alert(res.message);
            }
        });
    }
</script>
@endsection
