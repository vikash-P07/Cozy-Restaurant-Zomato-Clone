@extends('layouts.admin')

@section('title', 'FoodDash Admin - Banners & Offers')

@section('content')
<!-- Page Header -->
<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h2 class="h4 mb-1">Banner Management</h2>
        <p class="text-secondary mb-0">Manage homepage carousel slides and promotional offers.</p>
    </div>
    <button class="btn btn-danger d-flex align-items-center gap-2" onclick="openSlidePanel()" style="background-color: var(--primary); border-radius: 8px;">
        <span class="material-symbols-outlined">add</span>
        Add Banner
    </button>
</div>

<!-- Filters -->
<div class="d-flex justify-content-between align-items-center mb-4 border-bottom pb-2">
    <div class="d-flex gap-2">
        <button class="btn border-0 py-2.5 px-4 font-weight-bold filter-tab-btn text-danger border-bottom border-2 border-danger" id="tab-all" onclick="setFilter('all')">All Banners</button>
        <button class="btn border-0 py-2.5 px-4 font-weight-bold filter-tab-btn text-secondary" id="tab-active" onclick="setFilter('active')">Active</button>
        <button class="btn border-0 py-2.5 px-4 font-weight-bold filter-tab-btn text-secondary" id="tab-scheduled" onclick="setFilter('scheduled')">Scheduled</button>
        <button class="btn border-0 py-2.5 px-4 font-weight-bold filter-tab-btn text-secondary" id="tab-expired" onclick="setFilter('expired')">Expired</button>
    </div>
    
    <select class="form-select border shadow-sm w-auto" id="locationFilter" onchange="fetchBanners()" style="border-radius: 8px;">
        <option value="">All Locations</option>
        <option value="home_top_carousel">Home Top Carousel</option>
        <option value="home_mid_banner">Home Mid Banner</option>
        <option value="category_page">Category Page Banner</option>
    </select>
</div>

<!-- Banners Grid -->
<div class="row g-3" id="bannersGrid">
    <!-- Loaded via AJAX -->
</div>

