@extends('layouts.admin')

@section('title', 'FoodDash Admin - Featured Placements')

@section('extra-css')
<style>
    .featured-card {
        border-radius: 12px;
        transition: transform 0.2s, box-shadow 0.2s;
        cursor: grab;
    }
    .featured-card:hover {
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(0,0,0,0.05);
    }
    .featured-card:active {
        cursor: grabbing;
    }
</style>
@endsection

@section('content')
<!-- Page Header -->
<div class="mb-4 d-flex justify-content-between align-items-center flex-wrap gap-2">
    <div>
        <h2 class="h4 mb-1">Featured Restaurants Management</h2>
        <p class="text-secondary mb-0">Manage high-visibility placements on the consumer app home screen carousel.</p>
    </div>
</div>

<!-- Search & Add Bar -->
<div class="card p-3 mb-4 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
    <form class="row g-3 align-items-center" onsubmit="addRestaurantToFeatured(event)">
        <div class="col-12 col-md-5">
            <label class="form-label text-secondary font-weight-bold" style="font-size: 11px; margin-bottom: 4px;">Choose Active Restaurant Partner</label>
            <select class="form-select bg-light" id="featuredRestaurantSelect" required style="border-radius: 8px;">
                <option value="">-- Choose Partner --</option>
                @foreach($restaurants as $res)
                <option value="{{ $res->id }}">{{ $res->name }} ({{ $res->city }})</option>
                @endforeach
            </select>
        </div>
        <div class="col-6 col-md-3">
            <label class="form-label text-secondary font-weight-bold" style="font-size: 11px; margin-bottom: 4px;">Start Date (Optional)</label>
            <input type="date" class="form-control bg-light" id="featuredStartDate" style="border-radius: 8px;">
        </div>
        <div class="col-6 col-md-2">
            <label class="form-label text-secondary font-weight-bold" style="font-size: 11px; margin-bottom: 4px;">End Date (Optional)</label>
            <input type="date" class="form-control bg-light" id="featuredEndDate" style="border-radius: 8px;">
        </div>
        <div class="col-12 col-md-2 d-grid mt-md-4 pt-md-2">
            <button type="submit" class="btn btn-danger d-flex align-items-center justify-content-center gap-1" style="background-color: var(--primary); border-color: var(--primary); height: 38px; border-radius: 8px; font-weight: bold;">
                <span class="material-symbols-outlined" style="font-size: 20px;">add_circle</span>
                Add to Queue
            </button>
        </div>
    </form>
</div>

<!-- Scheduling and Current Sequence Queue -->
<div class="row g-4 mb-5">
    <!-- Left Column: Current Featured Sequence -->
    <div class="col-12 col-lg-8">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h3 class="h6 mb-0 font-weight-bold text-uppercase" style="font-size: 13px; letter-spacing: 0.5px;">Current Live Sequence (Drag to Reorder)</h3>
            <span class="badge bg-danger-subtle text-danger font-weight-bold px-2 py-1" style="font-size: 11px;">Sortable Drag-and-Drop Active</span>
        </div>
        
        <div class="d-flex flex-column gap-3" id="featuredSortableList">
            @forelse($featuredRestaurants as $restaurant)
            <div class="card p-3 border shadow-sm featured-card d-flex flex-row align-items-center justify-content-between" data-id="{{ $restaurant['id'] }}" style="background-color: #FFFFFF;">
                <div class="d-flex align-items-center gap-3">
                    <!-- Drag handle -->
                    <span class="material-symbols-outlined text-secondary" style="cursor: grab;">drag_indicator</span>
                    
                    <!-- Position Badge -->
                    <span class="badge bg-danger-subtle text-danger font-weight-bold rounded-circle d-flex align-items-center justify-content-center pos-badge" style="width: 28px; height: 28px; font-size: 13px; justify-content: center; align-items: center; display: flex;">
                        {{ $restaurant['position'] }}
                    </span>
                    
                    <!-- Details -->
                    <div>
                        <h4 class="h6 mb-1 font-weight-bold text-dark" style="font-size: 14px;">{{ $restaurant['name'] }}</h4>
                        <small class="text-secondary" style="font-size: 12px;">City: {{ $restaurant['city'] }}</small>
                    </div>
                </div>

                <div class="d-flex align-items-center gap-3">
                    @if($restaurant['status'] == 'LIVE')
                    <span class="badge bg-success-subtle text-success py-1 px-3 rounded font-weight-bold" style="font-size: 11px;">LIVE</span>
                    @else
                    <span class="badge bg-warning-subtle text-warning py-1 px-3 rounded font-weight-bold" style="font-size: 11px;">EXPIRED</span>
                    @endif
                    
                    <button class="btn btn-link text-secondary p-0 d-flex align-items-center justify-content-center" onclick="removeRestaurantFromFeatured({{ $restaurant['id'] }})" title="Remove from Featured">
                        <span class="material-symbols-outlined" style="font-size: 20px;">close</span>
                    </button>
                </div>
            </div>
            @empty
            <div id="emptyFeaturedText" class="card p-4 text-center border text-secondary" style="border-radius: 12px; background-color: #FFFFFF;">
                <span class="material-symbols-outlined text-muted mb-2" style="font-size: 32px;">star_outline</span>
                <p class="mb-0" style="font-size: 13px;">No restaurants featured. Choose a partner above to place on the landing carousel.</p>
            </div>
            @endforelse
        </div>
    </div>

    <!-- Right Column: Scheduling Visibility Config -->
    <div class="col-12 col-lg-4">
        <h3 class="h6 mb-3 font-weight-bold text-uppercase" style="font-size: 13px; letter-spacing: 0.5px;">Schedule Duration</h3>
        
        <div class="card p-4 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
            <form class="row g-3">
                <div class="col-12">
                    <div class="form-check form-switch mb-3">
                        <input class="form-check-input" type="checkbox" role="switch" id="scheduleVisibility" checked>
                        <label class="form-check-label text-dark font-weight-medium" for="scheduleVisibility" style="font-size: 13px;">Enable Scheduled Visibility</label>
                    </div>
                </div>
                
                <div class="col-12">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Start Date & Time</label>
                    <input type="datetime-local" class="form-control bg-light" value="2026-07-22T00:00" style="border-radius: 6px;">
                </div>
                
                <div class="col-12">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">End Date & Time</label>
                    <input type="datetime-local" class="form-control bg-light" value="2026-07-29T23:59" style="border-radius: 6px;">
                </div>
                
                <div class="col-12 mt-4 pt-3 border-top">
                    <p class="text-secondary mb-0" style="font-size: 12px; line-height: 18px;">
                        * Enabling this scheduling config will automatically push the selected restaurants sequence to the home carousel banner during the specified date range.
                    </p>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script src="https://cdn.jsdelivr.net/npm/sortablejs@1.15.0/Sortable.min.js"></script>
