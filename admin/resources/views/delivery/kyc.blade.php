@extends('layouts.admin')

@section('title', 'FoodDash Admin - Zomato 2 Delivery Partner KYC Review')

@section('extra-css')
<style>
    .doc-card {
        border-radius: 12px;
        transition: transform 0.2s, box-shadow 0.2s;
    }
    .doc-card:hover {
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(0,0,0,0.05);
    }
    .sticky-bar {
        position: sticky;
        bottom: 0;
        background-color: #FFFFFF;
        border-top: 1px solid var(--border);
        margin: 20px -24px -24px -24px;
        padding: 16px 24px;
        z-index: 10;
        box-shadow: 0 -4px 12px rgba(0,0,0,0.03);
    }
</style>
@endsection

@section('content')
<!-- Page Header -->
<div class="mb-4">
    <a href="{{ url('/delivery/queue') }}" class="btn btn-link text-decoration-none text-danger p-0 d-flex align-items-center gap-1 mb-2" style="font-size: 14px;">
        <span class="material-symbols-outlined" style="font-size: 16px;">arrow_back</span>
        Back to KYC Queue
    </a>
    <h2 class="h4 mb-1">Review Partner KYC</h2>
    <p class="text-secondary mb-0">App ID: <strong>#DP-{{ 202300 + $partner->id }}</strong> | Current Status: <span class="badge bg-warning text-dark font-weight-bold" id="main-kyc-status">{{ $partner->kyc_status }}</span></p>
</div>

<div class="row g-4 mb-5">
    <!-- Left Column: Uploaded Documents -->
    <div class="col-12 col-lg-6">
        <h3 class="h6 mb-3 font-weight-bold text-uppercase" style="font-size: 13px; letter-spacing: 0.5px;">Uploaded Documents</h3>
        
        <div class="d-flex flex-column gap-3">
            @php
                $docs = [
                    ['name' => 'Aadhaar / National ID Proof', 'file' => 'aadhaar_card_front_back.pdf', 'type' => 'aadhaar', 'status' => $partner->aadhaar_status],
                    ['name' => 'Driving License', 'file' => 'driving_license_valid.pdf', 'type' => 'license', 'status' => $partner->license_status],
                    ['name' => 'Vehicle Registration Certificate (RC)', 'file' => 'vehicle_rc_copy.pdf', 'type' => 'rc', 'status' => $partner->rc_status],
                ];
            @endphp

            @foreach($docs as $doc)
            <div class="card p-3 border doc-card shadow-sm d-flex flex-row align-items-center justify-content-between" style="background-color: #FFFFFF;">
                <div class="d-flex align-items-center gap-3">
                    <div class="icon-circle text-danger" style="background-color: rgba(226, 55, 68, 0.1); width: 44px; height: 44px; display: flex; align-items: center; justify-content: center; border-radius: 50%;">
                        <span class="material-symbols-outlined">description</span>
                    </div>
                    <div>
                        <div class="d-flex align-items-center gap-2">
                            <h4 class="h6 mb-0 font-weight-bold text-dark" style="font-size: 14px;">{{ $doc['name'] }}</h4>
                            @php
                                $badgeClass = 'bg-warning-subtle text-warning';
                                if ($doc['status'] === 'Approved') $badgeClass = 'bg-success-subtle text-success';
                                if ($doc['status'] === 'Rejected') $badgeClass = 'bg-danger-subtle text-danger';
                            @endphp
                            <span class="badge {{ $badgeClass }} doc-badge" id="badge-{{ $doc['type'] }}" style="font-size:10px;">{{ $doc['status'] ?: 'Pending' }}</span>
                        </div>
                        <small class="text-muted" style="font-size: 12px;">{{ $doc['file'] }}</small>
                    </div>
                </div>
                
                <div class="d-flex align-items-center gap-1">
                    <button class="btn btn-light btn-sm text-success border d-flex align-items-center justify-content-center" onclick="updateDocStatus('{{ $doc['type'] }}', 'Approved')" title="Approve Document">
                        <span class="material-symbols-outlined" style="font-size: 18px;">check</span>
                    </button>
                    <button class="btn btn-light btn-sm text-danger border d-flex align-items-center justify-content-center" onclick="updateDocStatus('{{ $doc['type'] }}', 'Rejected')" title="Reject Document">
                        <span class="material-symbols-outlined" style="font-size: 18px;">close</span>
                    </button>
                </div>
            </div>
            @endforeach
        </div>
    </div>

    <!-- Right Column: Applicant Profile details -->
    <div class="col-12 col-lg-6">
        <h3 class="h6 mb-3 font-weight-bold text-uppercase" style="font-size: 13px; letter-spacing: 0.5px;">Applicant Details</h3>
        
        <div class="card p-4 border shadow-sm mb-4" style="border-radius: 12px; background-color: #FFFFFF;">
            <form class="row g-3">
                <div class="col-12">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 12px;">Full Name</label>
                    <input type="text" class="form-control bg-light" value="{{ $partner->name }}" readonly>
                </div>
                <div class="col-6">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 12px;">Phone Number</label>
                    <input type="text" class="form-control bg-light" value="{{ $partner->phone }}" readonly>
                </div>
                <div class="col-6">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 12px;">Email Address</label>
                    <input type="text" class="form-control bg-light" value="{{ $partner->email }}" readonly>
                </div>
                <div class="col-12">
                    <label class="form-label text-secondary font-weight-bold" style="font-size: 12px;">Residential Address</label>
                    <textarea class="form-control bg-light" rows="2" readonly>{{ $partner->address }}</textarea>
                </div>
                
                <div class="col-12 mt-4 pt-3 border-top">
                    <h4 class="h6 font-weight-bold text-dark mb-3">Vehicle Details & DL</h4>
                    <div class="row g-2">
                        <div class="col-6">
                            <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Vehicle Type</label>
                            <input type="text" class="form-control bg-light" value="{{ $partner->vehicle_type }}" readonly>
                        </div>
                        <div class="col-6">
                            <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Registration Number</label>
                            <input type="text" class="form-control bg-light" value="{{ $partner->vehicle_reg }}" readonly>
                        </div>
                        <div class="col-12">
                            <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Driving License (DL) Number</label>
                            <input type="text" class="form-control bg-light" value="{{ $partner->license_no }}" readonly>
                        </div>
                    </div>
                </div>
            </form>
        </div>
    </div>
