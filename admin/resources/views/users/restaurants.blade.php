@extends('layouts.admin')

@section('title', 'FoodDash Admin - Restaurant Management')

@section('extra-css')
<style>
    .rating-badge {
        background-color: var(--success);
        color: white;
        font-weight: bold;
        padding: 4px 8px;
        border-radius: 6px;
        font-size: 13px;
        display: inline-flex;
        align-items: center;
        gap: 2px;
    }
    .active-pill { background-color: rgba(46, 125, 50, 0.1); color: var(--success); }
    .pending-pill { background-color: rgba(252, 128, 25, 0.1); color: var(--secondary); }
    .suspended-pill { background-color: rgba(211, 47, 47, 0.1); color: var(--error); }
</style>
@endsection

@section('content')
<!-- Page Header -->
<div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
    <div>
        <h2 class="h4 mb-1">Restaurant Partners</h2>
        <p class="text-secondary mb-0">Manage, approve, and track restaurant partner statuses across the platform.</p>
    </div>
    <button class="btn btn-danger d-flex align-items-center gap-2" onclick="openAddForm()" style="font-size: 14px; background-color: var(--primary); border-color: var(--primary); border-radius: 8px;">
        <span class="material-symbols-outlined" style="font-size: 20px;">add_circle</span>
        Add Restaurant
    </button>
</div>

<!-- Controls: Filter Tabs & Search -->
<div class="card p-3 mb-4 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
    <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
        <div class="nav nav-pills gap-1">
            <a href="{{ url('/users/restaurants?status=all') }}" class="nav-link px-3 py-2 text-decoration-none rounded-lg {{ !$status || $status == 'all' ? 'active bg-danger text-white' : 'text-secondary hover-bg-light' }}" style="{{ !$status || $status == 'all' ? 'background-color: var(--primary) !important;' : '' }}">All</a>
            <a href="{{ url('/users/restaurants?status=active') }}" class="nav-link px-3 py-2 text-decoration-none rounded-lg {{ $status == 'active' ? 'active bg-danger text-white' : 'text-secondary hover-bg-light' }}" style="{{ $status == 'active' ? 'background-color: var(--primary) !important;' : '' }}">Active</a>
            <a href="{{ url('/users/restaurants?status=pending') }}" class="nav-link px-3 py-2 text-decoration-none rounded-lg {{ $status == 'pending' ? 'active bg-danger text-white' : 'text-secondary hover-bg-light' }}" style="{{ $status == 'pending' ? 'background-color: var(--primary) !important;' : '' }}">Pending Approval</a>
            <a href="{{ url('/users/restaurants?status=suspended') }}" class="nav-link px-3 py-2 text-decoration-none rounded-lg {{ $status == 'suspended' ? 'active bg-danger text-white' : 'text-secondary hover-bg-light' }}" style="{{ $status == 'suspended' ? 'background-color: var(--primary) !important;' : '' }}">Suspended</a>
        </div>
        <form method="GET" action="/users/restaurants" class="d-flex gap-2">
            <input type="hidden" name="status" value="{{ $status ?? 'all' }}">
            <input type="text" name="search" class="form-control" placeholder="Search name/cuisine/city..." value="{{ request('search') }}" style="border-radius: 8px; width: 240px;">
            <button type="submit" class="btn btn-danger" style="background-color: var(--primary); border-radius: 8px;">Search</button>
        </form>
    </div>
</div>

