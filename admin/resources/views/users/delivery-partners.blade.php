@extends('layouts.admin')

@section('title', 'FoodDash Admin - Delivery Partner Management')

@section('extra-css')
<style>
    .vehicle-icon {
        color: var(--primary);
    }
</style>
@endsection

@section('content')
<!-- Page Header -->
<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h2 class="h4 mb-1">Delivery Partners</h2>
        <p class="text-secondary mb-0">Manage and monitor your delivery fleet logistics.</p>
    </div>
</div>

<!-- Summary Strip -->
<div class="row g-3 mb-4">
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(226, 55, 68, 0.1); color: var(--primary); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">group</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 12px;">Total Partners</small>
                <h4 class="h4 mb-0 font-weight-bold">{{ number_format($totalCount) }}</h4>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(46, 125, 50, 0.1); color: var(--success); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined fill">bolt</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 12px;">Online Now</small>
                <h4 class="h4 mb-0 font-weight-bold text-success">{{ number_format($onlineCount) }}</h4>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(252, 128, 25, 0.1); color: var(--secondary); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">fact_check</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 12px;">Pending KYC</small>
                <h4 class="h4 mb-0 font-weight-bold text-warning">{{ $pendingKyc }}</h4>
            </div>
        </div>
    </div>
</div>

<!-- Filter Bar -->
<div class="card p-3 mb-4 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
    <form method="GET" action="{{ url('/users/delivery-partners') }}" class="row g-2">
        <div class="col-12 col-md-5">
            <div class="input-group">
                <span class="input-group-text bg-light border-end-0" style="border-radius: 8px 0 0 8px;">
                    <span class="material-symbols-outlined text-muted" style="font-size: 20px;">search</span>
                </span>
                <input type="text" name="search" class="form-control bg-light border-start-0" placeholder="Search by name or phone..." value="{{ request('search') }}" style="border-radius: 0 8px 8px 0;">
            </div>
        </div>
        <div class="col-6 col-md-3">
            <select name="status" class="form-select bg-light" style="border-radius: 8px;">
                <option value="all" {{ !$status || $status == 'all' ? 'selected' : '' }}>Status: All</option>
                <option value="active" {{ $status == 'active' ? 'selected' : '' }}>Active</option>
                <option value="offline" {{ $status == 'offline' ? 'selected' : '' }}>Offline</option>
                <option value="suspended" {{ $status == 'suspended' ? 'selected' : '' }}>Suspended</option>
            </select>
        </div>
        <div class="col-6 col-md-3">
            <select name="city" class="form-select bg-light" style="border-radius: 8px;">
                <option value="">City: All</option>
                <option value="Mumbai" {{ $city == 'Mumbai' ? 'selected' : '' }}>Mumbai</option>
                <option value="Delhi" {{ $city == 'Delhi' ? 'selected' : '' }}>Delhi</option>
                <option value="Bangalore" {{ $city == 'Bangalore' ? 'selected' : '' }}>Bangalore</option>
            </select>
        </div>
        <div class="col-12 col-md-1 d-grid">
            <button type="submit" class="btn btn-danger" style="background-color: var(--primary); border-radius: 8px;">Filter</button>
        </div>
    </form>
</div>

