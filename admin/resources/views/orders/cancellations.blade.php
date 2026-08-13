@extends('layouts.admin')

@section('title', 'FoodDash Admin - Zomato 2 Cancellations List')

@section('content')
<!-- Page Header -->
<div class="mb-4">
    <h2 class="h4 mb-1">Cancellation Management</h2>
    <p class="text-secondary mb-0">Monitor cancellation rates, analyze cancellation reasons, and process refunds.</p>
</div>

<!-- Analytics Strip -->
<div class="card p-3 mb-4 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
    <div class="row align-items-center">
        <div class="col-12 col-md-4 border-end">
            <div class="d-flex align-items-center gap-2">
                <span class="material-symbols-outlined text-danger" style="font-size: 24px;">cancel</span>
                <div>
                    <small class="text-secondary d-block" style="font-size: 11px;">Average Cancellation Rate</small>
                    <h4 class="h5 mb-0 font-weight-bold text-dark d-flex align-items-center gap-1">
                        {{ $cancellationRate }}%
                        <span class="material-symbols-outlined text-success" style="font-size: 16px;">trending_down</span>
                        <small class="text-success font-weight-normal" style="font-size: 11px;">-0.4% from last week</small>
                    </h4>
                </div>
            </div>
        </div>
        <div class="col-12 col-md-4 border-end ps-md-4 mt-3 mt-md-0">
            <small class="text-secondary d-block" style="font-size: 11px;">Total Cancelled Orders (This Filter)</small>
            <h4 class="h5 mb-0 font-weight-bold text-dark">{{ count($cancelledOrders) }} Orders</h4>
        </div>
        <div class="col-12 col-md-4 ps-md-4 mt-3 mt-md-0">
            <small class="text-secondary d-block" style="font-size: 11px;">Total Refund Liabilities</small>
            <h4 class="h5 mb-0 font-weight-bold text-danger">₹{{ number_format($cancelledOrders->sum('amount'), 2) }}</h4>
        </div>
    </div>
</div>

<!-- Filters -->
<div class="mb-4 d-flex justify-content-between align-items-center flex-wrap gap-2">
    <div class="d-flex gap-2 flex-wrap">
        <a href="{{ url('/orders/cancellations?filter=All') }}" class="btn btn-sm px-3 py-2 rounded-pill font-weight-bold shadow-sm border {{ $filter == 'All' ? 'btn-danger text-white' : 'btn-light text-secondary' }}" style="font-size: 13px; {{ $filter == 'All' ? 'background-color: var(--primary) !important;' : '' }}">
            All Cancellations
        </a>
        <a href="{{ url('/orders/cancellations?filter=Customer') }}" class="btn btn-sm px-3 py-2 rounded-pill font-weight-bold shadow-sm border {{ $filter == 'Customer' ? 'btn-danger text-white' : 'btn-light text-secondary' }}" style="font-size: 13px; {{ $filter == 'Customer' ? 'background-color: var(--primary) !important;' : '' }}">
            Customer Cancelled
        </a>
        <a href="{{ url('/orders/cancellations?filter=Restaurant') }}" class="btn btn-sm px-3 py-2 rounded-pill font-weight-bold shadow-sm border {{ $filter == 'Restaurant' ? 'btn-danger text-white' : 'btn-light text-secondary' }}" style="font-size: 13px; {{ $filter == 'Restaurant' ? 'background-color: var(--primary) !important;' : '' }}">
            Restaurant Cancelled
        </a>
        <a href="{{ url('/orders/cancellations?filter=Admin') }}" class="btn btn-sm px-3 py-2 rounded-pill font-weight-bold shadow-sm border {{ $filter == 'Admin' ? 'btn-danger text-white' : 'btn-light text-secondary' }}" style="font-size: 13px; {{ $filter == 'Admin' ? 'background-color: var(--primary) !important;' : '' }}">
            Admin Cancelled
        </a>
    </div>
</div>

<!-- Cancellations Table -->
<div class="card shadow-sm border mb-4" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead>
                <tr class="table-light" style="font-size: 13px;">
                    <th class="px-4 py-3 text-secondary font-weight-medium">Order ID</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Customer</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Restaurant</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">Cancelled By</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Reason</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-end">Amount</th>
                    <th class="px-4 py-3 text-secondary font-weight-medium">Cancellation Date</th>
                </tr>
            </thead>
            <tbody style="font-size: 14px;">
                @foreach($cancelledOrders as $order)
                <tr>
                    <td class="px-4 py-3 font-weight-bold text-dark">{{ $order['order_id'] }}</td>
                    <td class="px-3 py-3 font-weight-bold text-dark">{{ $order['customer'] }}</td>
                    <td class="px-3 py-3 text-secondary">{{ $order['restaurant'] }}</td>
                    <td class="px-3 py-3 text-center">
                        @if($order['cancelled_by'] == 'Customer')
                        <span class="badge bg-warning-subtle text-warning py-2 px-3 rounded-pill font-weight-bold">Customer</span>
                        @elseif($order['cancelled_by'] == 'Restaurant')
                        <span class="badge bg-danger-subtle text-danger py-2 px-3 rounded-pill font-weight-bold">Restaurant</span>
                        @else
                        <span class="badge bg-secondary-subtle text-dark py-2 px-3 rounded-pill font-weight-bold">Admin</span>
                        @endif
                    </td>
                    <td class="px-3 py-3 text-secondary" style="max-width: 250px; font-size: 13px;">{{ $order['reason'] }}</td>
                    <td class="px-3 py-3 text-end font-weight-bold text-dark">₹{{ number_format($order['amount'], 2) }}</td>
                    <td class="px-4 py-3 text-secondary">{{ $order['date'] }}</td>
                </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>
@endsection
