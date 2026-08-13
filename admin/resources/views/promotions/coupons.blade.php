@extends('layouts.admin')

@section('title', 'FoodDash Admin - Coupon Management')

@section('content')
<!-- Page Header -->
<div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-2">
    <div>
        <h2 class="h4 mb-1">Coupon Management</h2>
        <p class="text-secondary mb-0">Create and monitor discount coupons and vouchers.</p>
    </div>
    
    <button class="btn btn-danger btn-sm shadow-sm d-flex align-items-center gap-1" type="button" data-bs-toggle="collapse" data-bs-target="#createCouponPanel" aria-expanded="false" aria-controls="createCouponPanel" style="background-color: var(--primary); border-color: var(--primary); border-radius: 8px; font-weight: 600; padding: 8px 16px;">
        <span class="material-symbols-outlined" style="font-size: 18px;">add</span>
        Create Coupon
    </button>
</div>

<!-- KPI Mini Cards -->
<div class="row g-3 mb-4">
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle text-danger" style="background-color: rgba(226, 55, 68, 0.1); width: 44px; height: 44px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">confirmation_number</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 11px;">Active Coupons</small>
                <h4 class="h5 mb-0 font-weight-bold text-dark" id="activeCouponsCounter">{{ $activeCount }}</h4>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle text-success" style="background-color: rgba(46, 125, 50, 0.1); width: 44px; height: 44px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">stars</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 11px;">Total Redemptions</small>
                <h4 class="h5 mb-0 font-weight-bold text-dark">{{ $totalRedemptions }}</h4>
            </div>
        </div>
    </div>
    <div class="col-12 col-md-4">
        <div class="card p-3 border shadow-sm d-flex flex-row align-items-center gap-3" style="border-radius: 12px; background-color: #FFFFFF;">
            <div class="icon-circle text-warning" style="background-color: rgba(252, 128, 25, 0.1); width: 44px; height: 44px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                <span class="material-symbols-outlined">hourglass_empty</span>
            </div>
            <div>
                <small class="text-secondary d-block" style="font-size: 11px;">Expiring Soon</small>
                <h4 class="h5 mb-0 font-weight-bold text-dark">{{ $expiringSoon }}</h4>
            </div>
        </div>
    </div>
</div>