<!-- Data Table Container -->
<div class="card shadow-sm border mb-4" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead>
                <tr class="table-light" style="font-size: 13px;">
                    <th class="px-4 py-3 text-secondary font-weight-medium">Logo</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Restaurant Name</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Cuisine Type</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">City</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Rating</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">Total Orders</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-end">Comm %</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">Status</th>
                    <th class="px-4 py-3 text-center text-secondary font-weight-medium">Actions</th>
                </tr>
            </thead>
            <tbody style="font-size: 14px;">
                @forelse($restaurants as $restaurant)
                <tr id="row-{{ $restaurant->id }}">
                    <td class="px-4 py-3">
                        <div class="rounded-lg bg-danger-subtle text-danger d-flex align-items-center justify-content-center font-weight-bold" style="width: 40px; height: 40px; border-radius: 8px; justify-content: center; align-items: center; display: flex;">
                            {{ strtoupper(substr($restaurant->name, 0, 2)) }}
                        </div>
                    </td>
                    <td class="px-3 py-3 font-weight-bold text-dark res-name-cell">{{ $restaurant->name }}</td>
                    <td class="px-3 py-3 text-secondary res-cuisine-cell">{{ $restaurant->cuisine_type }}</td>
                    <td class="px-3 py-3 text-secondary res-city-cell">{{ $restaurant->city }}</td>
                    <td class="px-3 py-3">
                        <span class="rating-badge">
                            {{ number_format($restaurant->rating, 1) }} 
                            <span class="material-symbols-outlined !text-[12px] fill">star</span>
                        </span>
                    </td>
                    <td class="px-3 py-3 text-center font-weight-bold">{{ number_format($restaurant->total_orders ?? 0) }}</td>
                    <td class="px-3 py-3 text-end font-weight-bold text-danger res-commission-cell">{{ $restaurant->commission_rate ?? '15' }}%</td>
                    <td class="px-3 py-3 text-center">
                        @php
                            $pillClass = 'active-pill';
                            if (strtolower($restaurant->status) == 'pending') $pillClass = 'pending-pill';
                            elseif (strtolower($restaurant->status) == 'suspended') $pillClass = 'suspended-pill';
                        @endphp
                        <span class="badge py-2 px-3 {{ $pillClass }} text-uppercase" id="status-badge-{{ $restaurant->id }}">
                            {{ $restaurant->status }}
                        </span>
                    </td>
                    <td class="px-4 py-3 text-center">
                        <div class="d-flex justify-content-center gap-1">
                            <button class="btn btn-light btn-sm text-secondary border d-flex align-items-center justify-content-center" onclick='openEditForm({{ json_encode($restaurant) }})' title="Edit">
                                <span class="material-symbols-outlined" style="font-size: 18px;">edit</span>
                            </button>
                            <button class="btn btn-light btn-sm text-danger border d-flex align-items-center justify-content-center" onclick="toggleStatus({{ $restaurant->id }})" title="Suspend/Activate">
                                <span class="material-symbols-outlined" style="font-size: 18px;">do_not_disturb_on</span>
                            </button>
                        </div>
                    </td>
                </tr>
                @empty
                <tr>
                    <td colspan="9" class="text-center py-4 text-secondary">No restaurant partners found.</td>
                </tr>
                @endforelse
            </tbody>
        </table>
    </div>
</div>

<!-- Add/Edit Sliding Panel Overlay -->
<div class="fixed-overlay d-none" id="slidePanelOverlay" onclick="closeSlidePanel()" style="position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; background: rgba(0,0,0,0.4); z-index: 1040;"></div>
<div class="slide-panel shadow-lg bg-white d-flex flex-column" id="slidePanel" style="position: fixed; top: 0; right: 0; width: 420px; height: 100vh; z-index: 1050; transition: transform 0.3s ease-in-out; transform: translateX(100%);">
    <div class="p-3 border-bottom d-flex justify-content-between align-items-center bg-light">
        <h5 class="mb-0 font-weight-bold text-dark" id="slidePanelTitle">Add New Restaurant</h5>
        <button type="button" class="btn-close" onclick="closeSlidePanel()"></button>
    </div>
    <form id="restaurantForm" onsubmit="saveRestaurant(event)" class="d-flex flex-column flex-grow-1" style="height: calc(100vh - 60px);">
        <div class="p-4 flex-grow-1 overflow-y-auto" style="height: calc(100% - 70px);">
            <input type="hidden" id="restaurantId">
            <div class="mb-3">
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Restaurant Name</label>
                <input type="text" class="form-control" id="resName" required style="border-radius: 8px;">
            </div>
            <div class="mb-3">
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Cuisine Type</label>
                <input type="text" class="form-control" id="resCuisine" required placeholder="e.g. North Indian, Chinese" style="border-radius: 8px;">
            </div>
            <div class="mb-3">
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">City</label>
                <input type="text" class="form-control" id="resCity" required style="border-radius: 8px;">
            </div>
            <div class="mb-3">
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Full Address</label>
                <textarea class="form-control" id="resAddress" rows="3" required style="border-radius: 8px;"></textarea>
            </div>
            <div class="mb-3">
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Contact Phone</label>
                <input type="text" class="form-control" id="resPhone" required style="border-radius: 8px;">
            </div>
            <div class="mb-3">
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Commission Rate (%)</label>
                <input type="number" class="form-control" id="resCommission" required min="0" max="100" value="15" style="border-radius: 8px;">
            </div>
        </div>
        <div class="p-3 border-top bg-light d-flex gap-2 justify-content-end">
            <button type="button" class="btn btn-outline-secondary px-4" onclick="closeSlidePanel()" style="border-radius: 8px;">Cancel</button>
            <button type="submit" class="btn btn-danger px-4" style="background-color: var(--primary); border-radius: 8px;">Save Partner</button>
        </div>
    </form>
