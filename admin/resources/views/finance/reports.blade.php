@extends('layouts.admin')

@section('title', 'FoodDash Admin - Financial Reports Dashboard')

@section('extra-css')
<style>
    .report-card {
        border-radius: 12px;
        transition: transform 0.2s, box-shadow 0.2s;
    }
    .report-card:hover {
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(0,0,0,0.05);
    }
    .chart-container {
        position: relative;
        height: 320px;
        border-radius: 12px;
        border: 1px solid var(--border);
        overflow: hidden;
        padding: 15px;
    }
</style>
@endsection

@section('content')
<!-- Page Header -->
<div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-3">
    <div>
        <h2 class="h4 mb-1">Financial Reports</h2>
        <p class="text-secondary mb-0">Download detailed financial statements and analyze platform economic trends.</p>
    </div>
    
    <div class="d-flex align-items-center gap-2 flex-wrap">
        <div>
            <label class="form-label mb-0 text-secondary font-weight-bold" style="font-size: 11px;">Start Date</label>
            <input type="date" class="form-control form-control-sm bg-white" id="startDateInput" value="{{ now()->subDays(30)->toDateString() }}" style="max-width: 150px;">
        </div>
        <div>
            <label class="form-label mb-0 text-secondary font-weight-bold" style="font-size: 11px;">End Date</label>
            <input type="date" class="form-control form-control-sm bg-white" id="endDateInput" value="{{ now()->toDateString() }}" style="max-width: 150px;">
        </div>
    </div>
</div>

<!-- Download Cards Grid -->
<div class="row g-3 mb-4">
    @php
        $reports = [
            ['key' => 'revenue', 'title' => 'Revenue Report', 'desc' => 'Complete overview of gross sales, delivery fees, and tips.', 'icon' => 'payments'],
            ['key' => 'commission', 'title' => 'Commission Report', 'desc' => 'Calculations of platform commission shares per category.', 'icon' => 'percent'],
            ['key' => 'payout', 'title' => 'Payout Report', 'desc' => 'Disbursements summary for restaurants & delivery riders.', 'icon' => 'account_balance_wallet'],
            ['key' => 'tax', 'title' => 'Tax Report', 'desc' => 'GST collections, taxable thresholds, and filing schedules.', 'icon' => 'receipt_long'],
        ];
    @endphp

    @foreach($reports as $report)
    <div class="col-12 col-sm-6 col-lg-3">
        <div class="card p-3 border shadow-sm report-card h-100 d-flex flex-column justify-content-between" style="background-color: #FFFFFF;">
            <div>
                <div class="icon-circle mb-3" style="background-color: rgba(226, 55, 68, 0.1); color: var(--primary); width: 44px; height: 44px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                    <span class="material-symbols-outlined">{{ $report['icon'] }}</span>
                </div>
                <h3 class="h6 mb-2 font-weight-bold text-dark">{{ $report['title'] }}</h3>
                <p class="text-secondary mb-3" style="font-size: 12px; line-height: 18px;">{{ $report['desc'] }}</p>
            </div>
            
            <div class="d-flex gap-2 border-top pt-3">
                <button class="btn btn-danger btn-sm flex-grow-1" onclick="downloadReport('{{ $report['key'] }}')" style="background-color: var(--primary); border-color: var(--primary); font-size: 12px; border-radius: 6px; font-weight: bold; padding: 6px;">
                    Download CSV
                </button>
            </div>
        </div>
    </div>
    @endforeach
</div>

<!-- Analytics Chart View -->
<div class="card p-4 border shadow-sm mb-4" style="border-radius: 12px; background-color: #FFFFFF;">
    <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
        <h3 class="h6 mb-0 font-weight-bold text-dark text-nowrap">Revenue vs Payouts vs Commission</h3>
    </div>

    <!-- Chart Visual representation -->
    <div class="chart-container">
        <canvas id="financeChart" style="width: 100%; height: 100%;"></canvas>
    </div>
</div>
@endsection

@section('extra-js')
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
    function downloadReport(type) {
        const start = document.getElementById('startDateInput').value;
        const end = document.getElementById('endDateInput').value;
        window.location.href = `/finance/reports/download/${type}?start_date=${start}&end_date=${end}`;
    }

    // Chart.js initialization
    document.addEventListener("DOMContentLoaded", function() {
        const ctx = document.getElementById('financeChart').getContext('2d');
        new Chart(ctx, {
            type: 'line',
            data: {
                labels: {!! json_encode($days) !!},
                datasets: [
                    {
                        label: 'Revenue (₹)',
                        data: {!! json_encode($revenue) !!},
                        borderColor: '#E23744',
                        backgroundColor: 'rgba(226, 55, 68, 0.05)',
                        borderWidth: 3,
                        tension: 0.3,
                        fill: true
                    },
                    {
                        label: 'Payouts (₹)',
                        data: {!! json_encode($payouts) !!},
                        borderColor: '#FC8019',
                        backgroundColor: 'rgba(252, 128, 25, 0.05)',
                        borderWidth: 3,
                        tension: 0.3,
                        fill: true
                    },
                    {
                        label: 'Commission (₹)',
                        data: {!! json_encode($commissions) !!},
                        borderColor: '#2E7D32',
                        backgroundColor: 'rgba(46, 125, 50, 0.05)',
                        borderWidth: 3,
                        tension: 0.3,
                        fill: true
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
