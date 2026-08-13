@extends('layouts.admin')

@section('title', 'FoodDash Admin - Zomato 2 Vehicle Verification')

@section('extra-css')
<style>
    .vehicle-icon {
        color: var(--primary);
    }
</style>
@endsection

@section('content')
<!-- Page Header -->
<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h2 class="h4 mb-1">Vehicle Verification</h2>
        <p class="text-secondary mb-0">Review registration certificates (RC) and insurance details for compliance.</p>
    </div>
</div>

<!-- Vehicles Compliance Table -->
<div class="card shadow-sm border mb-4" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead>
                <tr class="table-light" style="font-size: 13px;">
                    <th class="px-4 py-3 text-secondary font-weight-medium">Partner Details</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">Vehicle Info</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Registration Number</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">RC Document</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Insurance Status</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Verification Status</th>
                    <th class="px-4 py-3 text-center text-secondary font-weight-medium">Actions</th>
                </tr>
            </thead>
            <tbody style="font-size: 14px;">
                @foreach($partners as $partner)
                @php
                    $isInsuranceValid = $partner->insurance_expiry_date && \Carbon\Carbon::parse($partner->insurance_expiry_date)->isFuture();
                @endphp
                <tr id="row-{{ $partner->id }}">
                    <td class="px-4 py-3">
                        <div class="d-flex align-items-center gap-2">
                            <div class="rounded-circle bg-danger-subtle text-danger d-flex align-items-center justify-content-center font-weight-bold" style="width: 36px; height: 36px; justify-content: center; align-items: center; display: flex; font-size: 13px;">
                                {{ strtoupper(substr($partner->name, 0, 2)) }}
                            </div>
                            <div>
                                <span class="font-weight-bold text-dark d-block">{{ $partner->name }}</span>
                                <small class="text-muted">ID: #DP-{{ 202300 + $partner->id }}</small>
                            </div>
                        </div>
                    </td>
                    <td class="px-3 py-3 text-center">
                        @if($partner->vehicle_type == 'bike')
                            <span class="material-symbols-outlined vehicle-icon" title="Scooter" style="font-size: 22px;">moped</span>
                        @elseif($partner->vehicle_type == 'car')
                            <span class="material-symbols-outlined vehicle-icon" title="Car" style="font-size: 22px;">directions_car</span>
                        @else
                            <span class="material-symbols-outlined vehicle-icon" title="Bicycle" style="font-size: 22px;">pedal_bike</span>
                        @endif
                        <small class="text-muted d-block text-capitalize" style="font-size: 11px;">{{ $partner->vehicle_type }}</small>
                    </td>
                    <td class="px-3 py-3 font-weight-bold text-dark">{{ $partner->reg_number }}</td>
                    <td class="px-3 py-3 text-center">
                        <div class="d-inline-flex align-items-center gap-1 border p-1 rounded bg-light" style="cursor: pointer;" onclick="previewRC('{{ $partner->name }}', '{{ $partner->reg_number }}')" title="Preview RC PDF">
                            <span class="material-symbols-outlined text-danger" style="font-size: 20px;">picture_as_pdf</span>
                            <span style="font-size: 12px; font-weight: 500;">RC_Doc.pdf</span>
                        </div>
                    </td>
                    <td class="px-3 py-3">
                        @if($isInsuranceValid)
                        <span class="badge bg-success-subtle text-success py-2 px-3 rounded-pill font-weight-bold" title="Expires on {{ $partner->insurance_expiry_date }}">Valid</span>
                        @else
                        <span class="badge bg-danger-subtle text-danger py-2 px-3 rounded-pill font-weight-bold" title="Expired on {{ $partner->insurance_expiry_date }}">Expired</span>
                        @endif
                    </td>
                    <td class="px-3 py-3">
                        <span class="badge {{ $partner->vehicle_verified ? 'bg-success-subtle text-success' : 'bg-warning-subtle text-warning' }} py-2 px-3 rounded-pill font-weight-bold verification-badge">
                            {{ $partner->vehicle_verified ? 'Verified' : 'Pending Review' }}
                        </span>
                        @if($partner->flag_reason)
                            <small class="text-danger d-block mt-1 flag-reason-text">Flagged: {{ $partner->flag_reason }}</small>
                        @endif
                    </td>
                    <td class="px-4 py-3 text-center">
                        <div class="d-flex justify-content-center gap-1 action-container">
                            @if(!$partner->vehicle_verified)
                            <button class="btn btn-danger btn-sm px-3" onclick="verifyVehicle({{ $partner->id }}, true)" style="background-color: var(--primary); border-color: var(--primary); font-size: 13px; border-radius: 6px;">
                                Approve
                            </button>
                            <button class="btn btn-outline-secondary btn-sm px-3" onclick="verifyVehicle({{ $partner->id }}, false)" style="font-size: 13px; border-radius: 6px;">
                                Flag Issue
                            </button>
                            @else
                            <button class="btn btn-light btn-sm text-secondary border px-3" disabled style="font-size: 13px; border-radius: 6px;">
                                Approved
                            </button>
                            @endif
                        </div>
                    </td>
                </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    function verifyVehicle(id, isApproved) {
        let reason = '';
        if (!isApproved) {
            reason = prompt('Please enter the issue flag reason:');
            if (reason === null) return; // Cancelled
            if (!reason.trim()) {
                alert('A reason is required to flag vehicle issues.');
                return;
            }
        }

        fetch(`/api/delivery/${id}/verify-vehicle`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({
                verified: isApproved,
                reason: reason
            })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                const row = document.getElementById('row-' + id);
                const badge = row.querySelector('.verification-badge');
                
                badge.textContent = isApproved ? 'Verified' : 'Pending Review';
                badge.className = 'badge py-2 px-3 rounded-pill font-weight-bold verification-badge ' +
                    (isApproved ? 'bg-success-subtle text-success' : 'bg-warning-subtle text-warning');

                // Update Flag reason display
                let flagEl = row.querySelector('.flag-reason-text');
                if (flagEl) flagEl.remove();

                if (!isApproved && res.flag_reason) {
                    const cell = badge.parentElement;
                    cell.innerHTML += `<small class="text-danger d-block mt-1 flag-reason-text">Flagged: ${res.flag_reason}</small>`;
                }

                // Update actions button container
                const actionContainer = row.querySelector('.action-container');
                if (isApproved) {
                    actionContainer.innerHTML = `
                        <button class="btn btn-light btn-sm text-secondary border px-3" disabled style="font-size: 13px; border-radius: 6px;">
                            Approved
                        </button>
                    `;
                } else {
                    actionContainer.innerHTML = `
                        <button class="btn btn-danger btn-sm px-3" onclick="verifyVehicle(${id}, true)" style="background-color: var(--primary); border-color: var(--primary); font-size: 13px; border-radius: 6px;">
                            Approve
                        </button>
                        <button class="btn btn-outline-secondary btn-sm px-3" onclick="verifyVehicle(${id}, false)" style="font-size: 13px; border-radius: 6px;">
                            Flag Issue
                        </button>
                    `;
                }
                alert(isApproved ? 'Vehicle details verified and approved!' : 'Vehicle verification issue flagged.');
            }
        });
    }

    function previewRC(name, regNo) {
        document.getElementById('rcOwner').textContent = name;
        document.getElementById('rcNumber').textContent = regNo;
        const modal = new bootstrap.Modal(document.getElementById('rcModal'));
        modal.show();
    }
</script>

<!-- RC Preview Modal -->
<div class="modal fade" id="rcModal" tabindex="-1" aria-labelledby="rcModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content" style="border-radius: 12px; border: none; box-shadow: 0 10px 30px rgba(0,0,0,0.15);">
            <div class="modal-header bg-light border-0">
                <h5 class="modal-title font-weight-bold text-dark d-flex align-items-center gap-2" id="rcModalLabel">
                    <span class="material-symbols-outlined text-danger">verified_user</span>
                    RC Document Preview
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body text-center p-4">
                <div class="border rounded p-4 bg-light shadow-inner mb-3 text-start mx-auto" style="font-family: 'Courier New', Courier, monospace; max-width: 100%; border-radius: 8px; font-size: 14px; border: 2px dashed #ccc !important;">
                    <div class="text-center pb-2 mb-3" style="border-bottom: 2px solid #E23744;">
                        <h6 class="font-weight-bold text-danger mb-0" style="letter-spacing: 1px;">UNION OF INDIA</h6>
                        <small class="font-weight-bold text-secondary">CERTIFICATE OF REGISTRATION</small>
                    </div>
                    <div class="d-flex flex-column gap-2">
                        <div><strong>Owner Name:</strong> <span id="rcOwner" class="text-dark"></span></div>
                        <div><strong>Reg Number:</strong> <span id="rcNumber" class="text-dark font-weight-bold"></span></div>
                        <div><strong>Chassis No:</strong> <span class="text-secondary">MD3A12XY987654321</span></div>
                        <div><strong>Engine No:</strong> <span class="text-secondary">EG998234510</span></div>
                        <div><strong>Vehicle Class:</strong> <span class="text-secondary">MCYN (Motorcycle)</span></div>
                        <div><strong>Fuel Type:</strong> <span class="text-secondary">PETROL</span></div>
                        <div><strong>Registration Date:</strong> <span class="text-secondary">2024-03-12</span></div>
                        <div><strong>Validity:</strong> <span class="text-success font-weight-bold">UPTO 2039-03-11</span></div>
                    </div>
                </div>
                <p class="text-muted mb-0" style="font-size: 12px;">Digitally signed & verified via National Register (MoRTH / VAHAN)</p>
            </div>
            <div class="modal-footer bg-light border-0">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal" style="border-radius: 8px; font-size: 13.5px;">Close Preview</button>
            </div>
        </div>
    </div>
</div>
@endsection