<!-- Right Slide-in Side Panel -->
<div class="fixed-overlay d-none" id="slidePanelOverlay" onclick="closeSlidePanel()" style="position: fixed; top: 0; left: 0; width: 100vw; height: 100vh; background: rgba(0,0,0,0.4); z-index: 1040;"></div>
<div class="slide-panel shadow-lg bg-white d-flex flex-column" id="slidePanel" style="position: fixed; top: 0; right: 0; width: 420px; height: 100vh; z-index: 1050; transition: transform 0.3s ease-in-out; transform: translateX(100%);">
    <div class="p-3 border-bottom d-flex justify-content-between align-items-center bg-light">
        <h5 class="mb-0 font-weight-bold text-dark" id="slidePanelTitle">Add Promotional Banner</h5>
        <button type="button" class="btn-close" onclick="closeSlidePanel()"></button>
    </div>
    <form id="bannerForm" onsubmit="saveBanner(event)" class="d-flex flex-column flex-grow-1" style="height: calc(100vh - 60px);">
        <div class="p-4 flex-grow-1 overflow-y-auto" style="height: calc(100% - 70px);">
            <input type="hidden" id="bannerId">
            <div class="mb-3">
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Banner Title</label>
                <input type="text" class="form-control" id="bannerTitle" required style="border-radius: 8px;">
            </div>
            <div class="mb-3">
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Display Location</label>
                <select class="form-select" id="bannerLocation" required style="border-radius: 8px;">
                    <option value="home_top_carousel">Home Top Carousel</option>
                    <option value="home_mid_banner">Home Mid Banner</option>
                    <option value="category_page">Category Page Banner</option>
                </select>
            </div>
            <div class="mb-3">
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Link Type</label>
                <select class="form-select" id="bannerLinkType" onchange="toggleLinkValueInput()" required style="border-radius: 8px;">
                    <option value="restaurant">Restaurant Page</option>
                    <option value="coupon">Apply Coupon</option>
                    <option value="external_url">External URL</option>
                </select>
            </div>
            <div class="mb-3" id="conditionalField">
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Link Destination Value</label>
                <input type="text" class="form-control" id="bannerLinkValue" required style="border-radius: 8px;">
            </div>
            <div class="row g-2 mb-3">
                <div class="col-6">
                    <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Start Date</label>
                    <input type="date" class="form-control" id="bannerStartDate" required style="border-radius: 8px;">
                </div>
                <div class="col-6">
                    <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">End Date</label>
                    <input type="date" class="form-control" id="bannerEndDate" required style="border-radius: 8px;">
                </div>
            </div>
            <div class="mb-3">
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Banner Image (16:9)</label>
                <div class="border-2 border-dashed p-4 rounded text-center cursor-pointer position-relative hover-bg-light" style="border-radius: 8px; border-color: var(--border);">
                    <span class="material-symbols-outlined text-muted" style="font-size: 32px;">cloud_upload</span>
                    <p class="mb-1 text-dark font-weight-bold" style="font-size: 13px;">Click or drag file to upload</p>
                    <input type="file" class="opacity-0 position-absolute top-0 start-0 w-100 h-100 cursor-pointer" id="bannerImageFile">
                    <div class="mt-3 d-flex justify-content-center">
                        <img id="bannerImagePreview" src="" class="rounded border d-none" style="width: 120px; height: 70px; object-fit: cover;">
                    </div>
                </div>
            </div>
            <div class="form-check form-switch mt-3">
                <input class="form-check-input" type="checkbox" id="bannerActiveStatus" checked>
                <label class="form-check-label font-weight-bold" for="bannerActiveStatus" style="font-size: 13px;">Set Active Immediately</label>
            </div>
        </div>
        <div class="p-3 border-top bg-light d-flex gap-2 justify-content-end">
            <button type="button" class="btn btn-outline-secondary px-4" onclick="closeSlidePanel()" style="border-radius: 8px;">Cancel</button>
            <button type="submit" class="btn btn-danger px-4" style="background-color: var(--primary); border-radius: 8px;">Save Banner</button>
        </div>
    </form>
</div>
@endsection

