@extends('layouts.admin')

@section('title', 'FoodDash Admin - Overall Orders')

@section('content')
<!-- Page Header -->
<div class="d-flex justify-content-between align-items-end mb-4">
    <div>
        <h2 class="h4 mb-1">Overall Orders</h2>
        <p class="text-secondary mb-0">Browse all orders grouped by date with delivery and cancellation parameters.</p>
    </div>
    <!-- Tabs/Filters -->
    <div class="btn-group border shadow-sm" style="border-radius: 8px; overflow: hidden; background-color: #FFFFFF;">
        <button type="button" class="btn btn-danger text-white px-4 py-2 border-0" id="btnDelivered" style="font-size: 14px; background-color: var(--primary);">
            Delivered Orders
        </button>
        <button type="button" class="btn btn-light text-dark px-4 py-2 border-0" id="btnCancelled" style="font-size: 14px;">
            Cancelled Orders
        </button>
    </div>
</div>

<!-- Orders Group Container -->
<div id="ordersContainer">
    <!-- Loaded via AJAX -->
</div>

<!-- Loading Skeleton -->
<div id="loadingSkeleton" class="text-center py-5 d-none">
    <div class="spinner-border text-danger" role="status">
        <span class="visually-hidden">Loading...</span>
    </div>
    <p class="text-secondary mt-2">Loading orders...</p>
</div>

<!-- Empty State Template -->
<div id="emptyState" class="card p-5 border text-center d-none" style="border-radius: 12px; background-color: #FFFFFF;">
    <span class="material-symbols-outlined text-muted mb-3" style="font-size: 48px;">receipt_long</span>
    <h5 class="h6 text-secondary mb-1">No Orders Found</h5>
    <p class="text-muted mb-0" id="emptyStateMessage" style="font-size: 13px;">There are no orders logged in the database.</p>
</div>
@endsection

@section('extra-js')
<script>
    let currentStatus = 'Delivered';

    function formatCurrency(num) {
        return '$' + parseFloat(num).toFixed(2).replace(/\d(?=(\d{3})+\.)/g, '$&,');
    }

    function fetchOverallOrders() {
        const container = document.getElementById('ordersContainer');
        const skeleton = document.getElementById('loadingSkeleton');
        const empty = document.getElementById('emptyState');

        container.innerHTML = '';
        skeleton.classList.remove('d-none');
        empty.classList.add('d-none');

        fetch(`/api/admin/orders/overall?status=${currentStatus}`)
            .then(res => res.json())
            .then(res => {
                skeleton.classList.add('d-none');
                if (res.status === 'success') {
                    const data = res.data;
                    if (data.length === 0) {
                        empty.classList.remove('d-none');
                        document.getElementById('emptyStateMessage').textContent = `There are no ${currentStatus.toLowerCase()} orders logged in the database.`;
                        return;
                    }

                    data.forEach(group => {
                        const groupDiv = document.createElement('div');
                        groupDiv.className = 'mb-4';

                        let tableRows = '';
                        group.orders.forEach(order => {
                            const badgeClass = order.status === 'Delivered' ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger';
                            tableRows += `
                                <tr>
                                    <td class="px-4 py-3 font-weight-bold text-danger">${order.order_code}</td>
                                    <td class="px-3 py-3 font-weight-medium text-dark">${order.customer_name}</td>
                                    <td class="px-3 py-3 text-secondary">${order.restaurant_name}</td>
                                    <td class="px-3 py-3 text-secondary">${order.delivery_partner_name}</td>
                                    <td class="px-3 py-3 text-end font-weight-bold text-dark">${formatCurrency(order.amount)}</td>
                                    <td class="px-3 py-3 text-center">
                                        <span class="badge ${badgeClass} py-2 px-3 rounded-pill font-weight-bold" style="font-size: 12px;">${order.status}</span>
                                    </td>
                                    <td class="px-4 py-3 text-center">
                                        <a href="/orders/tracking" class="btn btn-light btn-sm text-secondary border px-3" style="font-size: 13px;">
                                            Track Order
                                        </a>
                                    </td>
                                </tr>
                            `;
                        });

                        groupDiv.innerHTML = `
                            <div class="d-flex align-items-center gap-2 mb-3">
                                <span class="material-symbols-outlined text-secondary" style="font-size: 18px;">calendar_today</span>
                                <span class="font-weight-bold text-dark text-uppercase" style="font-size: 13px; letter-spacing: 0.5px;">${group.date}</span>
                                <span class="badge bg-light text-secondary border rounded-pill">${group.count} orders</span>
                            </div>

                            <div class="card shadow-sm border" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
                                <div class="table-responsive">
                                    <table class="table table-hover align-middle mb-0">
                                        <thead>
                                            <tr class="table-light" style="font-size: 13px;">
                                                <th class="px-4 py-3 text-secondary font-weight-medium">Order ID</th>
                                                <th class="px-3 py-3 text-secondary font-weight-medium">Customer</th>
                                                <th class="px-3 py-3 text-secondary font-weight-medium">Restaurant</th>
                                                <th class="px-3 py-3 text-secondary font-weight-medium">Delivery Partner</th>
                                                <th class="px-3 py-3 text-secondary font-weight-medium text-end">Amount</th>
                                                <th class="px-3 py-3 text-secondary font-weight-medium text-center">Status</th>
                                                <th class="px-4 py-3 text-center text-secondary font-weight-medium">Actions</th>
                                            </tr>
                                        </thead>
                                        <tbody style="font-size: 14px;">
                                            ${tableRows}
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        `;
                        container.appendChild(groupDiv);
                    });
                }
            });
    }

    document.getElementById('btnDelivered').addEventListener('click', function() {
        currentStatus = 'Delivered';
        this.className = 'btn btn-danger text-white px-4 py-2 border-0';
        this.style.backgroundColor = 'var(--primary)';
        const btnC = document.getElementById('btnCancelled');
        btnC.className = 'btn btn-light text-dark px-4 py-2 border-0';
        btnC.style.backgroundColor = '';
        fetchOverallOrders();
    });

    document.getElementById('btnCancelled').addEventListener('click', function() {
        currentStatus = 'Cancelled';
        this.className = 'btn btn-danger text-white px-4 py-2 border-0';
        this.style.backgroundColor = 'var(--primary)';
        const btnD = document.getElementById('btnDelivered');
        btnD.className = 'btn btn-light text-dark px-4 py-2 border-0';
        btnD.style.backgroundColor = '';
        fetchOverallOrders();
    });

    // Initial load
    fetchOverallOrders();
</script>
@endsection
