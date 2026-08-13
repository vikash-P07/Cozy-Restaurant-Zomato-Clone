@extends('layouts.admin')

@section('title', 'FoodDash Admin - Live Order Tracking')

@section('extra-css')
<style>
    .split-layout {
        height: calc(100vh - 180px);
        min-height: 500px;
    }
    .map-container {
        position: relative;
        background-color: #EAEAEA;
        border-radius: 12px;
        overflow: hidden;
        height: 100%;
    }
    .orders-feed {
        overflow-y: auto;
        height: 100%;
        padding-right: 4px;
    }
    .order-card {
        border-radius: 12px;
        transition: transform 0.2s, box-shadow 0.2s;
        cursor: pointer;
    }
    .order-card:hover {
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(0,0,0,0.05);
    }
</style>
@endsection

@section('content')
<!-- Page Header & Filters -->
<div class="d-flex flex-wrap justify-content-between align-items-center mb-4 gap-3">
    <div>
        <h2 class="h4 mb-1">Live Order Tracking</h2>
        <p class="text-secondary mb-0">Monitor active deliveries, routes, and ETAs in real-time.</p>
    </div>
</div>

<!-- Split Layout -->
<div class="row g-4 split-layout">
    <!-- Left: Interactive Tracking Map Mockup -->
    <div class="col-12 col-lg-7 h-100">
        <div class="map-container border shadow-sm d-flex align-items-center justify-content-center">
            <!-- 
               TODO: Real Map Integration
               To integrate Google Maps or Leaflet:
               1. Include Google Maps API Script: <script src="https://maps.googleapis.com/maps/api/js?key=YOUR_API_KEY"></script>
               2. Initialize Map object: new google.maps.Map(document.getElementById('map'), {zoom: 12, center: {lat: 19.1196, lng: 72.8464}});
               3. Loop through polled active orders and create markers:
                  new google.maps.Marker({
                      position: {lat: order.latitude, lng: order.longitude},
                      map: map,
                      title: order.order_code
                  });
            -->
            
            <div style="position: absolute; inset: 0; background: radial-gradient(circle, #f5f5f5 10%, transparent 11%), radial-gradient(circle, #f0f0f0 10%, transparent 11%); background-size: 20px 20px; opacity: 0.8;"></div>
            
            <!-- Map Lines & Pins -->
            <svg style="position: absolute; width: 100%; height: 100%; pointer-events: none;">
                <path d="M 150 220 Q 300 150 480 320" fill="none" stroke="var(--primary)" stroke-width="3" stroke-dasharray="8,6" />
                <path d="M 280 120 Q 400 180 320 380" fill="none" stroke="#2563EB" stroke-width="3" stroke-dasharray="8,6" />
            </svg>
            
            <!-- Markers -->
            <div class="position-absolute" style="top: 220px; left: 150px;" title="Burger Haven">
                <span class="material-symbols-outlined text-danger fill" style="font-size: 28px;">store</span>
            </div>
            <div class="position-absolute" style="top: 320px; left: 480px;" title="Sarah Jenkins (Customer)">
                <span class="material-symbols-outlined text-success fill" style="font-size: 28px;">location_on</span>
            </div>
            <div class="position-absolute" style="top: 190px; left: 320px;" title="Rahul Sharma (Rider)">
                <div class="bg-danger text-white rounded-circle p-2 shadow-sm d-flex align-items-center justify-content-center" style="width: 38px; height: 38px;">
                    <span class="material-symbols-outlined" style="font-size: 20px;">sports_motorsports</span>
                </div>
            </div>

            <div class="position-absolute" style="top: 120px; left: 280px;" title="Pizza House">
                <span class="material-symbols-outlined text-primary fill" style="font-size: 28px;">store</span>
            </div>
            <div class="position-absolute" style="top: 380px; left: 320px;" title="David Miller (Customer)">
                <span class="material-symbols-outlined text-success fill" style="font-size: 28px;">location_on</span>
            </div>
            
            <!-- Map Controls Panel Overlay -->
            <div class="position-absolute bottom-0 start-0 m-3 p-3 bg-white border shadow-sm rounded" style="z-index: 5; font-size: 13px;">
                <div class="d-flex align-items-center gap-2 mb-1">
                    <span class="badge bg-success-subtle text-success font-weight-bold">Live</span>
                    <span class="font-weight-bold text-dark">Fleet Coverage</span>
                </div>
                <span class="text-secondary" id="active-rider-count">{{ count($activeOrders) }} active deliveries online.</span>
            </div>
        </div>
    </div>

    <!-- Right: Scrollable Active Orders Feed -->
    <div class="col-12 col-lg-5 h-100">
        <div class="orders-feed d-flex flex-column gap-3" id="trackingOrdersFeed">
            @foreach($activeOrders as $order)
            <div class="card p-3 border shadow-sm order-card" style="background-color: #FFFFFF;">
                <div class="d-flex justify-content-between align-items-start mb-2">
                    <div>
                        <h3 class="h6 mb-0 font-weight-bold text-dark">#{{ $order['order_code'] }}</h3>
                        <small class="text-muted">{{ $order['restaurant'] }}</small>
                    </div>
                    @if($order['status'] == 'On the way')
                    <span class="badge bg-danger-subtle text-danger py-2 px-3 rounded-pill font-weight-bold">On the way</span>
                    @elseif($order['status'] == 'Picked up')
                    <span class="badge bg-primary-subtle text-primary py-2 px-3 rounded-pill font-weight-bold">Picked up</span>
                    @else
                    <span class="badge bg-warning-subtle text-warning py-2 px-3 rounded-pill font-weight-bold">Preparing</span>
                    @endif
                </div>

                <div class="row g-2 border-top pt-2 mt-2" style="font-size: 13px;">
                    <div class="col-6">
                        <span class="text-secondary d-block">Customer</span>
                        <strong class="text-dark">{{ $order['customer'] }}</strong>
                    </div>
                    <div class="col-6">
                        <span class="text-secondary d-block">Delivery Partner</span>
                        <div class="d-flex align-items-center gap-1">
                            <span class="material-symbols-outlined text-danger" style="font-size: 16px;">moped</span>
                            <strong class="text-dark">{{ $order['partner'] }}</strong>
                        </div>
                    </div>
                    <div class="col-12 mt-2 d-flex justify-content-between align-items-center">
                        <span class="text-secondary">Estimated Arrival</span>
                        <strong class="text-danger font-weight-bold" style="font-size: 14px;">{{ $order['eta'] }}</strong>
                    </div>
                </div>
            </div>
            @endforeach
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    // Live Polling every 12 seconds for active deliveries
    setInterval(pollActiveOrders, 12000);

    function pollActiveOrders() {
        fetch(`/api/orders/tracking-active`)
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                const feed = document.getElementById('trackingOrdersFeed');
                feed.innerHTML = '';

                // Update rider description count
                document.getElementById('active-rider-count').textContent = `${res.data.length} active deliveries online.`;

                if (res.data.length === 0) {
                    feed.innerHTML = `
                        <div class="card p-4 text-center border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
                            <span class="material-symbols-outlined text-muted mb-2" style="font-size: 40px;">directions_run</span>
                            <h6 class="text-secondary mb-0">No active orders are currently out for delivery.</h6>
                        </div>
                    `;
                    return;
                }

                res.data.forEach(order => {
                    let statusBadge = '';
                    if (order.status === 'On the way') {
                        statusBadge = '<span class="badge bg-danger-subtle text-danger py-2 px-3 rounded-pill font-weight-bold">On the way</span>';
                    } else if (order.status === 'Picked up') {
                        statusBadge = '<span class="badge bg-primary-subtle text-primary py-2 px-3 rounded-pill font-weight-bold">Picked up</span>';
                    } else {
                        statusBadge = '<span class="badge bg-warning-subtle text-warning py-2 px-3 rounded-pill font-weight-bold">Preparing</span>';
                    }

                    feed.innerHTML += `
                        <div class="card p-3 border shadow-sm order-card" style="background-color: #FFFFFF;">
                            <div class="d-flex justify-content-between align-items-start mb-2">
                                <div>
                                    <h3 class="h6 mb-0 font-weight-bold text-dark">#${order.order_code}</h3>
                                    <small class="text-muted">${order.restaurant}</small>
                                </div>
                                ${statusBadge}
                            </div>

                            <div class="row g-2 border-top pt-2 mt-2" style="font-size: 13px;">
                                <div class="col-6">
                                    <span class="text-secondary d-block">Customer</span>
                                    <strong class="text-dark">${order.customer}</strong>
                                </div>
                                <div class="col-6">
                                    <span class="text-secondary d-block">Delivery Partner</span>
                                    <div class="d-flex align-items-center gap-1">
                                        <span class="material-symbols-outlined text-danger" style="font-size: 16px;">moped</span>
                                        <strong class="text-dark">${order.partner}</strong>
                                    </div>
                                </div>
                                <div class="col-12 mt-2 d-flex justify-content-between align-items-center">
                                    <span class="text-secondary">Estimated Arrival</span>
                                    <strong class="text-danger font-weight-bold" style="font-size: 14px;">${order.eta}</strong>
                                </div>
                            </div>
                        </div>
                    `;
                });
            }
        });
    }
</script>
@endsection