</div>

<!-- Sticky Bottom Action Bar -->
<div class="sticky-bar d-flex justify-content-end align-items-center gap-2">
    <button class="btn btn-outline-danger px-4 py-2" onclick="rejectApplication()" style="font-size: 14px; border-color: var(--primary); color: var(--primary); border-radius: 8px;">
        Flag / Reject
    </button>
    <button class="btn btn-danger px-4 py-2" onclick="approveApplication()" style="font-size: 14px; background-color: var(--primary); border-color: var(--primary); border-radius: 8px;">
        Approve Partner
    </button>
</div>
@endsection

@section('extra-js')
<script>
    function updateDocStatus(docType, targetStatus) {
        fetch(`/api/delivery/{{ $partner->id }}/kyc-status`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({
                document_type: docType,
                status: targetStatus
            })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                const badge = document.getElementById('badge-' + docType);
                badge.textContent = targetStatus;
                badge.className = 'badge doc-badge ' + 
                    (targetStatus === 'Approved' ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger');
            }
        });
    }

    function approveApplication() {
        if (!confirm('Are you sure you want to approve this delivery partner? Their status will be set to Active.')) return;

        fetch(`/api/delivery/{{ $partner->id }}/kyc-decide`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({
                status: 'Approved'
            })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                alert('Delivery partner approved successfully!');
                window.location.href = res.redirect;
            }
        });
    }

    function rejectApplication() {
        const reason = prompt('Please enter the reason for flagging this delivery partner KYC:');
        if (reason === null) return;
        if (!reason.trim()) {
            alert('A reason is required to flag the application.');
            return;
        }

        fetch(`/api/delivery/{{ $partner->id }}/kyc-decide`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({
                status: 'Flagged',
                reason: reason
            })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                alert('Delivery partner KYC status set to Flagged.');
                window.location.href = res.redirect;
            }
        });
    }
</script>
@endsection
