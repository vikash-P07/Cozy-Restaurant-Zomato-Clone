@extends('layouts.admin')

@section('title', 'FoodDash Admin - Delivery Partner Approvals')

@section('extra-css')
<style>
    .tab-badge {
        font-size: 11px;
        font-weight: 700;
        padding: 2px 6px;
        border-radius: 50%;
    }
</style>
@endsection

@section('content')
<!-- Header Section -->
<div class="mb-4">
    <h2 class="h4 mb-1">Delivery Partner KYC Approvals</h2>
    <p class="text-secondary mb-0">Manage and review pending delivery partner applications and verify KYC submissions.</p>
</div>

<!-- Tabs Bar -->
<div class="card p-2 mb-4 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
    <div class="d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-3">
        <div class="nav nav-pills gap-1">
            <a href="{{ url('/delivery/queue?tab=pending') }}" class="nav-link px-3 py-2 text-decoration-none rounded-lg d-flex align-items-center gap-2 {{ $activeTab == 'pending' ? 'active bg-danger text-white' : 'text-secondary hover-bg-light' }}" style="{{ $activeTab == 'pending' ? 'background-color: var(--primary) !important;' : '' }}">
                Pending
                <span class="badge {{ $activeTab == 'pending' ? 'bg-white text-danger' : 'bg-secondary-subtle text-dark' }} tab-badge">{{ $counts['pending'] }}</span>
            </a>
            <a href="{{ url('/delivery/queue?tab=approved') }}" class="nav-link px-3 py-2 text-decoration-none rounded-lg d-flex align-items-center gap-2 {{ $activeTab == 'approved' ? 'active bg-danger text-white' : 'text-secondary hover-bg-light' }}" style="{{ $activeTab == 'approved' ? 'background-color: var(--primary) !important;' : '' }}">
                Approved
                <span class="badge {{ $activeTab == 'approved' ? 'bg-white text-danger' : 'bg-secondary-subtle text-dark' }} tab-badge">{{ $counts['approved'] }}</span>
            </a>
            <a href="{{ url('/delivery/queue?tab=rejected') }}" class="nav-link px-3 py-2 text-decoration-none rounded-lg d-flex align-items-center gap-2 {{ $activeTab == 'rejected' ? 'active bg-danger text-white' : 'text-secondary hover-bg-light' }}" style="{{ $activeTab == 'rejected' ? 'background-color: var(--primary) !important;' : '' }}">
                Rejected/Flagged
                <span class="badge {{ $activeTab == 'rejected' ? 'bg-white text-danger' : 'bg-secondary-subtle text-dark' }} tab-badge">{{ $counts['rejected'] }}</span>
            </a>
        </div>
    </div>
</div>

<!-- List of Pending Cards -->
<div class="d-flex flex-column gap-3">
    @forelse($partners as $partner)
    <div class="card p-3 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
            <div>
                <div class="d-flex align-items-center gap-2 mb-2">
                    <h3 class="h5 mb-0 text-dark font-weight-bold">{{ $partner->name }}</h3>
                    @if($activeTab == 'pending')
                    <span class="badge bg-warning-subtle text-warning py-1 px-3 rounded-pill" style="font-size: 11px;">Pending KYC</span>
                    @elseif($activeTab == 'approved')
                    <span class="badge bg-success-subtle text-success py-1 px-3 rounded-pill" style="font-size: 11px;">Approved</span>
                    @else
                    <span class="badge bg-danger-subtle text-danger py-1 px-3 rounded-pill" style="font-size: 11px;">Flagged</span>
                    @endif
                </div>
                
                <div class="row g-2 text-secondary" style="font-size: 13.5px;">
                    <div class="col-6 col-md-4">
                        <strong class="text-dark">Phone:</strong> {{ $partner->phone }}
                    </div>
                    <div class="col-6 col-md-4">
                        <strong class="text-dark">City:</strong> {{ $partner->city ?: 'Mumbai' }}
                    </div>
                    <div class="col-6 col-md-4">
                        <strong class="text-dark">Vehicle:</strong> <span class="text-capitalize">{{ $partner->vehicle_type }}</span> ({{ $partner->vehicle_number ?: 'N/A' }})
                    </div>
                </div>
            </div>
            
            <div class="d-flex align-items-center gap-2 justify-content-md-end">
                <a href="{{ url('/delivery/kyc/'.$partner->id) }}" class="btn btn-outline-danger px-4 py-2" style="font-size: 13.5px; border-color: var(--primary); color: var(--primary); border-radius: 8px;">
                    Review Request
                </a>
            </div>
        </div>
    </div>
    @empty
    <div class="card p-5 text-center border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
        <span class="material-symbols-outlined text-muted mb-2" style="font-size: 48px;">inbox</span>
        <h5 class="h6 text-secondary mb-0">No delivery partner applications in this tab.</h5>
    </div>
    @endforelse
</div>
@endsection
