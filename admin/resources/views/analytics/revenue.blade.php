@extends('layouts.admin')

@section('title', 'FoodDash Admin - Revenue Analytics')

@section('extra-css')
<style>
    .kpi-card {
        border-radius: 12px;
    }
    .chart-container {
        position: relative;
        height: 320px;
        border: 1px solid var(--border);
        border-radius: 12px;
        padding: 15px;
    }
</style>
@endsection

@section('content')
<!-- Page Header -->
<div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-3">
    <div>
        <h2 class="h4 mb-1">Revenue Analytics</h2>
        <p class="text-secondary mb-0">Track platform sales performance, order values, and commission margins.</p>
    </div>
    
    <div class="d-flex align-items-center gap-2 flex-wrap">
        <form method="GET" action="{{ url('/analytics/revenue') }}" class="d-flex align-items-center gap-2 flex-wrap">
            <div>
                <label class="form-label mb-0 text-secondary font-weight-bold" style="font-size: 11px;">Start Date</label>
                <input type="date" class="form-control form-control-sm bg-white" name="start_date" value="{{ $startDate }}" style="max-width: 150px;">
            </div>
            <div>
                <label class="form-label mb-0 text-secondary font-weight-bold" style="font-size: 11px;">End Date</label>
                <input type="date" class="form-control form-control-sm bg-white" name="end_date" value="{{ $endDate }}" style="max-width: 150px;">
            </div>
            <button type="submit" class="btn btn-danger btn-sm mt-3 pt-2" style="background-color: var(--primary); border-color: var(--primary); border-radius: 8px; font-weight: bold;">
                Apply Range
            </button>
        </form>
        <button class="btn btn-outline-danger btn-sm mt-3 pt-2" onclick="downloadRevenueCSV()" style="border-radius: 8px; font-weight: bold; border-color: var(--primary); color: var(--primary);">
            <span class="material-symbols-outlined align-middle" style="font-size: 18px;">download</span>
            Export CSV
        </button>
    </div>
</div>

<!-- KPI Cards -->
<div class="row g-3 mb-4">
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm kpi-card d-flex flex-row align-items-center gap-3" style="background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(226, 55, 68, 0.1); color: var(--primary); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">payments</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 11px;">Total Revenue</small>
                <h4 class="h5 mb-0 font-weight-bold text-dark">₹{{ number_format($totalRevenue, 2) }}</h4>
                <small class="text-success font-weight-bold" style="font-size: 11px;">Selected Range Summary</small>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm kpi-card d-flex flex-row align-items-center gap-3" style="background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(252, 128, 25, 0.1); color: var(--secondary); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">shopping_bag</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 11px;">Average Order Value</small>
                <h4 class="h5 mb-0 font-weight-bold text-dark">₹{{ number_format($avgOrderValue, 2) }}</h4>
                <small class="text-success font-weight-bold" style="font-size: 11px;">Per-Order Earning</small>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm kpi-card d-flex flex-row align-items-center gap-3" style="background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(46, 125, 50, 0.1); color: var(--success); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">percent</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 11px;">Total Commission Earned</small>
                <h4 class="h5 mb-0 font-weight-bold text-dark">₹{{ number_format($totalCommission, 2) }}</h4>
                <small class="text-success font-weight-bold" style="font-size: 11px;">Platform Margin</small>
            </div>
        </div>
    </div>
</div>

<!-- Large Chart Section -->
<div class="card p-4 border shadow-sm mb-4" style="border-radius: 12px; background-color: #FFFFFF;">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h3 class="h6 mb-0 font-weight-bold text-dark">Revenue Trend: Selected vs Previous Period</h3>
    </div>
    <div class="chart-container">
        <canvas id="revenueCompareChart" style="width: 100%; height: 100%;"></canvas>
    </div>
</div>

<!-- Breakdowns Columns -->
<div class="row g-4 mb-4">
    <!-- City Breakdown -->
    <div class="col-12 col-lg-6">
        <div class="card p-4 border shadow-sm h-100" style="border-radius: 12px; background-color: #FFFFFF;">
            <h3 class="h6 mb-3 font-weight-bold text-dark">Revenue by City</h3>
            <div class="d-flex flex-column gap-3">
                @php
                    $maxCity = collect($cityRevenue)->max('amount') ?: 1;
                @endphp
                @foreach($cityRevenue as $city)
                <div>
                    <div class="d-flex justify-content-between mb-1" style="font-size: 13px;">
                        <span class="font-weight-medium text-dark">{{ $city['city'] }}</span>
                        <span class="text-secondary font-weight-bold">₹{{ number_format($city['amount'], 2) }}</span>
                    </div>
                    <div class="progress" style="height: 8px; border-radius: 4px;">
                        <div class="progress-bar" style="background-color: var(--primary); width: {{ ($city['amount'] / $maxCity) * 100 }}%"></div>
                    </div>
                </div>
                @endforeach
            </div>
        </div>
    </div>

    <!-- Cuisine Breakdown -->
    <div class="col-12 col-lg-6">
        <div class="card p-4 border shadow-sm h-100" style="border-radius: 12px; background-color: #FFFFFF;">
            <h3 class="h6 mb-3 font-weight-bold text-dark">Revenue by Cuisine Category</h3>
            <div class="d-flex flex-column gap-3">
                @php
                    $maxCuisine = collect($cuisineRevenue)->max('amount') ?: 1;
                @endphp
                @foreach($cuisineRevenue as $cuisine)
                <div>
                    <div class="d-flex justify-content-between mb-1" style="font-size: 13px;">
                        <span class="font-weight-medium text-dark">{{ $cuisine['cuisine'] }}</span>
                        <span class="text-secondary font-weight-bold">₹{{ number_format($cuisine['amount'], 2) }}</span>
                    </div>
                    <div class="progress" style="height: 8px; border-radius: 4px;">
                        <div class="progress-bar" style="background-color: var(--secondary); width: {{ ($cuisine['amount'] / $maxCuisine) * 100 }}%"></div>
                    </div>
                </div>
                @endforeach
            </div>
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
    function downloadRevenueCSV() {
        const start = "{{ $startDate }}";
        const end = "{{ $endDate }}";
        window.location.href = `/finance/reports/download/revenue?start_date=${start}&end_date=${end}`;
    }

    document.addEventListener("DOMContentLoaded", function() {
        const ctx = document.getElementById('revenueCompareChart').getContext('2d');
        new Chart(ctx, {
            type: 'line',
            data: {
                labels: {!! json_encode($daysLabels) !!},
                datasets: [
                    {
                        label: 'This Period (₹)',
                        data: {!! json_encode($currentPeriodData) !!},
                        borderColor: '#E23744',
                        backgroundColor: 'rgba(226, 55, 68, 0.05)',
                        borderWidth: 3,
                        tension: 0.3,
                        fill: true
                    },
                    {
                        label: 'Previous Period (₹)',
                        data: {!! json_encode($previousPeriodData) !!},
                        borderColor: '#9E9E9E',
                        backgroundColor: 'transparent',
                        borderWidth: 2,
                        borderDash: [5, 5],
                        tension: 0.3,
                        fill: false
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    y: {
                        beginAtZero: true,
                        grid: {
                            color: '#ECECEC'
                        },
                        ticks: {
                            callback: function(value) { return '₹' + value; }
                        }
                    },
                    x: {
                        grid: {
                            display: false
                        }
                    }
                },
                plugins: {
                    legend: {
                        position: 'top',
                        labels: {
                            font: {
                                weight: 'bold'
                            }
                        }
                    }
                }
            }
        });
    });
</script>
@endsection