<!-- Data Table Container -->
<div class="card shadow-sm border mb-4" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead>
                <tr class="table-light" style="font-size: 13px;">
                    <th class="px-4 py-3 text-secondary font-weight-medium">Partner</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Contact</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">Vehicle</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">City</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">Total Deliveries</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Rating</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Status</th>
                    <th class="px-4 py-3 text-end text-secondary font-weight-medium">Actions</th>
                </tr>
            </thead>
            <tbody style="font-size: 14px;">
                @forelse($partners as $partner)
                <tr>
                    <td class="px-4 py-3">
                        <div class="d-flex align-items-center gap-2">
                            <div class="rounded-circle bg-danger-subtle text-danger d-flex align-items-center justify-content-center font-weight-bold" style="width: 40px; height: 40px; justify-content: center; align-items: center; display: flex;">
                                {{ strtoupper(substr($partner->name, 0, 2)) }}
                            </div>
                            <span class="font-weight-bold text-dark">{{ $partner->name }}</span>
                        </div>
                    </td>
                    <td class="px-3 py-3 text-secondary">{{ $partner->phone }}</td>
                    <td class="px-3 py-3 text-center">
                        @if(strtolower($partner->vehicle_type) == 'bike' || strtolower($partner->vehicle_type) == 'scooter')
                            <span class="material-symbols-outlined vehicle-icon" title="Scooter">moped</span>
                        @elseif(strtolower($partner->vehicle_type) == 'car')
                            <span class="material-symbols-outlined vehicle-icon" title="Car">directions_car</span>
                        @else
                            <span class="material-symbols-outlined vehicle-icon" title="Bicycle">pedal_bike</span>
                        @endif
                    </td>
                    <td class="px-3 py-3 text-secondary">{{ $partner->city }}</td>
                    <td class="px-3 py-3 text-center font-weight-bold">{{ number_format($partner->total_deliveries ?? 0) }}</td>
                    <td class="px-3 py-3">
                        <span class="badge bg-success-subtle text-success py-1 px-2 font-weight-bold d-inline-flex align-items-center gap-1">
                            {{ number_format($partner->rating, 1) }} <span class="material-symbols-outlined !text-[12px] fill">star</span>
                        </span>
                    </td>
                    <td class="px-3 py-3">
                        @php
                            $badgeClass = 'bg-success-subtle text-success';
                            if (strtolower($partner->status) == 'offline') $badgeClass = 'bg-secondary-subtle text-secondary';
                            elseif (strtolower($partner->status) == 'suspended') $badgeClass = 'bg-danger-subtle text-danger';
                        @endphp
                        <span class="badge py-2 px-3 {{ $badgeClass }} text-uppercase font-weight-bold">
                            {{ $partner->status }}
                        </span>
                    </td>
                    <td class="px-4 py-3 text-end">
                        <button class="btn btn-light btn-sm text-secondary border d-flex align-items-center justify-content-center ms-auto" onclick="viewPartnerProfile({{ $partner->id }})">
                            <span class="material-symbols-outlined" style="font-size: 18px;">visibility</span>
                        </button>
                    </td>
                </tr>
                @empty
                <tr>
                    <td colspan="8" class="text-center py-4 text-secondary">No delivery partners found.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>

