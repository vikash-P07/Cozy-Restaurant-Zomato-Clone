@extends('layouts.admin')

@section('title', 'FoodDash Admin - Customer Management')

@section('content')
<!-- Page Header -->
<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h2 class="h4 mb-1">Customers</h2>
        <p class="text-secondary mb-0">Manage customer accounts, status, and system access.</p>
    </div>
    <div class="d-flex gap-2">
        <form method="GET" action="/users/customers" class="d-flex gap-2" id="filterForm">
            <input type="text" name="search" class="form-control" placeholder="Search name/email/phone..." value="{{ request('search') }}" style="border-radius: 8px; width: 220px;">
            <select name="status" class="form-select w-auto" onchange="document.getElementById('filterForm').submit();" style="border-radius: 8px;">
                <option value="all" {{ request('status') == 'all' ? 'selected' : '' }}>All Status</option>
                <option value="active" {{ request('status') == 'active' ? 'selected' : '' }}>Active</option>
                <option value="blocked" {{ request('status') == 'blocked' ? 'selected' : '' }}>Blocked</option>
            </select>
            <button type="submit" class="btn btn-danger" style="background-color: var(--primary); border-radius: 8px;">Search</button>
        </form>
    </div>
</div>

<!-- Customer Table Container -->
<div class="card shadow-sm border mb-4" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead>
                <tr class="table-light" style="font-size: 13px;">
                    <th class="px-4 py-3 text-secondary font-weight-medium">Avatar</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Name & ID</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Email & Phone</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">Orders</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-end">Total Spent</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Joined Date</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">Status</th>
                    <th class="px-4 py-3 text-center text-secondary font-weight-medium">Actions</th>
                </tr>
            </thead>
            <tbody style="font-size: 14px;">
                @forelse($customers as $customer)
                <tr id="row-{{ $customer->id }}">
                    <td class="px-4 py-3">
                        <div class="rounded-circle bg-danger-subtle text-danger d-flex align-items-center justify-content-center font-weight-bold" style="width: 40px; height: 40px; justify-content: center; align-items: center; display: flex;">
                            {{ strtoupper(substr($customer->name, 0, 2)) }}
                        </div>
                    </td>
                    <td class="px-3 py-3">
                        <div class="font-weight-bold text-dark">{{ $customer->name }}</div>
                        <small class="text-muted">ID: #CUS-{{ 8900 + $customer->id }}</small>
                    </td>
                    <td class="px-3 py-3">
                        <div>{{ $customer->email }}</div>
                        <small class="text-muted">{{ $customer->phone ?? 'N/A' }}</small>
                    </td>
                    <td class="px-3 py-3 text-center font-weight-bold">{{ $customer->total_orders }}</td>
                    <td class="px-3 py-3 text-end font-weight-bold text-danger">₹{{ number_format($customer->total_spent ?? 0, 2) }}</td>
                    <td class="px-3 py-3 text-secondary">{{ $customer->created_at->format('M d, Y') }}</td>
                    <td class="px-3 py-3 text-center">
                        <div class="form-check form-switch d-inline-block">
                            <input class="form-check-input status-toggle" type="checkbox" role="switch" id="switch-{{ $customer->id }}" data-id="{{ $customer->id }}" {{ $customer->status == 'active' ? 'checked' : '' }}>
                            <label class="form-check-label text-{{ $customer->status == 'active' ? 'success' : 'muted' }} font-weight-bold ms-1" id="label-{{ $customer->id }}" for="switch-{{ $customer->id }}">
                                {{ ucfirst($customer->status) }}
                            </label>
                        </div>
                    </td>
                    <td class="px-4 py-3 text-center">
                        <div class="d-flex justify-content-center gap-1">
                            <button class="btn btn-light btn-sm text-secondary border d-flex align-items-center justify-content-center" onclick="viewProfile({{ $customer->id }})" title="View Details">
                                <span class="material-symbols-outlined" style="font-size: 18px;">visibility</span>
                            </button>
                            <button class="btn btn-light btn-sm text-danger border d-flex align-items-center justify-content-center btn-toggle-block" data-id="{{ $customer->id }}" title="Block/Unblock">
                                <span class="material-symbols-outlined" style="font-size: 18px;">block</span>
                            </button>
                        </div>
                    </td>
                </tr>
                @empty
                <tr>
                    <td colspan="8" class="text-center py-4 text-secondary">No customer records found.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>
    
    <!-- Pagination Footer -->
    <div class="p-3 border-top d-flex flex-column flex-sm-row justify-content-between align-items-center gap-3" style="background-color: var(--surface);">
        <p class="mb-0 text-secondary" style="font-size: 14px;">
            Showing <span class="font-weight-bold text-dark">{{ $customers->firstItem() ?? 0 }}</span> to <span class="font-weight-bold text-dark">{{ $customers->lastItem() ?? 0 }}</span> of <span class="font-weight-bold text-dark">{{ $customers->total() }}</span> entries
        </p>
        <div class="d-flex align-items-center">
            {{ $customers->appends(request()->query())->links('pagination::bootstrap-5') }}
        </div>
    </div>
