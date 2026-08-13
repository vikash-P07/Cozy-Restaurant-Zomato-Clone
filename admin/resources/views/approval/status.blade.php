@extends('layouts.admin')

@section('title', 'FoodDash Admin - Restaurant Status Management')

@section('content')
<!-- Page Header -->
<div class="mb-4">
    <a href="{{ url('/approval/queue') }}" class="btn btn-link text-decoration-none text-danger p-0 d-flex align-items-center gap-1 mb-2" style="font-size: 14px;">
        <span class="material-symbols-outlined" style="font-size: 16px;">arrow_back</span>
        Back to Approvals Queue
    </a>
    <h2 class="h4 mb-1">Status Management</h2>
    <p class="text-secondary mb-0">Suspend or activate restaurant operational status and review past status logs.</p>
</div>

<!-- Restaurant Profile Header Card -->
<div class="card p-3 mb-4 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
    <div class="d-flex align-items-center gap-3">
        <div class="rounded-lg bg-danger-subtle text-danger d-flex align-items-center justify-content-center font-weight-bold" style="width: 50px; height: 50px; border-radius: 8px; justify-content: center; align-items: center; display: flex; font-size: 18px;">
            {{ strtoupper(substr($restaurant->name, 0, 2)) }}
        </div>
        <div>
            <h3 class="h5 mb-1 text-dark font-weight-bold">{{ $restaurant->name }}</h3>
            @if(strtolower($restaurant->status) == 'active')
            <span class="badge bg-success-subtle text-success py-1 px-3 rounded-pill" id="header-status-badge" style="font-size: 11px;">Active</span>
            @else
            <span class="badge bg-danger-subtle text-danger py-1 px-3 rounded-pill" id="header-status-badge" style="font-size: 11px;">{{ $restaurant->status }}</span>
            @endif
        </div>
    </div>
</div>

<div class="row g-4">
    <!-- Operational Status Card -->
    <div class="col-12 col-lg-5">
        <div class="card p-4 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
            <h4 class="h6 mb-3 font-weight-bold text-uppercase" style="font-size: 13px; letter-spacing: 0.5px;">Operational Status</h4>
            
            <form id="statusForm" onsubmit="proposeStatusChange(event)">
                <div class="form-check form-switch mb-3">
                    <input class="form-check-input" type="checkbox" role="switch" id="activeToggle" style="width: 48px; height: 24px; cursor: pointer;"
                        {{ strtolower($restaurant->status) == 'active' ? 'checked' : '' }} onchange="toggleSuspensionField()">
                    <label class="form-check-label font-weight-bold text-dark ms-2 mt-1" for="activeToggle">Restaurant Active</label>
                    <small class="text-secondary d-block ms-2 mt-1" style="font-size: 12.5px;">Allows the restaurant to receive new orders on the customer app.</small>
                </div>
                
                <div id="suspensionReasonField" class="mb-3" style="display: {{ strtolower($restaurant->status) == 'suspended' ? 'block' : 'none' }};">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 12px;">Reason for Suspension</label>
                    <textarea class="form-control" id="statusReason" rows="3" placeholder="Enter detailed reason for suspending this restaurant partner..."></textarea>
                    <small class="text-muted" style="font-size: 11.5px;">Required only when disabling a restaurant.</small>
                </div>
                
                <button type="submit" class="btn btn-danger w-100" style="background-color: var(--primary); border-color: var(--primary); border-radius: 8px;">
                    Save Status Changes
                </button>
            </form>
        </div>
    </div>

    <!-- Status History Logs -->
    <div class="col-12 col-lg-7">
        <div class="card p-4 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
            <h4 class="h6 mb-3 font-weight-bold text-uppercase" style="font-size: 13px; letter-spacing: 0.5px;">Status Change History</h4>
            
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0" style="font-size: 13.5px;">
                    <thead>
                        <tr class="table-light">
                            <th class="py-2 text-secondary">Date & Time</th>
                            <th class="py-2 text-secondary">Modified By</th>
                            <th class="py-2 text-secondary">Change Details</th>
                            <th class="py-2 text-secondary">Reason / Note</th>
                        </tr>
                    </thead>
                    <tbody id="historyLogsTableBody">
                        @foreach($logs as $log)
                        <tr>
                            <td class="py-2 text-secondary">{{ $log['date'] }}</td>
                            <td class="py-2 font-weight-medium">{{ $log['admin'] }}</td>
                            <td class="py-2">
                                <span class="badge bg-light text-dark border">{{ $log['change'] }}</span>
                            </td>
                            <td class="py-2 text-secondary">{{ $log['reason'] }}</td>
                        </tr>
                        @endforeach
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<!-- Confirmation Modal -->
<div class="modal fade" id="confirmModal" tabindex="-1" aria-labelledby="confirmModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content" style="border-radius: 12px;">
            <div class="modal-header bg-light">
                <h5 class="modal-title font-weight-bold text-dark" id="confirmModalLabel">Confirm Status Change</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body p-4">
                <p class="mb-0 text-secondary" id="confirmModalText">Are you sure you want to change this restaurant's operational status?</p>
            </div>
            <div class="modal-footer bg-light">
                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal" style="border-radius: 8px;">Cancel</button>
                <button type="button" class="btn btn-danger" onclick="executeStatusChange()" style="background-color: var(--primary); border-color: var(--primary); border-radius: 8px;">Confirm & Save</button>
            </div>
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    let proposedStatus = '';
    let proposedReason = '';

    function toggleSuspensionField() {
        const isChecked = document.getElementById('activeToggle').checked;
        const field = document.getElementById('suspensionReasonField');
        if (!isChecked) {
            field.style.display = 'block';
        } else {
            field.style.display = 'none';
        }
    }

    function proposeStatusChange(event) {
        event.preventDefault();
        const isChecked = document.getElementById('activeToggle').checked;
        proposedStatus = isChecked ? 'Active' : 'Suspended';
        proposedReason = isChecked ? 'Activated by Administrator' : document.getElementById('statusReason').value;

        if (proposedStatus === 'Suspended' && !proposedReason.trim()) {
            alert('Please enter a reason for suspending this restaurant partner.');
            return;
        }

        const modalText = document.getElementById('confirmModalText');
        if (proposedStatus === 'Active') {
            modalText.textContent = 'Are you sure you want to ACTIVATE this restaurant? It will start receiving new orders instantly.';
        } else {
            modalText.textContent = `Are you sure you want to SUSPEND this restaurant? Operational status will be set to Suspended. Reason: "${proposedReason}"`;
        }

        const modal = new bootstrap.Modal(document.getElementById('confirmModal'));
        modal.show();
    }

    function executeStatusChange() {
        const modalEl = document.getElementById('confirmModal');
        const modal = bootstrap.Modal.getInstance(modalEl);

        fetch(`/api/approval/{{ $restaurant->id }}/toggle-status`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({
                status: proposedStatus,
                reason: proposedReason
            })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                modal.hide();

                // Update Header Badge
                const headerBadge = document.getElementById('header-status-badge');
                headerBadge.textContent = proposedStatus;
                headerBadge.className = 'badge py-1 px-3 rounded-pill ' + 
                    (proposedStatus === 'Active' ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger');

                // Reload Logs Table Body
                const tbody = document.getElementById('historyLogsTableBody');
                tbody.innerHTML = '';
                
                (res.status_history || []).forEach(log => {
                    const dateFormatted = new Date(log.date).toLocaleString('en-US', {
                        month: 'short',
                        day: 'numeric',
                        year: 'numeric',
                        hour: 'numeric',
                        minute: 'numeric',
                        hour12: true
                    });

                    tbody.innerHTML += `
                        <tr>
                            <td class="py-2 text-secondary">${dateFormatted}</td>
                            <td class="py-2 font-weight-medium">${log.admin_name}</td>
                            <td class="py-2">
                                <span class="badge bg-light text-dark border">${log.previous_status} -> ${log.new_status}</span>
                            </td>
                            <td class="py-2 text-secondary">${log.reason}</td>
                        </tr>
                    `;
                });

                alert('operational status updated and logged successfully!');
            }
        });
    }
</script>
@endsection
