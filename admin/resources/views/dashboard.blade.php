@extends('layouts.admin')

@section('title', 'COZY Admin Dashboard')

@section('content')
<!-- Page Title and CTA -->
<div class="d-flex justify-content-between align-items-end mb-4">
    <div>
        <h2 class="h4 mb-1">Dashboard Overview</h2>
        <p class="text-secondary mb-0">Here's what's happening with COZY today.</p>
    </div>
    <div class="d-flex gap-2">
        <button class="btn btn-outline-secondary d-flex align-items-center gap-2" style="font-size: 14px;">
            <span class="material-symbols-outlined" style="font-size: 18px;">calendar_today</span>
            Today, {{ now()->format('M d') }}
        </button>
        <button class="btn btn-danger d-flex align-items-center gap-2" style="font-size: 14px; background-color: var(--primary); border-color: var(--primary);">
            <span class="material-symbols-outlined" style="font-size: 18px;">download</span>
            Export Report
        </button>
    </div>
</div>

<!-- KPI Grid -->
<div class="row g-3 mb-4">
    <!-- Total Orders -->
    <div class="col-12 col-sm-6 col-lg">
        <div class="kpi-card hover-primary h-100">
            <div class="d-flex justify-content-between align-items-start mb-3">
                <div class="icon-circle" style="background-color: rgba(226, 55, 68, 0.1); color: var(--primary);">
                    <span class="material-symbols-outlined">shopping_bag</span>
                </div>
                <span class="badge d-flex align-items-center gap-1" id="ordersChangeBadge">
                    <span class="material-symbols-outlined" style="font-size: 14px;" id="ordersTrendIcon">trending_up</span>
                    <span id="ordersChangeText">0.0%</span>
                </span>
            </div>
            <h3 class="h3 mb-1 font-weight-bold" id="kpiTotalOrders">0</h3>
            <p class="text-secondary mb-0">Total Orders</p>
        </div>
    </div>

    <!-- Revenue -->
    <div class="col-12 col-sm-6 col-lg">
        <div class="kpi-card hover-secondary h-100">
            <div class="d-flex justify-content-between align-items-start mb-3">
                <div class="icon-circle" style="background-color: rgba(252, 128, 25, 0.1); color: var(--secondary);">
                    <span class="material-symbols-outlined">payments</span>
                </div>
                <span class="badge d-flex align-items-center gap-1" id="revenueChangeBadge">
                    <span class="material-symbols-outlined" style="font-size: 14px;" id="revenueTrendIcon">trending_up</span>
                    <span id="revenueChangeText">0.0%</span>
                </span>
            </div>
            <h3 class="h3 mb-1 font-weight-bold" id="kpiTotalRevenue">₹0.00</h3>
            <p class="text-secondary mb-0">Revenue</p>
        </div>
    </div>

    <!-- Active Users -->
    <div class="col-12 col-sm-6 col-lg">
        <div class="kpi-card hover-success h-100">
            <div class="d-flex justify-content-between align-items-start mb-3">
                <div class="icon-circle" style="background-color: rgba(46, 125, 50, 0.1); color: var(--success);">
                    <span class="material-symbols-outlined">group</span>
                </div>
                <span class="badge d-flex align-items-center gap-1" id="usersChangeBadge">
                    <span class="material-symbols-outlined" style="font-size: 14px;" id="usersTrendIcon">trending_up</span>
                    <span id="usersChangeText">0.0%</span>
                </span>
            </div>
            <h3 class="h3 mb-1 font-weight-bold" id="kpiActiveUsers">0</h3>
            <p class="text-secondary mb-0">Active Users</p>
        </div>
    </div>

    <!-- Restaurants -->
    <div class="col-12 col-sm-6 col-lg">
        <div class="kpi-card hover-warning h-100">
            <div class="d-flex justify-content-between align-items-start mb-3">
                <div class="icon-circle" style="background-color: rgba(245, 166, 35, 0.1); color: var(--warning);">
                    <span class="material-symbols-outlined">storefront</span>
                </div>
                <span class="badge d-flex align-items-center gap-1" id="restaurantsChangeBadge">
                    <span class="material-symbols-outlined" style="font-size: 14px;" id="restaurantsTrendIcon">trending_up</span>
                    <span id="restaurantsChangeText">0.0%</span>
                </span>
            </div>
            <h3 class="h3 mb-1 font-weight-bold" id="kpiRestaurants">0</h3>
            <p class="text-secondary mb-0">Restaurants</p>
        </div>
    </div>

    <!-- Delivery Partners -->
    <div class="col-12 col-sm-6 col-lg">
        <div class="kpi-card hover-primary h-100">
            <div class="d-flex justify-content-between align-items-start mb-3">
                <div class="icon-circle" style="background-color: rgba(226, 55, 68, 0.1); color: var(--primary);">
                    <span class="material-symbols-outlined">electric_moped</span>
                </div>
                <span class="badge d-flex align-items-center gap-1" id="partnersChangeBadge">
                    <span class="material-symbols-outlined" style="font-size: 14px;" id="partnersTrendIcon">trending_up</span>
                    <span id="partnersChangeText">0.0%</span>
                </span>
            </div>
            <h3 class="h3 mb-1 font-weight-bold" id="kpiPartners">0</h3>
            <p class="text-secondary mb-0">Delivery Partners</p>
        </div>
    </div>
