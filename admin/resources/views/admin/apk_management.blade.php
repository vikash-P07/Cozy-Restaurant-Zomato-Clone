@extends('layouts.admin')

@section('extra-css')
<style>
    .apk-card {
        transition: transform 0.2s, box-shadow 0.2s;
    }
    .apk-card:hover {
        transform: translateY(-2px);
        box-shadow: 0 4px 12px var(--shadow-color);
    }
    .badge-live {
        background-color: var(--success);
        color: white;
    }
    .badge-inactive {
        background-color: var(--text-secondary);
        color: white;
    }
    .nav-tabs .nav-link {
        color: var(--text-secondary);
        border: none;
        border-bottom: 2px solid transparent;
        font-weight: 600;
        padding: 12px 20px;
    }
    .nav-tabs .nav-link.active {
        color: var(--danger);
        background: transparent;
        border-bottom: 2px solid var(--danger);
    }
    .analytics-card {
        background: linear-gradient(135deg, rgba(220,53,69,0.05) 0%, rgba(220,53,69,0.01) 100%);
        border-left: 4px solid var(--danger);
    }
</style>
@endsection

@section('content')
<div class="container-fluid py-4">
    <!-- Header -->
    <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
        <div>
            <h2 class="h4 font-weight-bold text-dark mb-1">APK & Release Management</h2>
            <p class="text-muted mb-0">Upload and manage application binaries, play store links, force updates, and track downloads.</p>
        </div>
        <button type="button" class="btn btn-danger d-flex align-items-center gap-2" data-bs-toggle="modal" data-bs-target="#uploadReleaseModal">
            <span class="material-symbols-outlined">upload</span>
            Publish New Version
        </button>
    </div>

    <!-- Alert Notifications -->
    @if(session('success'))
        <div class="alert alert-success alert-dismissible fade show border-0 shadow-sm mb-4" role="alert">
            <div class="d-flex align-items-center gap-2">
                <span class="material-symbols-outlined text-success">check_circle</span>
                <strong>Success!</strong> {{ session('success') }}
            </div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    @endif

    <!-- Download Analytics Cards -->
    <div class="row g-3 mb-4">
        <div class="col-6 col-lg-3">
            <div class="kpi-card analytics-card d-flex align-items-center justify-content-between">
                <div>
                    <small class="text-muted font-weight-bold d-block text-uppercase mb-1" style="font-size: 11px;">Total Downloads</small>
                    <h3 class="mb-0 font-weight-bold text-dark">{{ number_format($analytics['total']) }}</h3>
                </div>
                <div class="rounded p-2 bg-light text-danger">
                    <span class="material-symbols-outlined" style="font-size: 32px;">download</span>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="kpi-card analytics-card d-flex align-items-center justify-content-between">
                <div>
                    <small class="text-muted font-weight-bold d-block text-uppercase mb-1" style="font-size: 11px;">Unique Devices</small>
                    <h3 class="mb-0 font-weight-bold text-dark">{{ number_format($analytics['unique']) }}</h3>
                </div>
                <div class="rounded p-2 bg-light text-primary">
                    <span class="material-symbols-outlined" style="font-size: 32px;">devices</span>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="kpi-card analytics-card d-flex align-items-center justify-content-between">
                <div>
                    <small class="text-muted font-weight-bold d-block text-uppercase mb-1" style="font-size: 11px;">Downloads Today</small>
                    <h3 class="mb-0 font-weight-bold text-dark">{{ number_format($analytics['today']) }}</h3>
                </div>
                <div class="rounded p-2 bg-light text-success">
                    <span class="material-symbols-outlined" style="font-size: 32px;">today</span>
                </div>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="kpi-card analytics-card d-flex align-items-center justify-content-between">
                <div>
                    <small class="text-muted font-weight-bold d-block text-uppercase mb-1" style="font-size: 11px;">Last 30 Days</small>
                    <h3 class="mb-0 font-weight-bold text-dark">{{ number_format($analytics['monthly']) }}</h3>
                </div>
                <div class="rounded p-2 bg-light text-warning">
                    <span class="material-symbols-outlined" style="font-size: 32px;">calendar_month</span>
                </div>
            </div>
        </div>
    </div>

    <!-- Quick App Distribution Stats -->
    <div class="row g-3 mb-4">
        <div class="col-12 col-md-4">
            <div class="kpi-card border-top border-danger border-3">
                <h5 class="h6 font-weight-bold text-muted mb-3">Customer App Downloads</h5>
                <div class="d-flex align-items-center justify-content-between">
                    <span class="h3 font-weight-bold mb-0 text-dark">{{ number_format($analytics['app_stats']['customer'] ?? 0) }}</span>
                    <span class="text-muted">Total hits</span>
                </div>
            </div>
        </div>
        <div class="col-12 col-md-4">
            <div class="kpi-card border-top border-warning border-3">
                <h5 class="h6 font-weight-bold text-muted mb-3">Restaurant App Downloads</h5>
                <div class="d-flex align-items-center justify-content-between">
                    <span class="h3 font-weight-bold mb-0 text-dark">{{ number_format($analytics['app_stats']['restaurant'] ?? 0) }}</span>
                    <span class="text-muted">Total hits</span>
                </div>
            </div>
        </div>
        <div class="col-12 col-md-4">
            <div class="kpi-card border-top border-success border-3">
                <h5 class="h6 font-weight-bold text-muted mb-3">Delivery App Downloads</h5>
                <div class="d-flex align-items-center justify-content-between">
                    <span class="h3 font-weight-bold mb-0 text-dark">{{ number_format($analytics['app_stats']['delivery'] ?? 0) }}</span>
                    <span class="text-muted">Total hits</span>
                </div>
            </div>
        </div>
    </div>

    <!-- Tabs Navigation -->
    <div class="card border-0 shadow-sm mb-4">
        <div class="card-header bg-transparent border-bottom">
            <ul class="nav nav-tabs card-header-tabs border-0" id="releaseTabs" role="tablist">
                <li class="nav-item" role="presentation">
                    <button class="nav-link active" id="customer-tab" data-bs-toggle="tab" data-bs-target="#customer" type="button" role="tab">Customer App</button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link" id="vender-tab" data-bs-toggle="tab" data-bs-target="#vender" type="button" role="tab">Restaurant Partner</button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link" id="delivery-tab" data-bs-toggle="tab" data-bs-target="#delivery" type="button" role="tab">Delivery Partner</button>
                </li>
            </ul>
        </div>
        <div class="card-body">
            <div class="tab-content" id="releaseTabsContent">
                <!-- Customer App Tab -->
                <div class="tab-pane fade show active" id="customer" role="tabpanel">
                    @include('admin.partials.releases_table', ['releases' => $customerReleases, 'appType' => 'customer'])
                </div>
                <!-- Restaurant Partner Tab -->
                <div class="tab-pane fade" id="vender" role="tabpanel">
                    @include('admin.partials.releases_table', ['releases' => $venderReleases, 'appType' => 'restaurant'])
                </div>
                <!-- Delivery Partner Tab -->
                <div class="tab-pane fade" id="delivery" role="tabpanel">
                    @include('admin.partials.releases_table', ['releases' => $deliveryReleases, 'appType' => 'delivery'])
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Upload / Publish Modal -->
<div class="modal fade" id="uploadReleaseModal" tabindex="-1" aria-labelledby="uploadReleaseModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg">
        <div class="modal-content border-0 shadow-lg">
            <div class="modal-header bg-danger text-white">
                <h5 class="modal-title font-weight-bold d-flex align-items-center gap-2" id="uploadReleaseModalLabel">
                    <span class="material-symbols-outlined">upload_file</span>
                    Publish New Release Version
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <form action="{{ route('admin.apk-management.store') }}" method="POST" enctype="multipart/form-data">
                @csrf
                <div class="modal-body p-4">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label font-weight-bold">Select Application <span class="text-danger">*</span></label>
                            <select class="form-select" name="app_type" required>
                                <option value="customer">Customer App</option>
                                <option value="restaurant">Restaurant Partner App</option>
                                <option value="delivery">Delivery Partner App</option>
                            </select>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label font-weight-bold">App Icon (Optional)</label>
                            <input type="file" class="form-control" name="app_icon" accept="image/*">
                        </div>

                        <div class="col-md-6">
                            <label class="form-label font-weight-bold">Version Name <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" name="version_name" placeholder="e.g. 1.0.0" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label font-weight-bold">Version Code / Build Name <span class="text-danger">*</span></label>
                            <input type="number" class="form-control" name="version_code" placeholder="e.g. 1" required>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label font-weight-bold">Build Number (Optional)</label>
                            <input type="text" class="form-control" name="build_number" placeholder="e.g. 1.0.0.1">
                        </div>
                        <div class="col-md-6">
                            <label class="form-label font-weight-bold">Minimum Supported Version <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" name="min_supported_version" placeholder="e.g. 1.0.0" required>
                        </div>

                        <div class="col-md-6">
                            <label class="form-label font-weight-bold">Minimum Supported Code <span class="text-danger">*</span></label>
                            <input type="number" class="form-control" name="min_supported_code" placeholder="e.g. 1" required>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label font-weight-bold">Google Play Store URL (Optional)</label>
                            <input type="url" class="form-control" name="play_store_url" placeholder="https://play.google.com/store/apps/details?...">
                        </div>

                        <div class="col-12">
                            <label class="form-label font-weight-bold">Upload Binary File (APK / AAB) <span class="text-muted">(Optional if Play Store URL set)</span></label>
                            <input type="file" class="form-control" name="apk_file" accept=".apk,.aab">
                            <small class="text-muted">Maximum upload size: 150MB</small>
                        </div>

                        <div class="col-12">
                            <label class="form-label font-weight-bold">Release Notes / Changelog</label>
                            <textarea class="form-control" name="release_notes" rows="3" placeholder="What's new in this version..."></textarea>
                        </div>

                        <div class="col-12 border-top pt-3 mt-4">
                            <h6 class="font-weight-bold mb-3">Settings & Control Flags</h6>
                            <div class="d-flex flex-wrap gap-4">
                                <div class="form-check form-switch">
                                    <input class="form-check-input" type="checkbox" name="is_download_enabled" id="is_download_enabled" checked>
                                    <label class="form-check-label font-weight-bold" for="is_download_enabled">Enable Direct Downloads</label>
                                </div>
                                <div class="form-check form-switch">
                                    <input class="form-check-input" type="checkbox" name="is_force_update" id="is_force_update">
                                    <label class="form-check-label font-weight-bold" for="is_force_update">Force Update Required</label>
                                </div>
                                <div class="form-check form-switch">
                                    <input class="form-check-input" type="checkbox" name="is_optional_update" id="is_optional_update" checked>
                                    <label class="form-check-label font-weight-bold" for="is_optional_update">Optional Update Alert</label>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
                <div class="modal-footer border-top bg-light">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="submit" class="btn btn-danger">Publish Release</button>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection
