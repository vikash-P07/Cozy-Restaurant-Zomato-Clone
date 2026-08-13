@extends('layouts.admin')

@section('title', 'FoodDash Admin - Commission Settings')

@section('content')
<!-- Page Header -->
<div class="mb-4">
    <h2 class="h4 mb-1">Commission Settings</h2>
    <p class="text-secondary mb-0">Manage base commission rates across restaurant categories and override specific partners.</p>
</div>

<!-- Section 1: Base Category Commissions -->
<div class="card shadow-sm border mb-4" style="border-radius: 12px; background-color: #FFFFFF;">
    <div class="card-header bg-light border-bottom p-3">
        <h3 class="h6 mb-0 font-weight-bold text-dark">Base Category Commissions</h3>
    </div>
    <div class="p-3">
        <form onsubmit="saveBaseCommissions(event)">
            <div class="table-responsive mb-3">
                <table class="table align-middle mb-0">
                    <thead>
                        <tr style="font-size: 13px;">
                            <th class="text-secondary font-weight-medium">Restaurant Category</th>
                            <th class="text-secondary font-weight-medium text-end" style="width: 200px;">Commission Rate (%)</th>
                        </tr>
                    </thead>
                    <tbody style="font-size: 14px;">
                        @foreach($categories as $category)
                        <tr>
                            <td class="font-weight-bold text-dark">{{ $category->category_label }}</td>
                            <td class="text-end">
                                <div class="input-group input-group-sm justify-content-end" style="max-width: 150px; margin-left: auto;">
                                    <input type="number" class="form-control text-end font-weight-bold base-comm-input" data-key="{{ $category->category_key }}" value="{{ $category->rate }}" step="0.1" min="0" max="100" required>
                                    <span class="input-group-text font-weight-bold">%</span>
                                </div>
                            </td>
                        </tr>
                        @endforeach
                    </tbody>
                </table>
            </div>
            <div class="d-flex justify-content-end">
                <button type="submit" class="btn btn-danger px-4 py-2" style="background-color: var(--primary); border-color: var(--primary); border-radius: 8px;">
                    Save Base Commissions
                </button>
            </div>
        </form>
    </div>
</div>

<!-- Section 2: Custom Restaurant Overrides -->
<div class="card shadow-sm border mb-5" style="border-radius: 12px; background-color: #FFFFFF;">
    <div class="card-header bg-light border-bottom p-3 d-flex justify-content-between align-items-center">
        <div>
            <h3 class="h6 mb-0 font-weight-bold text-dark">Custom Restaurant Overrides</h3>
            <p class="text-secondary mb-0" style="font-size: 12px;">Override standard category commissions for specific restaurants.</p>
        </div>
        <div class="form-check form-switch">
            <input class="form-check-input" type="checkbox" role="switch" id="enableOverrides" checked onchange="toggleOverridesView()">
            <label class="form-check-label text-dark font-weight-medium" for="enableOverrides" style="font-size: 13px;">Enable Overrides</label>
        </div>
    </div>
    
    <div class="p-3" id="overridesSection">
        <div class="d-flex justify-content-between align-items-center mb-3 gap-2 flex-wrap">
            <div style="max-width: 350px; width: 100%;">
                <div class="input-group input-group-sm">
                    <span class="input-group-text bg-light border-end-0">
                        <span class="material-symbols-outlined text-muted" style="font-size: 18px;">search</span>
                    </span>
                    <input type="text" class="form-control bg-light border-start-0" id="searchOverrideInput" oninput="filterOverrides()" placeholder="Search restaurant name...">
                </div>
            </div>
            <button class="btn btn-outline-danger btn-sm" data-bs-toggle="modal" data-bs-target="#addOverrideModal" style="border-color: var(--primary); color: var(--primary); font-size: 13px; border-radius: 8px; font-weight: 600; padding: 6px 12px;">
                + Add Override
            </button>
        </div>

        <div class="table-responsive">
            <table class="table align-middle mb-0">
                <thead>
                    <tr style="font-size: 13px;">
                        <th class="text-secondary font-weight-medium">Restaurant Name</th>
                        <th class="text-secondary font-weight-medium text-end" style="width: 200px;">Override Rate (%)</th>
                        <th class="text-secondary font-weight-medium text-center" style="width: 100px;">Actions</th>
                    </tr>
                </thead>
                <tbody style="font-size: 14px;" id="overridesTableBody">
                    @foreach($overrides as $override)
                    <tr id="override-row-{{ $override['id'] }}">
                        <td class="font-weight-bold text-dark res-name-cell">{{ $override['restaurant'] }}</td>
                        <td class="text-end">
                            <div class="input-group input-group-sm justify-content-end" style="max-width: 150px; margin-left: auto;">
                                <input type="number" class="form-control text-end font-weight-bold" onchange="updateIndividualOverride({{ $override['id'] }}, this.value)" value="{{ $override['rate'] }}" step="0.1" min="0" max="100">
                                <span class="input-group-text font-weight-bold">%</span>
                            </div>
                        </td>
                        <td class="text-center">
                            <button class="btn btn-link text-danger p-0 d-flex align-items-center justify-content-center mx-auto" onclick="deleteOverride({{ $override['id'] }})" title="Delete Override">
                                <span class="material-symbols-outlined" style="font-size: 20px;">delete</span>
                            </button>
                        </td>
                    </tr>
                    @endforeach
                </tbody>
            </table>
        </div>
    </div>