</div>

<!-- Charts Section -->
<div class="row g-4 mb-4">
    <!-- Line Chart -->
    <div class="col-12 col-lg-8">
        <div class="card p-3 h-100 border shadow-sm" style="border-radius: 12px;">
            <div class="d-flex justify-content-between align-items-center mb-3 pb-2 border-bottom">
                <h3 class="h6 mb-0 font-weight-bold text-uppercase" style="font-size: 14px; letter-spacing: 0.5px;">Orders & Revenue Trends</h3>
                <div class="btn-group btn-group-sm" role="group" aria-label="Period Toggle">
                    <button type="button" class="btn btn-outline-danger" id="btnPeriodWeekly">Weekly</button>
                    <button type="button" class="btn btn-danger active" id="btnPeriodMonthly">Monthly</button>
                </div>
            </div>
            <div style="height: 280px; position: relative;">
                <canvas id="ordersRevenueChart"></canvas>
            </div>
        </div>
    </div>

    <!-- Donut Chart -->
    <div class="col-12 col-lg-4">
        <div class="card p-3 h-100 border shadow-sm" style="border-radius: 12px;">
            <div class="d-flex justify-content-between align-items-center mb-3 pb-2 border-bottom">
                <h3 class="h6 mb-0 font-weight-bold text-uppercase" style="font-size: 14px; letter-spacing: 0.5px;">Order Status Breakdown</h3>
            </div>
            <div class="d-flex flex-column align-items-center justify-content-center h-100">
                <div style="height: 180px; width: 100%; position: relative;" class="mb-3 d-flex justify-content-center">
                    <canvas id="statusDonutChart"></canvas>
                </div>
                <div class="w-100 px-3">
                    <div class="d-flex justify-content-between align-items-center mb-1" style="font-size: 13px;">
                        <span class="d-flex align-items-center gap-2"><span style="width: 10px; height: 10px; border-radius: 50%; background-color: var(--success); display: inline-block;"></span> Delivered</span>
                        <strong id="donutDeliveredCount">0 orders</strong>
                    </div>
                    <div class="d-flex justify-content-between align-items-center mb-1" style="font-size: 13px;">
                        <span class="d-flex align-items-center gap-2"><span style="width: 10px; height: 10px; border-radius: 50%; background-color: var(--secondary); display: inline-block;"></span> Preparing / Way</span>
                        <strong id="donutActiveCount">0 orders</strong>
                    </div>
                    <div class="d-flex justify-content-between align-items-center" style="font-size: 13px;">
                        <span class="d-flex align-items-center gap-2"><span style="width: 10px; height: 10px; border-radius: 50%; background-color: var(--primary); display: inline-block;"></span> Cancelled</span>
                        <strong id="donutCancelledCount">0 orders</strong>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Recent Orders Table -->
