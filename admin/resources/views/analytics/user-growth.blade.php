@extends('layouts.admin')

@section('title', 'FoodDash Admin - User Growth Analytics')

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
<div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-2">
    <div>
        <h2 class="h4 mb-1">User Growth Analytics</h2>
        <p class="text-secondary mb-0">Monitor signup trends, customer acquisitions, and platform conversion funnels.</p>
    </div>
</div>

<!-- KPI Cards -->
<div class="row g-3 mb-4">
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm kpi-card d-flex flex-row align-items-center gap-3" style="background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(226, 55, 68, 0.1); color: var(--primary); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">group</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 11px;">Total Users</small>
                <h4 class="h5 mb-0 font-weight-bold text-dark">{{ number_format($totalUsers) }}</h4>
                <small class="text-success font-weight-bold" style="font-size: 11px;">Ecosystem Base</small>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm kpi-card d-flex flex-row align-items-center gap-3" style="background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(252, 128, 25, 0.1); color: var(--secondary); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">person_add</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 11px;">New This Month</small>
                <h4 class="h5 mb-0 font-weight-bold text-dark">+{{ number_format($newThisMonth) }}</h4>
                <small class="text-success font-weight-bold" style="font-size: 11px;">Active Onboardings</small>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm kpi-card d-flex flex-row align-items-center gap-3" style="background-color: #FFFFFF;">
            <div class="icon-circle" style="background-color: rgba(46, 125, 50, 0.1); color: var(--success); width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">person_remove</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 11px;">Churn Rate</small>
                <h4 class="h5 mb-0 font-weight-bold text-dark">{{ $churnRate }}%</h4>
                <small class="text-secondary font-weight-bold" style="font-size: 11px;">Blocked vs Total Ratio</small>
            </div>
        </div>
    </div>
</div>

<!-- Onboarding Trends Graph -->
<div class="card p-4 border shadow-sm mb-4" style="border-radius: 12px; background-color: #FFFFFF;">
    <div class="d-flex justify-content-between align-items-center mb-3">
        <h3 class="h6 mb-0 font-weight-bold text-dark">Onboarding Trends Over Time</h3>
    </div>
    
    <div class="chart-container">
        <canvas id="growthCompareChart" style="width: 100%; height: 100%;"></canvas>
    </div>
</div>

<!-- Conversion Funnel Section -->
<div class="card p-4 border shadow-sm mb-4" style="border-radius: 12px; background-color: #FFFFFF;">
    <h3 class="h6 mb-3 font-weight-bold text-dark">Signup → First Order Conversion Funnel</h3>
    
    <div class="row g-3 align-items-stretch">
        @foreach($funnelSteps as $index => $step)
        <div class="col-12 col-md-4">
            <div class="card p-3 border text-center h-100 d-flex flex-column justify-content-between position-relative" style="border-radius: 8px; background-color: #F8F9FA;">
                <div>
                    <h4 class="h6 text-secondary mb-1" style="font-size: 12px;">{{ $step['stage'] }}</h4>
                    <h3 class="h4 font-weight-bold text-dark mb-0">{{ $step['percentage'] }}%</h3>
                </div>
                <div class="mt-2">
                    <span class="badge bg-danger-subtle text-danger font-weight-bold" style="font-size: 11px;">{{ number_format($step['count']) }} Users</span>
                </div>
                
                @if($index < 2)
                <div class="position-absolute top-50 start-100 translate-middle d-none d-md-block" style="z-index: 10;">
                    <span class="material-symbols-outlined text-secondary" style="font-size: 24px;">arrow_forward</span>
                </div>
                @endif
            </div>
        </div>
        @endforeach
    </div>
</div>
@endsection

@section('extra-js')
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
    document.addEventListener("DOMContentLoaded", function() {
        const ctx = document.getElementById('growthCompareChart').getContext('2d');
        new Chart(ctx, {
            type: 'line',
            data: {
                labels: {!! json_encode($growthLabels) !!},
                datasets: [
                    {
                        label: 'Customers',
                        data: {!! json_encode($customerSignups) !!},
                        borderColor: '#E23744',
                        backgroundColor: 'rgba(226, 55, 68, 0.05)',
                        borderWidth: 3,
                        tension: 0.3,
                        fill: false
                    },
                    {
                        label: 'Restaurants',
                        data: {!! json_encode($restaurantSignups) !!},
                        borderColor: '#FC8019',
                        backgroundColor: 'transparent',
                        borderWidth: 2,
                        tension: 0.3,
                        fill: false
                    },
                    {
                        label: 'Delivery Fleet',
                        data: {!! json_encode($partnerSignups) !!},
                        borderColor: '#2E7D32',
                        backgroundColor: 'transparent',
                        borderWidth: 2,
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
                            precision: 0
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