</div>

<!-- Add Override Modal -->
<div class="modal fade" id="addOverrideModal" tabindex="-1" aria-labelledby="addOverrideModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content" style="border-radius: 12px;">
            <div class="modal-header bg-light">
                <h5 class="modal-title font-weight-bold text-dark" id="addOverrideModalLabel">Add Commission Override</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <form onsubmit="submitOverride(event)">
                <div class="modal-body p-4">
                    <div class="mb-3">
                        <label class="form-label text-secondary font-weight-bold" style="font-size: 12px;">Select Restaurant Partner</label>
                        <select class="form-select" id="overrideRestaurantId" required style="border-radius: 8px;">
                            <option value="">-- Choose Partner --</option>
                            @foreach($restaurants as $res)
                            <option value="{{ $res->id }}">{{ $res->name }} (Current: {{ $res->commission_rate }}%)</option>
                            @endforeach
                        </select>
                    </div>
                    <div class="mb-3">
                        <label class="form-label text-secondary font-weight-bold" style="font-size: 12px;">Target Commission Rate (%)</label>
                        <div class="input-group">
                            <input type="number" class="form-control" id="overrideRate" step="0.1" min="0" max="100" value="12.0" required style="border-radius: 8px 0 0 8px;">
                            <span class="input-group-text font-weight-bold">%</span>
                        </div>
                    </div>
                </div>
                <div class="modal-footer bg-light">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal" style="border-radius: 8px;">Cancel</button>
                    <button type="submit" class="btn btn-danger" style="background-color: var(--primary); border-color: var(--primary); border-radius: 8px;">Apply Override</button>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    function toggleOverridesView() {
        const isChecked = document.getElementById('enableOverrides').checked;
        const section = document.getElementById('overridesSection');
        if (isChecked) {
            section.style.opacity = '1';
            section.style.pointerEvents = 'auto';
        } else {
            section.style.opacity = '0.4';
            section.style.pointerEvents = 'none';
        }
    }

    function saveBaseCommissions(event) {
        event.preventDefault();
        const payload = {};
        document.querySelectorAll('.base-comm-input').forEach(input => {
            payload[input.getAttribute('data-key')] = parseFloat(input.value);
        });

        fetch(`/api/finance/commission-settings`, {
            method: 'PUT',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({ commissions: payload })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                alert(res.message);
            }
        });
    }

    function submitOverride(event) {
        event.preventDefault();
        const resId = document.getElementById('overrideRestaurantId').value;
        const rate = parseFloat(document.getElementById('overrideRate').value);
        
        fetch(`/api/finance/restaurants/${resId}/commission-override`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({ commission_rate: rate })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                const modalEl = document.getElementById('addOverrideModal');
                const modal = bootstrap.Modal.getInstance(modalEl);
                modal.hide();

                // Append row to table dynamically if not exists, or update if exists
                const tbody = document.getElementById('overridesTableBody');
                const existingRow = document.getElementById('override-row-' + resId);

                if (existingRow) {
                    existingRow.querySelector('input[type="number"]').value = rate;
                } else {
                    tbody.innerHTML += `
                        <tr id="override-row-${res.data.id}">
                            <td class="font-weight-bold text-dark res-name-cell">${res.data.name}</td>
                            <td class="text-end">
                                <div class="input-group input-group-sm justify-content-end" style="max-width: 150px; margin-left: auto;">
                                    <input type="number" class="form-control text-end font-weight-bold" onchange="updateIndividualOverride(${res.data.id}, this.value)" value="${rate}" step="0.1" min="0" max="100">
                                    <span class="input-group-text font-weight-bold">%</span>
                                </div>
                            </td>
                            <td class="text-center">
                                <button class="btn btn-link text-danger p-0 d-flex align-items-center justify-content-center mx-auto" onclick="deleteOverride(${res.data.id})" title="Delete Override">
                                    <span class="material-symbols-outlined" style="font-size: 20px;">delete</span>
                                </button>
                            </td>
                        </tr>
                    `;
                }
                alert(res.message);
            }
        });
    }

    function updateIndividualOverride(id, rate) {
        fetch(`/api/finance/restaurants/${id}/commission-override`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({ commission_rate: parseFloat(rate) })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                alert(res.message);
            }
        });
    }

    function deleteOverride(id) {
        if (!confirm('Are you sure you want to delete this custom commission override? It will revert to the default 12% rate.')) return;

        fetch(`/api/finance/restaurants/${id}/commission-override`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({ commission_rate: 12.00 })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                const row = document.getElementById('override-row-' + id);
                if (row) row.remove();
                alert('Commission override reverted successfully.');
            }
        });
    }

    function filterOverrides() {
        const query = document.getElementById('searchOverrideInput').value.toLowerCase();
        document.querySelectorAll('#overridesTableBody tr').forEach(row => {
            const name = row.querySelector('.res-name-cell').textContent.toLowerCase();
            if (name.includes(query)) {
                row.style.display = '';
            } else {
                row.style.display = 'none';
            }
        });
    }
</script>
@endsection