<script>
    document.addEventListener("DOMContentLoaded", function() {
        const el = document.getElementById('featuredSortableList');
        if (el) {
            Sortable.create(el, {
                animation: 150,
                handle: '.material-symbols-outlined', // Restrict drag start to the handle
                onEnd: function() {
                    updatePositionsSequence();
                }
            });
        }
    });

    function updatePositionsSequence() {
        const list = document.getElementById('featuredSortableList');
        const cards = list.querySelectorAll('.featured-card');
        const positions = [];

        cards.forEach((card, index) => {
            positions.push(parseInt(card.getAttribute('data-id')));
            // Update badge index
            card.querySelector('.pos-badge').textContent = index + 1;
        });

        // POST/PATCH reordered positions array
        fetch(`/api/promotions/featured/reorder`, {
            method: 'PATCH',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({
                positions: positions
            })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                console.log('Sequence saved successfully!');
            }
        });
    }

    function addRestaurantToFeatured(event) {
        event.preventDefault();
        const resId = document.getElementById('featuredRestaurantSelect').value;
        const start = document.getElementById('featuredStartDate').value;
        const end = document.getElementById('featuredEndDate').value;

        fetch(`/api/promotions/featured`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({
                restaurant_id: resId,
                start_date: start,
                end_date: end
            })
        })
        .then(res => {
            if (!res.ok) {
                return res.json().then(err => {
                    alert(err.message || 'Restaurant is already added to the Featured list.');
                    throw new Error('Duplicate error');
                });
            }
            return res.json();
        })
        .then(res => {
            if (res.status === 'success') {
                const list = document.getElementById('featuredSortableList');
                
                // Remove empty placeholder card if it exists
                const emptyCard = document.getElementById('emptyFeaturedText');
                if (emptyCard) emptyCard.remove();

                // Append card
                list.innerHTML += `
                    <div class="card p-3 border shadow-sm featured-card d-flex flex-row align-items-center justify-content-between" data-id="${res.data.id}" style="background-color: #FFFFFF;">
                        <div class="d-flex align-items-center gap-3">
                            <span class="material-symbols-outlined text-secondary" style="cursor: grab;">drag_indicator</span>
                            <span class="badge bg-danger-subtle text-danger font-weight-bold rounded-circle d-flex align-items-center justify-content-center pos-badge" style="width: 28px; height: 28px; font-size: 13px; justify-content: center; align-items: center; display: flex;">
                                ${res.data.position}
                            </span>
                            <div>
                                <h4 class="h6 mb-1 font-weight-bold text-dark" style="font-size: 14px;">${res.data.name}</h4>
                                <small class="text-secondary" style="font-size: 12px;">City: ${res.data.city}</small>
                            </div>
                        </div>

                        <div class="d-flex align-items-center gap-3">
                            <span class="badge bg-success-subtle text-success py-1 px-3 rounded font-weight-bold" style="font-size: 11px;">LIVE</span>
                            <button class="btn btn-link text-secondary p-0 d-flex align-items-center justify-content-center" onclick="removeRestaurantFromFeatured(${res.data.id})" title="Remove from Featured">
                                <span class="material-symbols-outlined" style="font-size: 20px;">close</span>
                            </button>
                        </div>
                    </div>
                `;
                
                alert(res.message);
            }
        })
        .catch(err => {});
    }

    function removeRestaurantFromFeatured(id) {
        if (!confirm('Are you sure you want to remove this restaurant from featured placements?')) return;

        fetch(`/api/promotions/featured/${id}`, {
            method: 'DELETE',
            headers: {
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            }
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                const card = document.querySelector(`.featured-card[data-id="${id}"]`);
                if (card) card.remove();
                
                // Re-align position numbers
                const list = document.getElementById('featuredSortableList');
                const cards = list.querySelectorAll('.featured-card');
                
                if (cards.length === 0) {
                    list.innerHTML = `
                        <div id="emptyFeaturedText" class="card p-4 text-center border text-secondary" style="border-radius: 12px; background-color: #FFFFFF;">
                            <span class="material-symbols-outlined text-muted mb-2" style="font-size: 32px;">star_outline</span>
                            <p class="mb-0" style="font-size: 13px;">No restaurants featured. Choose a partner above to place on the landing carousel.</p>
                        </div>
                    `;
                } else {
                    cards.forEach((card, index) => {
                        card.querySelector('.pos-badge').textContent = index + 1;
                    });
                }

                alert('Restaurant removed from featured placements successfully!');
            }
        });
    }
</script>
@endsection
