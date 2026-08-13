@extends('layouts.admin')

@section('title', 'FoodDash Admin - Restaurant Performance')

@section('extra-css')
<style>
    .scatter-container {
        position: relative;
        height: 300px;
        border-radius: 12px;
        border: 1px solid var(--border);
        padding: 15px;
    }
    .sort-header {
        cursor: pointer;
        user-select: none;
    }
    .sort-header:hover {
        background-color: rgba(0,0,0,0.02);
    }
</style>
@endsection

@section('content')
<!-- Page Header -->
<div class="mb-4">
    <h2 class="h4 mb-1">Restaurant Performance Analytics</h2>
    <p class="text-secondary mb-0">Evaluate sales volume, customer satisfaction rating, and cancellation metrics for partners.</p>
</div>

<!-- Scatter plot & stats -->
<div class="row g-4 mb-4">
    <div class="col-12 col-lg-5">
        <div class="card p-4 border shadow-sm h-100" style="border-radius: 12px; background-color: #FFFFFF;">
            <h3 class="h6 mb-3 font-weight-bold text-dark">Rating vs Order Volume Scatter Plot</h3>
            
            <div class="scatter-container">
                <canvas id="restaurantScatterChart" style="width: 100%; height: 100%;"></canvas>
            </div>
        </div>
    </div>

    <!-- Leaderboard Table List (75%) -->
    <div class="col-12 col-lg-7">
        <div class="card shadow-sm border" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
            <div class="card-header bg-light border-bottom p-3">
                <h3 class="h6 mb-0 font-weight-bold text-dark">Restaurant Performance Leaderboard</h3>
            </div>
            
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead>
                        <tr class="table-light" style="font-size: 13px;">
                            <th class="px-4 py-3 text-secondary font-weight-medium" style="width: 80px;">Rank</th>
                            <th class="px-3 py-3 text-secondary font-weight-medium">Restaurant</th>
                            
                            <th class="px-3 py-3 text-secondary font-weight-medium text-center sort-header" onclick="sortLeaderboard('orders')">
                                Total Orders
                                @if($sortBy === 'orders')
                                    <small>{{ $sortDir === 'desc' ? '▼' : '▲' }}</small>
                                @endif
                            </th>
                            <th class="px-3 py-3 text-secondary font-weight-medium text-end sort-header" onclick="sortLeaderboard('revenue')">
                                Revenue
                                @if($sortBy === 'revenue')
                                    <small>{{ $sortDir === 'desc' ? '▼' : '▲' }}</small>
                                @endif
                            </th>
                            <th class="px-3 py-3 text-secondary font-weight-medium text-center sort-header" onclick="sortLeaderboard('rating')">
                                Avg Rating
                                @if($sortBy === 'rating')
                                    <small>{{ $sortDir === 'desc' ? '▼' : '▲' }}</small>
                                @endif
                            </th>
                            <th class="px-4 py-3 text-end text-secondary font-weight-medium sort-header" onclick="sortLeaderboard('cancellations')">
                                Cancellation
                                @if($sortBy === 'cancellations')
                                    <small>{{ $sortDir === 'desc' ? '▼' : '▲' }}</small>
                                @endif
                            </th>
                        </tr>
                    </thead>
                    <tbody style="font-size: 14px;">
                        @foreach($leaderboard as $index => $row)
                        <tr>
                            <td class="px-4 py-3">
                                @if($index == 0)
                                <span class="badge bg-warning text-dark font-weight-bold p-2 rounded-circle d-flex align-items-center justify-content-center" style="width: 28px; height: 28px; justify-content: center; align-items: center; display: flex;">1</span>
                                @elseif($index == 1)
                                <span class="badge bg-secondary text-white font-weight-bold p-2 rounded-circle d-flex align-items-center justify-content-center" style="width: 28px; height: 28px; justify-content: center; align-items: center; display: flex;">2</span>
                                @elseif($index == 2)
                                <span class="badge bg-danger-subtle text-danger font-weight-bold p-2 rounded-circle d-flex align-items-center justify-content-center" style="width: 28px; height: 28px; justify-content: center; align-items: center; display: flex;">3</span>
                                @else
                                <span class="font-weight-bold text-muted px-2">{{ $index + 1 }}</span>
                                @endif
                            </td>
                            <td class="px-3 py-3">
                                <span class="font-weight-bold text-dark">{{ $row['name'] }}</span>
                            </td>
                            <td class="px-3 py-3 text-center font-weight-bold text-dark">{{ $row['orders'] }}</td>
                            <td class="px-3 py-3 text-end font-weight-bold text-secondary">₹{{ number_format($row['revenue'], 2) }}</td>
                            <td class="px-3 py-3 text-center">
                                <span class="badge bg-success-subtle text-success py-1 px-2 rounded font-weight-bold">
                                    {{ $row['rating'] }} ★
                                </span>
                            </td>
                            <td class="px-4 py-3 text-end text-danger font-weight-medium">{{ $row['cancellations'] }}%</td>
                        </tr>
                        @endforeach
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
    function sortLeaderboard(col) {
        let dir = 'desc';
        if ('{{ $sortBy }}' === col && '{{ $sortDir }}' === 'desc') {
            dir = 'asc';
        }
        window.location.href = `/analytics/restaurants?sort_by=${col}&sort_dir=${dir}`;
    }

    document.addEventListener("DOMContentLoaded", function() {
        const ctx = document.getElementById('restaurantScatterChart').getContext('2d');
        const rawPoints = {!! json_encode($scatterData) !!};

        new Chart(ctx, {
            type: 'scatter',
            data: {
                datasets: [{
                    label: 'Restaurants',
                    data: rawPoints,
                    backgroundColor: '#E23744',
                    borderColor: 'rgba(226, 55, 68, 0.4)',
                    borderWidth: 2,
                    pointRadius: 8,
                    pointHoverRadius: 10
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    x: {
                        title: {
                            display: true,
                            text: 'Avg Customer Rating (★)',
                            font: { weight: 'bold' }
                        },
                        min: 3.5,
                        max: 5.0
                    },
                    y: {
                        title: {
                            display: true,
                            text: 'Order Volume (Count)',
                            font: { weight: 'bold' }
                        },
                        beginAtZero: true
                    }
                },
                plugins: {
                    tooltip: {
                        callbacks: {
                            label: function(context) {
                                const pt = context.raw;
                                return `${pt.name}: Rating: ${pt.x}★, Orders: ${pt.y}`;
                            }
                        }
                    }
                }
            }
        });
    });
</script>
@endsection
