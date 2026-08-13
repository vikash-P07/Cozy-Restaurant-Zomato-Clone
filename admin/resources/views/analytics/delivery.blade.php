@extends('layouts.admin')

@section('title', 'FoodDash Admin - Delivery Performance')

@section('content')
<!-- Page Header -->
<div class="mb-4 d-flex justify-content-between align-items-center flex-wrap gap-2">
    <div>
        <h2 class="h4 mb-1">Delivery Performance Analytics</h2>
        <p class="text-secondary mb-0">Monitor average transit times, fleet ratings, and regional zone performance metrics.</p>
    </div>
</div>

<!-- KPI cards row -->
<div class="row g-3 mb-4">
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle text-primary" style="background-color: rgba(226, 55, 68, 0.1); color: var(--primary); width: 44px; height: 44px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">schedule</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 11px;">Avg. Delivery Time</small>
                <h4 class="h5 mb-0 font-weight-bold text-dark">{{ $avgDeliveryTime }} mins</h4>
                <small class="text-success font-weight-bold" style="font-size: 11px;">Selected Period Mean</small>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle text-success" style="background-color: rgba(46, 125, 50, 0.1); color: var(--success); width: 44px; height: 44px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">task_alt</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 11px;">On-Time Delivery Rate</small>
                <h4 class="h5 mb-0 font-weight-bold text-dark">{{ $onTimeRate }}%</h4>
                <small class="text-success font-weight-bold" style="font-size: 11px;">Actual <= ETA %</small>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle text-warning" style="background-color: rgba(252, 128, 25, 0.1); color: var(--secondary); width: 44px; height: 44px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">star</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 11px;">Average Rating</small>
                <h4 class="h5 mb-0 font-weight-bold text-dark">{{ number_format($avgRating, 1) }} / 5</h4>
                <small class="text-secondary" style="font-size: 11px;">Fleet Customer Reviews</small>
            </div>
        </div>
    </div>
</div>

<div class="row g-4 mb-4">
    <!-- Left Column: Top Riders Leaderboard (60%) -->
    <div class="col-12 col-lg-7">
        <div class="card shadow-sm border h-100" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
            <div class="card-header bg-light border-bottom p-3">
                <h3 class="h6 mb-0 font-weight-bold text-dark">Top Delivery Partners</h3>
            </div>
            
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead>
                        <tr class="table-light" style="font-size: 13px;">
                            <th class="px-4 py-3 text-secondary font-weight-medium" style="width: 80px;">Rank</th>
                            <th class="px-3 py-3 text-secondary font-weight-medium">Partner Name</th>
                            <th class="px-3 py-3 text-secondary font-weight-medium text-center">Deliveries</th>
                            <th class="px-3 py-3 text-secondary font-weight-medium text-center">Rating</th>
                            <th class="px-4 py-3 text-end text-secondary font-weight-medium">On-Time %</th>
                        </tr>
                    </thead>
                    <tbody style="font-size: 14px;">
                        @foreach($riderLeaderboard as $rider)
                        <tr>
                            <td class="px-4 py-3">
                                @if($rider['rank'] == 1)
                                <span class="badge bg-warning text-dark font-weight-bold p-2 rounded-circle d-flex align-items-center justify-content-center" style="width: 28px; height: 28px; justify-content: center; align-items: center; display: flex;">1</span>
                                @elseif($rider['rank'] == 2)
                                <span class="badge bg-secondary text-white font-weight-bold p-2 rounded-circle d-flex align-items-center justify-content-center" style="width: 28px; height: 28px; justify-content: center; align-items: center; display: flex;">2</span>
                                @elseif($rider['rank'] == 3)
                                <span class="badge bg-danger-subtle text-danger font-weight-bold p-2 rounded-circle d-flex align-items-center justify-content-center" style="width: 28px; height: 28px; justify-content: center; align-items: center; display: flex;">3</span>
                                @else
                                <span class="font-weight-bold text-muted px-2">{{ $rider['rank'] }}</span>
                                @endif
                            </td>
                            <td class="px-3 py-3">
                                <span class="font-weight-bold text-dark">{{ $rider['name'] }}</span>
                            </td>
                            <td class="px-3 py-3 text-center font-weight-bold text-dark">{{ $rider['deliveries'] }}</td>
                            <td class="px-3 py-3 text-center">
                                <span class="badge bg-success-subtle text-success py-1 px-2 rounded font-weight-bold">
                                    {{ $rider['rating'] }} ★
                                </span>
                            </td>
                            <td class="px-4 py-3 text-end text-success font-weight-bold">{{ $rider['ontime'] }}%</td>
                        </tr>
                        @endforeach
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Right Column: City times charts -->
    <div class="col-12 col-lg-5">
        <div class="card p-4 border shadow-sm h-100" style="border-radius: 12px; background-color: #FFFFFF;">
            <h3 class="h6 mb-3 font-weight-bold text-dark">Average Delivery Time by City</h3>
            
            <div class="d-flex flex-column gap-3">
                @php
                    $maxCityTime = collect($cityDeliveryTimes)->max('time') ?: 1;
                @endphp
                @foreach($cityDeliveryTimes as $city)
                <div>
                    <div class="d-flex justify-content-between mb-1" style="font-size: 13px;">
                        <span class="font-weight-medium text-dark">{{ $city['city'] }}</span>
                        <span class="text-secondary font-weight-bold">{{ $city['time'] }} mins</span>
                    </div>
                    <div class="progress" style="height: 8px; border-radius: 4px;">
                        <div class="progress-bar" style="background-color: var(--primary); width: {{ ($city['time'] / $maxCityTime) * 100 }}%"></div>
                    </div>
                </div>
                @endforeach
            </div>
        </div>
    </div>
</div>
@endsection