<div class="row g-4 mb-5">
    <!-- Main Content Area: Coupon List Table -->
    <div class="col-12 col-lg-8" id="couponTableContainer">
        <div class="card shadow-sm border" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead>
                        <tr class="table-light" style="font-size: 13px;">
                            <th class="px-4 py-3 text-secondary font-weight-medium">Coupon Code</th>
                            <th class="px-3 py-3 text-secondary font-weight-medium">Discount Value</th>
                            <th class="px-3 py-3 text-secondary font-weight-medium text-end">Min. Order</th>
                            <th class="px-3 py-3 text-secondary font-weight-medium">Validity Period</th>
                            <th class="px-3 py-3 text-secondary font-weight-medium text-center">Usage Count</th>
                            <th class="px-4 py-3 text-center text-secondary font-weight-medium">Status / Toggle</th>
                        </tr>
                    </thead>
                    <tbody style="font-size: 14px;" id="couponsTableBody">
                        @foreach($coupons as $coupon)
                        <tr id="coupon-row-{{ $coupon['id'] }}">
                            <td class="px-4 py-3"><span class="font-weight-bold text-dark">{{ $coupon['code'] }}</span></td>
                            <td class="px-3 py-3">
                                @if($coupon['type'] == '%')
                                    <span class="text-dark font-weight-medium">{{ $coupon['value'] }}% Off</span>
                                @else
                                    <span class="text-dark font-weight-medium">₹{{ number_format($coupon['value'], 2) }} Flat</span>
                                @endif
                            </td>
                            <td class="px-3 py-3 text-end font-weight-medium text-dark">₹{{ number_format($coupon['min_order'], 2) }}</td>
                            <td class="px-3 py-3 text-secondary" style="font-size: 13px;">
                                {{ $coupon['start_date'] }} to {{ $coupon['end_date'] }}
                            </td>
                            <td class="px-3 py-3 text-center">
                                <span class="font-weight-bold">{{ $coupon['usage'] }}</span><small class="text-secondary"> / {{ $coupon['limit'] }}</small>
                            </td>
                            <td class="px-4 py-3 text-center">
                                <div class="form-check form-switch d-flex justify-content-center">
                                    <input class="form-check-input" type="checkbox" role="switch" onchange="toggleCouponStatus({{ $coupon['id'] }})" {{ $coupon['status'] === 'Active' ? 'checked' : '' }}>
                                </div>
                            </td>
                        </tr>
                        @endforeach
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Create Coupon Panel Collapse View (25%) -->
    <div class="col-12 col-lg-4 collapse" id="createCouponPanel">
        <div class="card p-4 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
            <h3 class="h6 font-weight-bold text-dark border-bottom pb-2 mb-3">Create New Coupon</h3>
            
            <form class="row g-3" onsubmit="submitCoupon(event)">
                <div class="col-12">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Coupon Code</label>
                    <input type="text" class="form-control form-control-sm bg-light" id="couponCodeInput" placeholder="e.g. MONSOON30" required style="border-radius: 6px;">
                </div>
                <div class="col-6">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Discount Type</label>
                    <select class="form-select form-select-sm bg-light" id="discountTypeSelect" required style="border-radius: 6px;">
                        <option value="percent">Percentage (%)</option>
                        <option value="flat">Flat Amount (₹)</option>
                    </select>
                </div>
                <div class="col-6">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Discount Value</label>
                    <input type="number" class="form-control form-control-sm bg-light" id="discountValueInput" placeholder="Value" required style="border-radius: 6px;">
                </div>
                <div class="col-6">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Min Order Value</label>
                    <input type="number" class="form-control form-control-sm bg-light" id="minOrderValueInput" placeholder="Min Amount" value="0" required style="border-radius: 6px;">
                </div>
                <div class="col-6">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Max Discount Cap</label>
                    <input type="number" class="form-control form-control-sm bg-light" id="maxDiscountCapInput" placeholder="Cap Limit" style="border-radius: 6px;">
                </div>
                <div class="col-12">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Usage Limit</label>
                    <input type="number" class="form-control form-control-sm bg-light" id="usageLimitInput" placeholder="e.g. 500" value="100" required style="border-radius: 6px;">
                </div>
                <div class="col-12">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Applicable Restaurants</label>
                    <select class="form-select form-select-sm bg-light" style="border-radius: 6px;">
                        <option value="all">All Restaurants</option>
                        @foreach($restaurants as $res)
                        <option value="{{ $res->id }}">{{ $res->name }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-6">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Start Date</label>
                    <input type="date" class="form-control form-control-sm bg-light" id="startDateInput" required style="border-radius: 6px;">
                </div>
                <div class="col-6">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">End Date</label>
                    <input type="date" class="form-control form-control-sm bg-light" id="endDateInput" required style="border-radius: 6px;">
                </div>
                <div class="col-12 d-flex justify-content-end gap-2 mt-4 pt-2 border-top">
                    <button type="button" class="btn btn-light btn-sm border" data-bs-toggle="collapse" data-bs-target="#createCouponPanel" style="border-radius: 8px;">Cancel</button>
                    <button type="submit" class="btn btn-danger btn-sm px-4" style="background-color: var(--primary); border-color: var(--primary); border-radius: 8px; font-weight: 600;">Save Coupon</button>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    // Set default dates
    document.addEventListener("DOMContentLoaded", function() {
        const today = new Date().toISOString().split('T')[0];
        document.getElementById('startDateInput').value = today;
        
        const thirtyDaysLater = new Date();
        thirtyDaysLater.setDate(thirtyDaysLater.getDate() + 30);
        document.getElementById('endDateInput').value = thirtyDaysLater.toISOString().split('T')[0];
    });

    function toggleCouponStatus(id) {
        fetch(`/api/promotions/coupons/${id}/toggle`, {
            method: 'PATCH',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            }
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                const counter = document.getElementById('activeCouponsCounter');
                let count = parseInt(counter.textContent);
                if (res.is_active) {
                    count++;
                } else {
                    count--;
                }
                counter.textContent = count;
            }
        });
    }

    function submitCoupon(event) {
        event.preventDefault();
        
        const code = document.getElementById('couponCodeInput').value;
        const discount_type = document.getElementById('discountTypeSelect').value;
        const discount_value = parseFloat(document.getElementById('discountValueInput').value);
        const min_order_value = parseFloat(document.getElementById('minOrderValueInput').value);
        const max_discount_cap = parseFloat(document.getElementById('maxDiscountCapInput').value) || null;
        const usage_limit = parseInt(document.getElementById('usageLimitInput').value);
        const valid_from = document.getElementById('startDateInput').value;
        const valid_to = document.getElementById('endDateInput').value;

        fetch(`/api/promotions/coupons`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({
                code: code,
                discount_type: discount_type,
                discount_value: discount_value,
                min_order_value: min_order_value,
                max_discount_cap: max_discount_cap,
                usage_limit: usage_limit,
                valid_from: valid_from,
                valid_to: valid_to
            })
        })
        .then(res => {
            if (!res.ok) {
                return res.json().then(err => {
                    alert(err.message || 'Validation error. Please verify Coupon Code is unique.');
                    throw new Error('Validation failed');
                });
            }
            return res.json();
        })
        .then(res => {
            if (res.status === 'success') {
                // Collapse form panel
                const panel = document.getElementById('createCouponPanel');
                const bsCollapse = bootstrap.Collapse.getInstance(panel);
                if (bsCollapse) bsCollapse.hide();

                // Append new coupon to table
                const tbody = document.getElementById('couponsTableBody');
                const formattedVal = discount_type === 'percent' ? `${discount_value}% Off` : `₹${discount_value.toFixed(2)} Flat`;
                tbody.innerHTML += `
                    <tr id="coupon-row-${res.data.id}">
                        <td class="px-4 py-3"><span class="font-weight-bold text-dark">${res.data.code}</span></td>
                        <td class="px-3 py-3"><span class="text-dark font-weight-medium">${formattedVal}</span></td>
                        <td class="px-3 py-3 text-end font-weight-medium text-dark">₹${min_order_value.toFixed(2)}</td>
                        <td class="px-3 py-3 text-secondary" style="font-size: 13px;">${valid_from} to ${valid_to}</td>
                        <td class="px-3 py-3 text-center"><span class="font-weight-bold">0</span><small class="text-secondary"> / ${usage_limit}</small></td>
                        <td class="px-4 py-3 text-center">
                            <div class="form-check form-switch d-flex justify-content-center">
                                <input class="form-check-input" type="checkbox" role="switch" onchange="toggleCouponStatus(${res.data.id})" checked>
                            </div>
                        </td>
                    </tr>
                `;

                // Increment active count
                const counter = document.getElementById('activeCouponsCounter');
                counter.textContent = parseInt(counter.textContent) + 1;
                alert('New coupon code created successfully!');
            }
        })
        .catch(err => {});
    }
</script>
@endsection