@section('extra-js')
<script>
    let activeFilter = 'all';

    function setFilter(filter) {
        activeFilter = filter;
        document.querySelectorAll('.filter-tab-btn').forEach(btn => {
            btn.className = 'btn border-0 py-2.5 px-4 font-weight-bold filter-tab-btn text-secondary';
            btn.style.borderBottom = '';
        });
        const activeBtn = document.getElementById('tab-' + filter);
        activeBtn.className = 'btn border-0 py-2.5 px-4 font-weight-bold filter-tab-btn text-danger border-bottom border-2 border-danger';

        fetchBanners();
    }

    let cachedRestaurants = [];
    let cachedCoupons = [];

    function toggleLinkValueInput(presetValue = '') {
        const type = document.getElementById('bannerLinkType').value;
        const container = document.getElementById('conditionalField');
        
        if (type === 'restaurant') {
            container.innerHTML = `
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Select Restaurant</label>
                <select class="form-select" id="bannerLinkValue" required style="border-radius: 8px;">
                    <option value="">Loading restaurants...</option>
                </select>
            `;
            if (cachedRestaurants.length > 0) {
                renderRestaurantSelect(presetValue);
            } else {
                fetch('/api/cms/lookup/restaurants')
                    .then(res => res.json())
                    .then(data => {
                        cachedRestaurants = data;
                        renderRestaurantSelect(presetValue);
                    });
            }
        } else if (type === 'coupon') {
            container.innerHTML = `
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Select Coupon</label>
                <select class="form-select" id="bannerLinkValue" required style="border-radius: 8px;">
                    <option value="">Loading coupons...</option>
                </select>
            `;
            if (cachedCoupons.length > 0) {
                renderCouponSelect(presetValue);
            } else {
                fetch('/api/cms/lookup/coupons')
                    .then(res => res.json())
                    .then(data => {
                        cachedCoupons = data;
                        renderCouponSelect(presetValue);
                    });
            }
        } else {
            container.innerHTML = `
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">External URL</label>
                <input type="url" class="form-control" id="bannerLinkValue" placeholder="https://example.com" value="${presetValue}" required style="border-radius: 8px;">
            `;
        }
    }

    function renderRestaurantSelect(presetValue) {
        const select = document.getElementById('bannerLinkValue');
        if (!select) return;
        select.innerHTML = '<option value="">-- Select Restaurant --</option>';
        cachedRestaurants.forEach(r => {
            const selected = String(r.id) === String(presetValue) ? 'selected' : '';
            select.innerHTML += `<option value="${r.id}" ${selected}>${r.name} (ID: ${r.id})</option>`;
        });
    }

    function renderCouponSelect(presetValue) {
        const select = document.getElementById('bannerLinkValue');
        if (!select) return;
        select.innerHTML = '<option value="">-- Select Coupon --</option>';
        cachedCoupons.forEach(c => {
            const selected = String(c.code) === String(presetValue) ? 'selected' : '';
            select.innerHTML += `<option value="${c.code}" ${selected}>${c.code}</option>`;
        });
    }

    function openSlidePanel() {
        document.getElementById('bannerId').value = '';
        document.getElementById('bannerTitle').value = '';
        document.getElementById('bannerLocation').value = 'home_top_carousel';
        document.getElementById('bannerLinkType').value = 'restaurant';
        document.getElementById('bannerStartDate').value = '';
        document.getElementById('bannerEndDate').value = '';
        document.getElementById('bannerImageFile').required = true;
        document.getElementById('bannerImagePreview').classList.add('d-none');
        document.getElementById('bannerActiveStatus').checked = true;
        document.getElementById('slidePanelTitle').textContent = 'Add New Banner';
        toggleLinkValueInput();

        document.getElementById('slidePanelOverlay').classList.remove('d-none');
        document.getElementById('slidePanel').style.transform = 'translateX(0)';
    }

    function openEditModal(b) {
        document.getElementById('bannerId').value = b.id;
        document.getElementById('bannerTitle').value = b.title;
        document.getElementById('bannerLocation').value = b.display_location;
        document.getElementById('bannerLinkType').value = b.link_type;
        toggleLinkValueInput(b.link_value);

        document.getElementById('bannerStartDate').value = new Date(b.start_date).toISOString().split('T')[0];
        document.getElementById('bannerEndDate').value = new Date(b.end_date).toISOString().split('T')[0];
        document.getElementById('bannerImageFile').required = false;

        const preview = document.getElementById('bannerImagePreview');
        preview.src = b.image_url;
        preview.classList.remove('d-none');

        document.getElementById('bannerActiveStatus').checked = b.is_active;
        document.getElementById('slidePanelTitle').textContent = 'Edit Banner';

        document.getElementById('slidePanelOverlay').classList.remove('d-none');
        document.getElementById('slidePanel').style.transform = 'translateX(0)';
    }

    function closeSlidePanel() {
        document.getElementById('slidePanelOverlay').classList.add('d-none');
        document.getElementById('slidePanel').style.transform = 'translateX(100%)';
    }

    function fetchBanners() {
        const location = document.getElementById('locationFilter').value;
        let url = `/api/cms/banners?location=${location}`;
        if (activeFilter === 'active') {
            url += '&active=true';
        } else if (activeFilter === 'inactive') {
            url += '&active=false';
        }

        fetch(url)
            .then(res => res.json())
            .then(res => {
                if (res.status === 'success') {
                    renderBanners(res.data);
                }
            });
    }

    function renderBanners(banners) {
        const grid = document.getElementById('bannersGrid');
        grid.innerHTML = '';

        if (banners.length === 0) {
            grid.innerHTML = `
                <div class="col-12 text-center py-5">
                    <span class="material-symbols-outlined text-muted mb-2" style="font-size: 48px;">photo_library</span>
                    <h5 class="h6 text-secondary">No Banners Found</h5>
                </div>
            `;
            return;
        }

        banners.forEach(b => {
            const today = new Date().toISOString().split('T')[0];
            const start = new Date(b.start_date).toISOString().split('T')[0];
            const end = new Date(b.end_date).toISOString().split('T')[0];

            let statusBadge = '';
            if (!b.is_active) {
                statusBadge = '<span class="badge bg-secondary-subtle text-secondary py-1 px-3 rounded-pill font-weight-bold">Inactive</span>';
            } else if (today < start) {
                statusBadge = '<span class="badge bg-warning-subtle text-warning py-1 px-3 rounded-pill font-weight-bold">Scheduled</span>';
            } else if (today > end) {
                statusBadge = '<span class="badge bg-danger-subtle text-danger py-1 px-3 rounded-pill font-weight-bold">Expired</span>';
            } else {
                statusBadge = '<span class="badge bg-success-subtle text-success py-1 px-3 rounded-pill font-weight-bold">Active</span>';
            }

            const card = document.createElement('div');
            card.className = 'col-12 col-md-6 col-lg-4 col-xl-3';
            card.innerHTML = `
                <div class="card shadow-sm border h-100 group position-relative" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
                    <div style="position: relative; height: 140px;" class="aspect-video bg-light">
                        <img src="${b.image_url}" class="w-100 h-100" style="object-fit: cover;">
                        <span class="position-absolute top-2 start-2 badge bg-dark text-white text-uppercase" style="font-size: 10px;">${b.display_location.replace(/_/g, ' ')}</span>
                    </div>
                    <div class="card-body p-3 d-flex flex-column justify-content-between">
                        <div>
                            <h6 class="font-weight-bold text-dark mb-1 text-truncate">${b.title}</h6>
                            <small class="text-secondary d-block mb-3">Link: <strong>${b.link_type}</strong> (${b.link_value})</small>
                        </div>
                        <div class="d-flex justify-content-between align-items-center pt-2 border-top">
                            <div>${statusBadge}</div>
                            <div class="d-flex gap-1">
                                <button class="btn btn-outline-secondary btn-sm p-1 d-flex" onclick="openEditModal(${JSON.stringify(b).replace(/"/g, '&quot;')})"><span class="material-symbols-outlined" style="font-size:16px;">edit</span></button>
                                <button class="btn btn-outline-danger btn-sm p-1 d-flex" onclick="deleteBanner(${b.id})"><span class="material-symbols-outlined" style="font-size:16px;">delete</span></button>
                                <button class="btn btn-outline-primary btn-sm p-1 d-flex" onclick="toggleStatus(${b.id})"><span class="material-symbols-outlined" style="font-size:16px;">sync_alt</span></button>
                            </div>
                        </div>
                    </div>
                </div>
            `;
            grid.appendChild(card);
        });
    }

    function saveBanner(event) {
        event.preventDefault();
        const id = document.getElementById('bannerId').value;
        const formData = new FormData();
        formData.append('title', document.getElementById('bannerTitle').value);
        formData.append('display_location', document.getElementById('bannerLocation').value);
        formData.append('link_type', document.getElementById('bannerLinkType').value);
        formData.append('link_value', document.getElementById('bannerLinkValue').value);
        formData.append('start_date', document.getElementById('bannerStartDate').value);
        formData.append('end_date', document.getElementById('bannerEndDate').value);
        formData.append('is_active', document.getElementById('bannerActiveStatus').checked);

        const file = document.getElementById('bannerImageFile').files[0];
        if (file) {
            formData.append('image', file);
        }

        let url = '/api/cms/banners';
        if (id) {
            url += '/' + id;
        }

        fetch(url, {
            method: 'POST',
            body: formData
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                closeSlidePanel();
                fetchBanners();
            }
        });
    }

    function deleteBanner(id) {
        if (!confirm('Are you sure you want to delete this promotional banner?')) return;
        fetch(`/api/cms/banners/${id}`, {
            method: 'DELETE'
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                fetchBanners();
            }
        });
    }

    function toggleStatus(id) {
        fetch(`/api/cms/banners/${id}/toggle`, {
            method: 'PATCH'
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                fetchBanners();
            }
        });
    }

    fetchBanners();
</script>
@endsection
