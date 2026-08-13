@extends('layouts.admin')

@section('title', 'FoodDash Admin - Restaurant Approvals')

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
    <h2 class="h4 mb-1">Restaurant Approvals</h2>
    <p class="text-secondary mb-0">Manage and review pending restaurant partnership applications.</p>
</div>

<!-- Tabs Bar -->
<div class="card p-2 mb-4 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
    <div class="d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-3">
        <div class="nav nav-pills gap-1">
            <a href="{{ url('/approval/queue?tab=pending') }}" class="nav-link px-3 py-2 text-decoration-none rounded-lg d-flex align-items-center gap-2 {{ $activeTab == 'pending' ? 'active bg-danger text-white' : 'text-secondary hover-bg-light' }}" style="{{ $activeTab == 'pending' ? 'background-color: var(--primary) !important;' : '' }}">
                Pending
                <span class="badge {{ $activeTab == 'pending' ? 'bg-white text-danger' : 'bg-secondary-subtle text-dark' }} tab-badge">{{ $counts['pending'] }}</span>
            </a>
            <a href="{{ url('/approval/queue?tab=under_review') }}" class="nav-link px-3 py-2 text-decoration-none rounded-lg d-flex align-items-center gap-2 {{ $activeTab == 'under_review' ? 'active bg-danger text-white' : 'text-secondary hover-bg-light' }}" style="{{ $activeTab == 'under_review' ? 'background-color: var(--primary) !important;' : '' }}">
                Under Review
                <span class="badge {{ $activeTab == 'under_review' ? 'bg-white text-danger' : 'bg-secondary-subtle text-dark' }} tab-badge">{{ $counts['under_review'] }}</span>
            </a>
            <a href="{{ url('/approval/queue?tab=approved') }}" class="nav-link px-3 py-2 text-decoration-none rounded-lg d-flex align-items-center gap-2 {{ $activeTab == 'approved' ? 'active bg-danger text-white' : 'text-secondary hover-bg-light' }}" style="{{ $activeTab == 'approved' ? 'background-color: var(--primary) !important;' : '' }}">
                Approved
                <span class="badge {{ $activeTab == 'approved' ? 'bg-white text-danger' : 'bg-secondary-subtle text-dark' }} tab-badge">{{ $counts['approved'] }}</span>
            </a>
            <a href="{{ url('/approval/queue?tab=rejected') }}" class="nav-link px-3 py-2 text-decoration-none rounded-lg d-flex align-items-center gap-2 {{ $activeTab == 'rejected' ? 'active bg-danger text-white' : 'text-secondary hover-bg-light' }}" style="{{ $activeTab == 'rejected' ? 'background-color: var(--primary) !important;' : '' }}">
                Rejected
                <span class="badge {{ $activeTab == 'rejected' ? 'bg-white text-danger' : 'bg-secondary-subtle text-dark' }} tab-badge">{{ $counts['rejected'] }}</span>
            </a>
        </div>
    </div>
</div>

<!-- List of Pending Cards -->
<div class="d-flex flex-column gap-3">
    @forelse($restaurants as $restaurant)
    <div class="card p-3 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
        <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
            <div>
                <div class="d-flex align-items-center gap-2 mb-2">
                    <h3 class="h5 mb-0 text-dark font-weight-bold">{{ $restaurant->name }}</h3>
                    @if($activeTab == 'pending')
                    <span class="badge bg-warning-subtle text-warning py-1 px-3 rounded-pill" style="font-size: 11px;">Pending Review</span>
                    @elseif($activeTab == 'approved')
                    <span class="badge bg-success-subtle text-success py-1 px-3 rounded-pill" style="font-size: 11px;">Approved</span>
                    @else
                    <span class="badge bg-danger-subtle text-danger py-1 px-3 rounded-pill" style="font-size: 11px;">Rejected/Suspended</span>
                    @endif
                </div>
                
                <div class="row g-2 text-secondary" style="font-size: 13.5px;">
                    <div class="col-6 col-md-3">
                        <strong class="text-dark">Owner:</strong> {{ $restaurant->owner_name }}
                    </div>
                    <div class="col-6 col-md-3">
                        <strong class="text-dark">City:</strong> {{ $restaurant->city }}
                    </div>
                    <div class="col-6 col-md-3">
                        <strong class="text-dark">Submitted:</strong> {{ $restaurant->submitted_date }}
                    </div>
                    <div class="col-6 col-md-3">
                        <strong class="text-dark">Email:</strong> {{ $restaurant->owner_email }}
                    </div>
                </div>
            </div>
            
            <div class="d-flex align-items-center gap-2 justify-content-md-end">
                @if($activeTab == 'pending' || $activeTab == 'under_review')
                <a href="{{ url('/approval/kyc/'.$restaurant->id) }}" class="btn btn-outline-danger px-4 py-2" style="font-size: 13.5px; border-color: var(--primary); color: var(--primary);">
                    Review Request
                </a>
                @else
                <a href="{{ url('/approval/status/'.$restaurant->id) }}" class="btn btn-light border px-4 py-2 text-secondary" style="font-size: 13.5px;">
                    Manage Status
                </a>
                @endif
            </div>
        </div>
    </div>
    @empty
    <div class="card p-5 text-center border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
        <span class="material-symbols-outlined text-muted mb-2" style="font-size: 48px;">inbox</span>
        <h5 class="h6 text-secondary mb-0">No restaurant applications in this tab.</h5>
    </div>
    @endforelse
</div>
@endsection