</div>

<!-- Customer Profile Modal -->
<div class="modal fade" id="customerProfileModal" tabindex="-1" aria-labelledby="customerProfileModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content" style="border-radius: 12px; overflow: hidden;">
            <div class="modal-header bg-light">
                <h5 class="modal-title font-weight-bold text-dark" id="customerProfileModalLabel">Customer Profile Details</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body p-4" id="modalProfileContent">
                <!-- Loaded via AJAX -->
                <div class="text-center py-5">
                    <div class="spinner-border text-danger" role="status"></div>
                    <p class="mt-2 text-secondary">Loading profile data...</p>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    $(document).ready(function() {
        // Toggle Active / Blocked Status via SWITCH
        $('.status-toggle').on('change', function() {
            const id = $(this).data('id');
            const isChecked = $(this).is(':checked');
            updateCustomerStatus(id, isChecked);
        });

        // Toggle Active / Blocked via Block Button
        $('.btn-toggle-block').on('click', function() {
            const id = $(this).data('id');
            const switchEl = $('#switch-' + id);
            const isChecked = switchEl.is(':checked');
            switchEl.prop('checked', !isChecked).trigger('change');
        });
    });

    function updateCustomerStatus(id, activate) {
        fetch(`/api/admin/users/customers/${id}/toggle`, {
            method: 'PATCH',
            headers: {
                'X-CSRF-TOKEN': '{{ csrf_token() }}',
                'Content-Type': 'application/json'
            }
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                const label = $('#label-' + id);
                if (res.user_status === 'active') {
                    label.text('Active').removeClass('text-muted').addClass('text-success');
                    $('#switch-' + id).prop('checked', true);
                } else {
                    label.text('Blocked').removeClass('text-success').addClass('text-muted');
                    $('#switch-' + id).prop('checked', false);
                }
            }
        });
    }

    function viewProfile(id) {
        const modal = new bootstrap.Modal(document.getElementById('customerProfileModal'));
        modal.show();

        const content = document.getElementById('modalProfileContent');
        content.innerHTML = `
            <div class="text-center py-5">
                <div class="spinner-border text-danger" role="status"></div>
                <p class="mt-2 text-secondary">Loading profile data...</p>
            </div>
        `;

        fetch(`/api/admin/users/customers/${id}/profile`)
            .then(res => res.json())
            .then(res => {
                if (res.status === 'success') {
                    const data = res.data;
                    const user = data.user;

                    let addressesHtml = '';
                    if (user.addresses && user.addresses.length > 0) {
                        user.addresses.forEach(addr => {
                            addressesHtml += `
                                <div class="col-md-6 mb-2">
                                    <div class="p-3 border rounded bg-light" style="border-radius: 8px;">
                                        <div class="badge bg-secondary-subtle text-secondary text-uppercase mb-2 font-weight-bold" style="font-size:10px;">${addr.type || 'home'}</div>
                                        <p class="mb-0 text-dark font-weight-bold" style="font-size:13px;">${addr.address_line_1}</p>
                                        ${addr.address_line_2 ? `<small class="text-secondary">${addr.address_line_2}</small><br>` : ''}
                                        <small class="text-secondary font-weight-medium">${addr.city || ''}</small>
                                    </div>
                                </div>
                            `;
                        });
                    } else {
                        addressesHtml = '<p class="text-muted mb-0">No registered addresses found.</p>';
                    }

                    let ordersHtml = '';
                    if (data.orders && data.orders.length > 0) {
                        data.orders.forEach(o => {
                            let badgeClass = 'bg-secondary-subtle text-secondary';
                            if (o.status === 'Delivered') badgeClass = 'bg-success-subtle text-success';
                            if (o.status === 'Cancelled') badgeClass = 'bg-danger-subtle text-danger';

                            ordersHtml += `
                                <tr>
                                    <td class="font-weight-bold text-dark">#ORD-${1000 + o.id}</td>
                                    <td class="font-weight-bold text-secondary">${o.restaurant}</td>
                                    <td class="font-weight-bold text-danger text-end">₹${parseFloat(o.amount).toFixed(2)}</td>
                                    <td class="text-center">
                                        <span class="badge ${badgeClass} py-1 px-2.5 rounded-pill font-weight-bold" style="font-size:11px;">${o.status}</span>
                                    </td>
                                    <td class="text-secondary" style="font-size:13px;">${o.date}</td>
                                </tr>
                            `;
                        });
                    } else {
                        ordersHtml = '<tr><td colspan="5" class="text-center py-3 text-secondary">No order history available.</td></tr>';
                    }

                    content.innerHTML = `
                        <div class="row g-4 mb-4">
                            <!-- Left Summary Info -->
                            <div class="col-md-4 text-center border-end">
                                <div class="rounded-circle bg-danger-subtle text-danger d-flex align-items-center justify-content-center font-weight-bold mx-auto mb-3" style="width: 80px; height: 80px; font-size: 28px;">
                                    ${user.name.substring(0, 2).toUpperCase()}
                                </div>
                                <h5 class="font-weight-bold text-dark mb-1">${user.name}</h5>
                                <p class="text-secondary mb-3" style="font-size: 13px;">ID: #CUS-${8900 + user.id}</p>
                                <span class="badge ${user.status === 'active' ? 'bg-success-subtle text-success' : 'bg-secondary-subtle text-secondary'} py-2 px-3 rounded-pill font-weight-bold">${user.status.toUpperCase()}</span>
                            </div>
                            <!-- Right Detail Stats -->
                            <div class="col-md-8">
                                <h6 class="font-weight-bold text-dark border-bottom pb-2 mb-3">Account Details</h6>
                                <div class="row g-2 text-start">
                                    <div class="col-6">
                                        <small class="text-secondary d-block">Email Address</small>
                                        <strong class="text-dark">${user.email}</strong>
                                    </div>
                                    <div class="col-6">
                                        <small class="text-secondary d-block">Phone Number</small>
                                        <strong class="text-dark">${user.phone || 'N/A'}</strong>
                                    </div>
                                    <div class="col-6 mt-3">
                                        <small class="text-secondary d-block">Total Orders</small>
                                        <strong class="h5 text-dark font-weight-bold">${data.total_orders}</strong>
                                    </div>
                                    <div class="col-6 mt-3">
                                        <small class="text-secondary d-block">Total Spent</small>
                                        <strong class="h5 text-danger font-weight-bold">$${parseFloat(data.total_spent).toFixed(2)}</strong>
                                    </div>
                                    <div class="col-6 mt-3">
                                        <small class="text-secondary d-block">Wallet Balance</small>
                                        <strong class="h5 text-success font-weight-bold">$${user.wallet ? parseFloat(user.wallet.balance).toFixed(2) : '0.00'}</strong>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <!-- Addresses Section -->
                        <div class="mb-4">
                            <h6 class="font-weight-bold text-dark border-bottom pb-2 mb-3">Saved Addresses</h6>
                            <div class="row g-3">${addressesHtml}</div>
                        </div>

                        <!-- Recent Orders -->
                        <div>
                            <h6 class="font-weight-bold text-dark border-bottom pb-2 mb-3">Recent 10 Orders</h6>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0" style="font-size:13px;">
                                    <thead>
                                        <tr class="table-light">
                                            <th class="font-weight-bold text-secondary">Order ID</th>
                                            <th class="font-weight-bold text-secondary">Restaurant</th>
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