<div class="card shadow-sm mb-4 border" style="border-radius: 12px; overflow: hidden;">
    <div class="p-3 border-bottom d-flex justify-content-between align-items-center" style="background-color: var(--surface);">
        <h3 class="h6 mb-0 font-weight-bold text-uppercase" style="font-size: 14px; letter-spacing: 0.5px;">Recent Orders</h3>
        <a href="{{ url('/orders/overall') }}" class="btn btn-link p-0 text-danger font-weight-bold d-flex align-items-center gap-1 text-decoration-none" style="font-size: 13px;">
            View All
            <span class="material-symbols-outlined" style="font-size: 16px;">arrow_forward</span>
        </a>
    </div>
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead>
                <tr class="table-light" style="font-size: 13px;">
                    <th class="px-4 py-3 text-secondary font-weight-medium">Order ID</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Customer</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Restaurant</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Amount</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Status</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Time</th>
                    <th class="px-4 py-3 text-center text-secondary font-weight-medium">Action</th>
                </tr>
            </thead>
            <tbody style="font-size: 14px;" id="recentOrdersTableBody">
                <!-- Loaded via AJAX -->
            </tbody>
        </table>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    let currentPeriod = 'monthly';
    let lineChart = null;
    let donutChart = null;

    function formatNumber(num) {
        return num.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
    }

    function formatCurrency(num) {
        return '₹' + parseFloat(num).toFixed(2).replace(/\d(?=(\d{3})+\.)/g, '$&,');
    }

    function updateKpiCard(kpiName, value, change, isCurrency = false) {
        const valueEl = document.getElementById('kpi' + kpiName);
        const changeTextEl = document.getElementById(kpiName.toLowerCase() + 'ChangeText');
        const changeBadgeEl = document.getElementById(kpiName.toLowerCase() + 'ChangeBadge');
        const trendIconEl = document.getElementById(kpiName.toLowerCase() + 'TrendIcon');

        if (valueEl) {
            valueEl.textContent = isCurrency ? formatCurrency(value) : formatNumber(value);
        }

        if (changeTextEl) {
            changeTextEl.textContent = Math.abs(change).toFixed(1) + '%';
        }

        if (changeBadgeEl && trendIconEl) {
            if (change >= 0) {
                changeBadgeEl.className = 'badge text-success bg-success-subtle d-flex align-items-center gap-1';
                trendIconEl.textContent = 'trending_up';
            } else {
                changeBadgeEl.className = 'badge text-danger bg-danger-subtle d-flex align-items-center gap-1';
                trendIconEl.textContent = 'trending_down';
            }
        }
    }

    function fetchDashboardStats(showLoader = false) {
        Promise.all([
            fetch('/api/admin/dashboard').then(res => res.json()),
            fetch(`/api/admin/dashboard/revenue-chart?period=${currentPeriod}`).then(res => res.json()),
            fetch('/api/admin/dashboard/order-status').then(res => res.json()),
            fetch('/api/admin/dashboard/recent-orders').then(res => res.json())
        ]).then(([kpiRes, revenueRes, statusRes, ordersRes]) => {
            if (kpiRes.status === 'success' && revenueRes.status === 'success' && statusRes.status === 'success' && ordersRes.status === 'success') {
                const kpiData = kpiRes.data;
                const revenueData = revenueRes.data;
                const statusData = statusRes.data;
                const ordersData = ordersRes.data;

                // 1. Update KPI cards
                updateKpiCard('TotalOrders', kpiData.orders.total, kpiData.orders.change);
                updateKpiCard('TotalRevenue', kpiData.revenue.total, kpiData.revenue.change, true);
                updateKpiCard('ActiveUsers', kpiData.users.total, kpiData.users.change);
                updateKpiCard('Restaurants', kpiData.restaurants.total, kpiData.restaurants.change);
                updateKpiCard('Partners', kpiData.partners.total, kpiData.partners.change);

                // 2. Render Line Chart
                const labels = revenueData.map(item => item.date);
                const orderChartData = revenueData.map(item => item.orders);
                const revenueChartData = revenueData.map(item => item.revenue);

                const ctxLine = document.getElementById('ordersRevenueChart').getContext('2d');
                if (lineChart) {
                    lineChart.destroy();
                }
                lineChart = new Chart(ctxLine, {
                    type: 'line',
                    data: {
                        labels: labels,
                        datasets: [
                            {
                                label: 'Revenue (₹)',
                                data: revenueChartData,
                                borderColor: '#FC8019',
                                backgroundColor: 'rgba(252, 128, 25, 0.1)',
                                fill: true,
                                tension: 0.4,
                                borderWidth: 2,
                                yAxisID: 'y'
                            },
                            {
                                label: 'Orders Count',
                                data: orderChartData,
                                borderColor: '#E23744',
                                backgroundColor: 'rgba(226, 55, 68, 0.1)',
                                fill: true,
                                tension: 0.4,
                                borderWidth: 2,
                                yAxisID: 'y1'
                            }
                        ]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: {
                                position: 'top',
                                labels: { font: { family: 'Inter', size: 12 } }
                            }
                        },
                        scales: {
                            x: { grid: { display: false } },
                            y: {
                                type: 'linear',
                                display: true,
                                position: 'left',
                                title: { display: true, text: 'Revenue (₹)' }
                            },
                            y1: {
                                type: 'linear',
                                display: true,
                                position: 'right',
                                grid: { drawOnChartArea: false },
                                title: { display: true, text: 'Orders Count' }
                            }
                        }
                    }
                });

                // 3. Update Donut elements
                document.getElementById('donutDeliveredCount').textContent = formatNumber(statusData.Delivered || 0) + ' orders';
                document.getElementById('donutActiveCount').textContent = formatNumber(
                    (statusData.Preparing || 0) + (statusData['On The Way'] || 0) + (statusData['Picked Up'] || 0)
                ) + ' orders';
                document.getElementById('donutCancelledCount').textContent = formatNumber(statusData.Cancelled || 0) + ' orders';

                const ctxDonut = document.getElementById('statusDonutChart').getContext('2d');
                if (donutChart) {
                    donutChart.destroy();
                }
                donutChart = new Chart(ctxDonut, {
                    type: 'doughnut',
                    data: {
                        labels: Object.keys(statusData),
                        datasets: [{
                            data: Object.values(statusData),
                            backgroundColor: ['#FFE082', '#FFD54F', '#FC8019', '#FFB74D', '#FF8A65', '#E23744', '#2E7D32', '#D32F2F', '#B0BEC5'],
                            borderWidth: 2,
                            hoverOffset: 4
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: { legend: { display: false } },
                        cutout: '70%'
                    }
                });

                // 4. Update Recent Orders Table
                const tbody = document.getElementById('recentOrdersTableBody');
                tbody.innerHTML = '';
                ordersData.forEach(order => {
                    let statusClass = 'bg-warning-subtle';
                    if (order.status == 'On the way' || order.status == 'Picked up' || order.status == 'On The Way' || order.status == 'Picked Up') {
                        statusClass = 'bg-primary-subtle';
                    } else if (order.status == 'Delivered') {
                        statusClass = 'bg-success-subtle';
                    } else if (order.status == 'Cancelled') {
                        statusClass = 'bg-danger-subtle';
                    }

                    const tr = document.createElement('tr');
                    tr.innerHTML = `
                        <td class="px-4 py-3 font-weight-bold text-danger">${order.order_code}</td>
                        <td class="px-3 py-3 font-weight-medium">${order.customer_name}</td>
                        <td class="px-3 py-3">${order.restaurant_name}</td>
                        <td class="px-3 py-3 font-weight-bold">${formatCurrency(order.amount)}</td>
                        <td class="px-3 py-3">
                            <span class="badge py-2 px-3 ${statusClass}">
                                ${order.status}
                            </span>
                        </td>
                        <td class="px-3 py-3 text-muted" style="font-size: 13px;">${order.time}</td>
                        <td class="px-4 py-3 text-center">
                            <a href="/orders/tracking" class="btn btn-light btn-sm text-secondary border">
                                <span class="material-symbols-outlined" style="font-size: 18px;">visibility</span>
                            </a>
                        </td>
                    `;
                    tbody.appendChild(tr);
                });
            }
        });
    }

    // Toggle logic
    document.getElementById('btnPeriodWeekly').addEventListener('click', function() {
        currentPeriod = 'weekly';
        this.classList.add('active', 'btn-danger');
        this.classList.remove('btn-outline-danger');
        document.getElementById('btnPeriodMonthly').classList.remove('active', 'btn-danger');
        document.getElementById('btnPeriodMonthly').classList.add('btn-outline-danger');
        fetchDashboardStats();
    });

    document.getElementById('btnPeriodMonthly').addEventListener('click', function() {
        currentPeriod = 'monthly';
        this.classList.add('active', 'btn-danger');
        this.classList.remove('btn-outline-danger');
        document.getElementById('btnPeriodWeekly').classList.remove('active', 'btn-danger');
        document.getElementById('btnPeriodWeekly').classList.add('btn-outline-danger');
        fetchDashboardStats();
    });

    // Initial load
    fetchDashboardStats();

    // Auto-polling every 30 seconds
    setInterval(fetchDashboardStats, 30000);
</script>
@endsection