</div>
@endsection

@section('extra-js')
<script>
    function openAddForm() {
        document.getElementById('restaurantId').value = '';
        document.getElementById('restaurantForm').reset();
        document.getElementById('slidePanelTitle').textContent = 'Add New Restaurant';

        document.getElementById('slidePanelOverlay').classList.remove('d-none');
        document.getElementById('slidePanel').style.transform = 'translateX(0)';
    }

    function openEditForm(res) {
        document.getElementById('restaurantId').value = res.id;
        document.getElementById('resName').value = res.name;
        document.getElementById('resCuisine').value = res.cuisine_type || '';
        document.getElementById('resCity').value = res.city;
        document.getElementById('resAddress').value = res.address || '';
        document.getElementById('resPhone').value = res.owner_phone || '';
        document.getElementById('resCommission').value = res.commission_rate || '15';
        document.getElementById('slidePanelTitle').textContent = 'Edit Restaurant Partner';

        document.getElementById('slidePanelOverlay').classList.remove('d-none');
        document.getElementById('slidePanel').style.transform = 'translateX(0)';
    }

    function closeSlidePanel() {
        document.getElementById('slidePanelOverlay').classList.add('d-none');
        document.getElementById('slidePanel').style.transform = 'translateX(100%)';
    }

    function saveRestaurant(event) {
        event.preventDefault();
        const id = document.getElementById('restaurantId').value;
        const payload = {
            name: document.getElementById('resName').value,
            cuisine_type: document.getElementById('resCuisine').value,
            city: document.getElementById('resCity').value,
            address: document.getElementById('resAddress').value,
            phone: document.getElementById('resPhone').value,
            commission_rate: document.getElementById('resCommission').value,
        };

        const url = id ? `/api/admin/users/restaurants/${id}` : '/api/admin/users/restaurants';
        const method = id ? 'PUT' : 'POST';

        fetch(url, {
            method: method,
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify(payload)
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                closeSlidePanel();
                if (id) {
                    const row = document.getElementById('row-' + id);
                    if (row) {
                        row.querySelector('.res-name-cell').textContent = payload.name;
                        row.querySelector('.res-cuisine-cell').textContent = payload.cuisine_type;
                        row.querySelector('.res-city-cell').textContent = payload.city;
                        row.querySelector('.res-commission-cell').textContent = payload.commission_rate + '%';
                    }
                    alert('Restaurant details updated successfully!');
                } else {
                    alert('New restaurant partner added successfully!');
                    window.location.reload();
                }
            }
        });
    }

    function toggleStatus(id) {
        fetch(`/api/admin/users/restaurants/${id}/status`, {
            method: 'PATCH',
            headers: {
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            }
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                const badge = document.getElementById('status-badge-' + id);
                badge.textContent = res.restaurant_status;
                badge.className = 'badge py-2 px-3 text-uppercase ' + 
                    (res.restaurant_status.toLowerCase() === 'active' ? 'active-pill' : 'suspended-pill');
            }
        });
    }
</script>
@endsection