<!-- Delivery Partner Profile Modal -->
<div class="modal fade" id="partnerProfileModal" tabindex="-1" aria-labelledby="partnerProfileModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content" style="border-radius: 12px; overflow: hidden;">
            <div class="modal-header bg-light">
                <h5 class="modal-title font-weight-bold text-dark" id="partnerProfileModalLabel">Delivery Partner Profile</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body p-4" id="modalPartnerContent">
                <div class="text-center py-5">
                    <div class="spinner-border text-danger" role="status"></div>
                    <p class="mt-2 text-secondary">Loading partner data...</p>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    function viewPartnerProfile(id) {
        const modal = new bootstrap.Modal(document.getElementById('partnerProfileModal'));
        modal.show();

        const content = document.getElementById('modalPartnerContent');
        content.innerHTML = `
            <div class="text-center py-5">
                <div class="spinner-border text-danger" role="status"></div>
                <p class="mt-2 text-secondary">Loading partner data...</p>
            </div>
        `;

        fetch(`/api/admin/users/delivery-partners/${id}/profile`)
            .then(res => res.json())
            .then(res => {
                if (res.status === 'success') {
                    const data = res.data;
                    const partner = data.partner;

                    let ordersHtml = '';
                    if (data.orders && data.orders.length > 0) {
                        data.orders.forEach(o => {
                            let badgeClass = 'bg-secondary-subtle text-secondary';
                            if (o.status === 'Delivered') badgeClass = 'bg-success-subtle text-success';
                            if (o.status === 'Cancelled') badgeClass = 'bg-danger-subtle text-danger';

                            ordersHtml += `
                                <tr>
                                    <td class="font-weight-bold text-dark">#ORD-${1000 + o.id}</td>
                                    <td class="font-weight-bold text-secondary">${o.customer}</td>
                                    <td class="font-weight-bold text-danger text-end">₹${parseFloat(o.amount).toFixed(2)}</td>
                                    <td class="text-center">
                                        <span class="badge ${badgeClass} py-1 px-2.5 rounded-pill font-weight-bold" style="font-size:11px;">${o.status}</span>
                                    </td>
                                    <td class="text-secondary" style="font-size:13px;">${o.date}</td>
                                </tr>
                            `;
                        });
                    } else {
                        ordersHtml = '<tr><td colspan="5" class="text-center py-3 text-secondary">No delivery history available.</td></tr>';
                    }

                    content.innerHTML = `
                        <div class="row g-4 mb-4">
                            <div class="col-md-4 text-center border-end">
                                <div class="rounded-circle bg-danger-subtle text-danger d-flex align-items-center justify-content-center font-weight-bold mx-auto mb-3" style="width: 80px; height: 80px; font-size: 28px;">
                                    ${partner.name.substring(0, 2).toUpperCase()}
                                </div>
                                <h5 class="font-weight-bold text-dark mb-1">${partner.name}</h5>
                                <p class="text-secondary mb-3" style="font-size: 13px;">Partner ID: #DP-${7700 + partner.id}</p>
                                <span class="badge ${partner.status.toLowerCase() === 'active' ? 'bg-success-subtle text-success' : 'bg-secondary-subtle text-secondary'} py-2 px-3 rounded-pill font-weight-bold">${partner.status.toUpperCase()}</span>
                            </div>
                            <div class="col-md-8">
                                <h6 class="font-weight-bold text-dark border-bottom pb-2 mb-3">Partner Information</h6>
                                <div class="row g-3 text-start">
                                    <div class="col-6">
                                        <small class="text-secondary d-block">Phone Number</small>
                                        <strong class="text-dark">${partner.phone}</strong>
                                    </div>
                                    <div class="col-6">
                                        <small class="text-secondary d-block">Email Address</small>
                                        <strong class="text-dark">${partner.email || 'N/A'}</strong>
                                    </div>
                                    <div class="col-6">
                                        <small class="text-secondary d-block">City</small>
                                        <strong class="text-dark">${partner.city || 'N/A'}</strong>
                                    </div>
                                    <div class="col-6">
                                        <small class="text-secondary d-block">KYC Status</small>
                                        <strong class="text-warning">${partner.kyc_status || 'Pending'}</strong>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Vehicle & Documents -->
                        <div class="mb-4">
                            <h6 class="font-weight-bold text-dark border-bottom pb-2 mb-3">Vehicle & Documents</h6>
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <div class="p-3 border rounded bg-light" style="border-radius: 8px;">
                                        <small class="text-secondary d-block">Vehicle Info</small>
                                        <strong class="text-dark text-capitalize">${partner.vehicle_type || 'Scooter'} (${partner.vehicle_number || 'N/A'})</strong>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="p-3 border rounded bg-light" style="border-radius: 8px;">
                                        <small class="text-secondary d-block">Documents</small>
                                        <strong class="text-dark">RC Number: ${partner.rc_number || 'N/A'}</strong>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Delivery History -->
                        <div>
                            <h6 class="font-weight-bold text-dark border-bottom pb-2 mb-3">Recent 10 Deliveries</h6>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0" style="font-size:13px;">
                                    <thead>
                                        <tr class="table-light">
                                            <th class="font-weight-bold text-secondary">Order ID</th>
                                            <th class="font-weight-bold text-secondary">Customer</th>
                                            <th class="font-weight-bold text-secondary text-end">Amount</th>
                                            <th class="font-weight-bold text-secondary text-center">Status</th>
                                            <th class="font-weight-bold text-secondary">Date & Time</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        ${ordersHtml}
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    `;
                }
            });
    }
</script>
@endsection
