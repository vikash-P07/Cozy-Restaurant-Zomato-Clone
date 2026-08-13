@extends('layouts.admin')

@section('title', 'COZY Admin - Centralized Document Verification')

@section('extra-css')
<style>
    .doc-preview-container {
        position: relative;
        background-color: #1a1a1a;
        border-radius: 8px;
        overflow: hidden;
        min-height: 380px;
        display: flex;
        align-items: center;
        justify-content: center;
    }
    .doc-preview-img {
        max-width: 100%;
        max-height: 500px;
        transition: transform 0.2s ease-in-out;
        transform-origin: center center;
    }
    .doc-toolbar {
        position: absolute;
        bottom: 12px;
        left: 50%;
        transform: translateX(-50%);
        background: rgba(0, 0, 0, 0.75);
        backdrop-filter: blur(4px);
        padding: 6px 16px;
        border-radius: 30px;
        display: flex;
        gap: 12px;
        z-index: 10;
    }
    .doc-toolbar button, .doc-toolbar a {
        color: white;
        background: none;
        border: none;
        padding: 4px;
        display: flex;
        align-items: center;
        justify-content: center;
        border-radius: 50%;
        transition: background 0.2s;
        text-decoration: none;
    }
    .doc-toolbar button:hover, .doc-toolbar a:hover {
        background: rgba(255, 255, 255, 0.2);
    }
    .history-timeline {
        position: relative;
        padding-left: 20px;
        border-left: 2px solid var(--border);
    }
    .history-item {
        position: relative;
        margin-bottom: 16px;
    }
    .history-item::before {
        content: '';
        position: absolute;
        left: -25px;
        top: 4px;
        width: 12px;
        height: 12px;
        border-radius: 50%;
        background-color: var(--primary);
        border: 2px solid white;
    }
</style>
@endsection

@section('content')
<!-- Page Header -->
<div class="d-flex justify-content-between align-items-center mb-4">
    <div>
        <h2 class="h4 mb-1">Centralized Document Verification</h2>
        <p class="text-secondary mb-0">Verify, audit, approve, or request re-upload of partner documents in real time.</p>
    </div>
    <div class="d-flex gap-2">
        <button class="btn btn-outline-secondary d-flex align-items-center gap-1" onclick="fetchDocuments()" style="font-size: 13px; border-radius: 8px;">
            <span class="material-symbols-outlined" style="font-size: 18px;">refresh</span>
            Refresh List
        </button>
    </div>
</div>

<!-- KPI Dashboard Cards -->
<div class="row g-3 mb-4">
    <div class="col-6 col-md-2">
        <div class="kpi-card hover-warning h-100">
            <small class="text-secondary d-block" style="font-size: 12px;">Pending Review</small>
            <h3 class="h4 mb-0 font-weight-bold text-warning" id="statPending">{{ $pendingCount }}</h3>
        </div>
    </div>
    <div class="col-6 col-md-2">
        <div class="kpi-card hover-success h-100">
            <small class="text-secondary d-block" style="font-size: 12px;">Approved</small>
            <h3 class="h4 mb-0 font-weight-bold text-success" id="statApproved">{{ $approvedCount }}</h3>
        </div>
    </div>
    <div class="col-6 col-md-2">
        <div class="kpi-card hover-primary h-100">
            <small class="text-secondary d-block" style="font-size: 12px;">Rejected</small>
            <h3 class="h4 mb-0 font-weight-bold text-danger" id="statRejected">{{ $rejectedCount }}</h3>
        </div>
    </div>
    <div class="col-6 col-md-2">
        <div class="kpi-card hover-secondary h-100">
            <small class="text-secondary d-block" style="font-size: 12px;">Re-upload Requested</small>
            <h3 class="h4 mb-0 font-weight-bold" style="color: var(--secondary);" id="statReupload">{{ $reuploadCount }}</h3>
        </div>
    </div>
    <div class="col-6 col-md-2">
        <div class="kpi-card hover-primary h-100">
            <small class="text-secondary d-block" style="font-size: 12px;">Expiring Soon</small>
            <h3 class="h4 mb-0 font-weight-bold text-danger" id="statExpiring">{{ $expiringCount }}</h3>
        </div>
    </div>
    <div class="col-6 col-md-2">
        <div class="kpi-card hover-success h-100">
            <small class="text-secondary d-block" style="font-size: 12px;">Today's Uploads</small>
            <h3 class="h4 mb-0 font-weight-bold text-dark" id="statToday">{{ $todaysUploadsCount }}</h3>
        </div>
    </div>
</div>

<!-- Controls: Tabs, Filters, Search -->
<div class="card p-3 mb-4 border shadow-sm" style="border-radius: 12px; background-color: #FFFFFF;">
    <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
        <!-- Partner Type Tabs -->
        <div class="nav nav-pills gap-1">
            <button class="nav-link px-3 py-2 rounded-lg active" id="tabAll" onclick="filterUserType('all')">All Partners</button>
            <button class="nav-link px-3 py-2 rounded-lg text-secondary" id="tabRestaurant" onclick="filterUserType('restaurant')">Restaurants</button>
            <button class="nav-link px-3 py-2 rounded-lg text-secondary" id="tabRider" onclick="filterUserType('delivery_partner')">Delivery Partners</button>
        </div>

        <!-- Search & Filter Controls -->
        <div class="d-flex flex-wrap gap-2 align-items-center">
            <select class="form-select w-auto" id="filterStatus" onchange="fetchDocuments()" style="border-radius: 8px; font-size: 13px;">
                <option value="all">Status: All</option>
                <option value="pending" selected>Pending Review</option>
                <option value="approved">Approved</option>
                <option value="rejected">Rejected</option>
                <option value="reupload_requested">Re-upload Requested</option>
                <option value="resubmitted">Re-submitted</option>
            </select>
            <select class="form-select w-auto" id="filterDocType" onchange="fetchDocuments()" style="border-radius: 8px; font-size: 13px;">
                <option value="">Document Type: All</option>
                <option value="fssai_license">FSSAI License</option>
                <option value="gst_certificate">GST Certificate</option>
                <option value="owner_aadhaar">Aadhaar Card</option>
                <option value="owner_pan">PAN Card</option>
                <option value="driving_license">Driving License</option>
                <option value="vehicle_rc">Vehicle RC</option>
                <option value="vehicle_insurance">Vehicle Insurance</option>
                <option value="bank_passbook">Bank Passbook / Cheque</option>
            </select>
            <input type="text" class="form-control w-auto" id="filterSearch" placeholder="Search name/ID/doc..." onkeyup="debounceSearch()" style="border-radius: 8px; width: 220px; font-size: 13px;">
        </div>
    </div>
</div>

<!-- Documents Table -->
<div class="card shadow-sm border mb-4" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead>
                <tr class="table-light" style="font-size: 13px;">
                    <th class="px-4 py-3 text-secondary font-weight-medium">Preview</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">User / Entity</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Role</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Document Type</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Document #</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium">Uploaded Date</th>
                    <th class="px-3 py-3 text-secondary font-weight-medium text-center">Status</th>
                    <th class="px-4 py-3 text-center text-secondary font-weight-medium">Actions</th>
                </tr>
            </thead>
            <tbody style="font-size: 14px;" id="documentsTableBody">
                <!-- Loaded via AJAX -->
            </tbody>
        </table>
    </div>
    
    <!-- Table Footer / Pagination -->
    <div class="p-3 border-top d-flex justify-content-between align-items-center" style="background-color: var(--surface);" id="paginationContainer">
        <!-- Pagination Controls -->
    </div>
</div>

<!-- Verification & Audit Modal -->
<div class="modal fade" id="verificationModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-xl modal-dialog-centered">
        <div class="modal-content" style="border-radius: 12px; overflow: hidden;">
            <div class="modal-header bg-light d-flex justify-content-between align-items-center py-3">
                <div>
                    <h5 class="modal-title font-weight-bold text-dark" id="modalDocTitle">Document Verification</h5>
                    <small class="text-secondary" id="modalDocSubtitle">User ID & Entity Name</small>
                </div>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body p-0">
                <div class="row g-0">
                    <!-- Left: Interactive Image/PDF Viewer -->
                    <div class="col-lg-7 p-4 border-end bg-dark d-flex align-items-center justify-content-center">
                        <div class="doc-preview-container w-100">
                            <img src="" id="docPreviewImg" class="doc-preview-img d-none" alt="Document Preview">
                            <iframe src="" id="docPreviewPdf" class="w-100 h-100 d-none" style="min-height: 480px; border: none;"></iframe>
                            
                            <!-- Viewer Toolbar (Zoom, Rotate, Download, New Tab) -->
                            <div class="doc-toolbar">
                                <button type="button" onclick="zoomIn()" title="Zoom In"><span class="material-symbols-outlined">zoom_in</span></button>
                                <button type="button" onclick="zoomOut()" title="Zoom Out"><span class="material-symbols-outlined">zoom_out</span></button>
                                <button type="button" onclick="resetZoom()" title="Reset Zoom"><span class="material-symbols-outlined">restart_alt</span></button>
                                <button type="button" onclick="rotateLeft()" title="Rotate Left"><span class="material-symbols-outlined">rotate_left</span></button>
                                <button type="button" onclick="rotateRight()" title="Rotate Right"><span class="material-symbols-outlined">rotate_right</span></button>
                                <a href="" id="btnOpenNewTab" target="_blank" title="Open in New Tab"><span class="material-symbols-outlined">open_in_new</span></a>
                                <a href="" id="btnDownloadDoc" download title="Download Document"><span class="material-symbols-outlined">download</span></a>
                            </div>
                        </div>
                    </div>

                    <!-- Right: Metadata, Admin Actions, and Audit History -->
                    <div class="col-lg-5 p-4 d-flex flex-column justify-content-between" style="max-height: 80vh; overflow-y: auto;">
                        <div>
                            <h6 class="font-weight-bold text-dark border-bottom pb-2 mb-3">Document Information</h6>
                            <div class="row g-2 mb-3" style="font-size: 13px;">
                                <div class="col-6">
                                    <small class="text-secondary d-block">User / Entity Name</small>
                                    <strong class="text-dark" id="modalUserName">Rahul Sharma</strong>
                                </div>
                                <div class="col-6">
                                    <small class="text-secondary d-block">Role</small>
                                    <span class="badge bg-secondary-subtle text-secondary" id="modalUserRole">Customer</span>
                                </div>
                                <div class="col-6 mt-2">
                                    <small class="text-secondary d-block">Document Type</small>
                                    <strong class="text-dark" id="modalDocType">Aadhaar Card</strong>
                                </div>
                                <div class="col-6 mt-2">
                                    <small class="text-secondary d-block">Document Number</small>
                                    <strong class="text-dark" id="modalDocNumber">N/A</strong>
                                </div>
                                <div class="col-6 mt-2">
                                    <small class="text-secondary d-block">Uploaded Date</small>
                                    <span class="text-secondary" id="modalUploadDate">Jul 29, 2026</span>
                                </div>
                                <div class="col-6 mt-2">
                                    <small class="text-secondary d-block">Expiry Date</small>
                                    <span class="text-secondary" id="modalExpiryDate">N/A</span>
                                </div>
                                <div class="col-12 mt-2">
                                    <small class="text-secondary d-block">Verification Status</small>
                                    <span class="badge py-2 px-3 text-uppercase font-weight-bold" id="modalStatusBadge">PENDING</span>
                                </div>
                            </div>

                            <!-- Admin Verification Action Form -->
                            <div class="card p-3 mb-4 bg-light border" style="border-radius: 8px;">
                                <h6 class="font-weight-bold text-dark mb-2" style="font-size: 13px;">Verification Action</h6>
                                <input type="hidden" id="activeDocId">
                                
                                <div class="mb-2">
                                    <label class="form-label text-secondary mb-1" style="font-size: 12px;">Remarks / Rejection Reason</label>
                                    <textarea class="form-control" id="actionRemarks" rows="2" placeholder="Enter remarks or reason..." style="font-size: 13px; border-radius: 6px;"></textarea>
                                </div>

                                <div class="d-flex gap-2 mt-3">
                                    <button type="button" class="btn btn-success btn-sm flex-grow-1 font-weight-bold" onclick="submitDecision('approve')">
                                        <span class="material-symbols-outlined" style="font-size: 16px;">check_circle</span> Approve
                                    </button>
                                    <button type="button" class="btn btn-danger btn-sm flex-grow-1 font-weight-bold" onclick="submitDecision('reject')">
                                        <span class="material-symbols-outlined" style="font-size: 16px;">cancel</span> Reject
                                    </button>
                                    <button type="button" class="btn btn-warning btn-sm flex-grow-1 font-weight-bold text-dark" onclick="submitDecision('reupload')">
                                        <span class="material-symbols-outlined" style="font-size: 16px;">file_upload</span> Re-upload
                                    </button>
                                </div>
                            </div>

                            <!-- Version & Audit History -->
                            <div>
                                <h6 class="font-weight-bold text-dark border-bottom pb-2 mb-3">Upload & Action Audit History</h6>
                                <div class="history-timeline" id="auditHistoryContainer">
                                    <!-- Populated via JS -->
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    let currentUserType = 'all';
    let currentZoom = 1.0;
    let currentRotation = 0;
    let searchTimeout = null;

    document.addEventListener('DOMContentLoaded', function() {
        fetchDocuments();
    });

    function filterUserType(type) {
        currentUserType = type;
        document.querySelectorAll('.nav-pills .nav-link').forEach(btn => btn.classList.remove('active', 'bg-danger', 'text-white'));
        document.querySelectorAll('.nav-pills .nav-link').forEach(btn => btn.classList.add('text-secondary'));

        if (type === 'all') {
            document.getElementById('tabAll').classList.add('active');
        } else if (type === 'restaurant') {
            document.getElementById('tabRestaurant').classList.add('active');
        } else {
            document.getElementById('tabRider').classList.add('active');
        }
        fetchDocuments();
    }

    function debounceSearch() {
        clearTimeout(searchTimeout);
        searchTimeout = setTimeout(fetchDocuments, 400);
    }

    function fetchDocuments(page = 1) {
        const status = document.getElementById('filterStatus').value;
        const docType = document.getElementById('filterDocType').value;
        const search = document.getElementById('filterSearch').value;

        let url = `/api/admin/documents?page=${page}&user_type=${currentUserType}&status=${status}&document_type=${docType}&search=${search}`;

        fetch(url)
            .then(res => res.json())
            .then(res => {
                if (res.status === 'success') {
                    renderDocumentsTable(res.data.data);
                    renderPagination(res.data);
                    updateStats();
                }
            })
            .catch(err => console.error(err));
    }

    function updateStats() {
        fetch('/api/admin/documents/stats')
            .then(res => res.json())
            .then(res => {
                if (res.status === 'success') {
                    const data = res.data;
                    document.getElementById('statPending').textContent = data.pending;
                    document.getElementById('statApproved').textContent = data.approved;
                    document.getElementById('statRejected').textContent = data.rejected;
                    document.getElementById('statReupload').textContent = data.reupload_requested;
                    document.getElementById('statExpiring').textContent = data.expiring;
                    document.getElementById('statToday').textContent = data.todays_uploads;
                }
            });
    }

    function renderDocumentsTable(docs) {
        const tbody = document.getElementById('documentsTableBody');
        tbody.innerHTML = '';

        if (!docs || docs.length === 0) {
            tbody.innerHTML = `<tr><td colspan="8" class="text-center py-4 text-secondary">No documents found matching your criteria.</td></tr>`;
            return;
        }

        docs.forEach(doc => {
            const entity = doc.documentable || {};
            const entityName = entity.name || entity.owner_name || 'N/A';
            const roleName = doc.documentable_type.includes('Restaurant') ? 'Restaurant Partner' : 'Delivery Partner';
            
            let statusBadge = 'bg-warning-subtle text-warning';
            if (doc.status === 'approved') statusBadge = 'bg-success-subtle text-success';
            if (doc.status === 'rejected') statusBadge = 'bg-danger-subtle text-danger';
            if (doc.status === 'reupload_requested') statusBadge = 'bg-secondary-subtle text-secondary';
            if (doc.status === 'resubmitted') statusBadge = 'bg-info-subtle text-info';

            const tr = document.createElement('tr');
            tr.innerHTML = `
                <td class="px-4 py-3">
                    <div class="rounded bg-light border d-flex align-items-center justify-content-center overflow-hidden" style="width: 44px; height: 44px; cursor: pointer;" onclick="openVerificationModal(${doc.id})">
                        ${doc.file_path.toLowerCase().endsWith('.pdf') 
                            ? '<span class="material-symbols-outlined text-danger">picture_as_pdf</span>'
                            : `<img src="${doc.file_path}" style="width: 100%; height: 100%; object-fit: cover;">`
                        }
                    </div>
                </td>
                <td class="px-3 py-3">
                    <div class="font-weight-bold text-dark">${entityName}</div>
                    <small class="text-secondary">ID: #${doc.documentable_id}</small>
                </td>
                <td class="px-3 py-3">
                    <span class="badge ${doc.documentable_type.includes('Restaurant') ? 'bg-danger-subtle text-danger' : 'bg-primary-subtle text-primary'}">${roleName}</span>
                </td>
                <td class="px-3 py-3 font-weight-medium text-dark text-capitalize">${doc.document_type.replace(/_/g, ' ')}</td>
                <td class="px-3 py-3 text-secondary font-weight-mono">${doc.document_number || 'N/A'}</td>
                <td class="px-3 py-3 text-secondary">${new Date(doc.created_at).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' })}</td>
                <td class="px-3 py-3 text-center">
                    <span class="badge py-2 px-3 ${statusBadge} text-uppercase font-weight-bold">${doc.status.replace(/_/g, ' ')}</span>
                </td>
                <td class="px-4 py-3 text-center">
                    <div class="d-flex justify-content-center gap-1">
                        <button class="btn btn-light btn-sm text-secondary border d-flex align-items-center justify-content-center" onclick="openVerificationModal(${doc.id})" title="Verify / Inspect">
                            <span class="material-symbols-outlined" style="font-size: 18px;">visibility</span>
                        </button>
                        <a href="${doc.file_path}" download class="btn btn-light btn-sm text-secondary border d-flex align-items-center justify-content-center" title="Download">
                            <span class="material-symbols-outlined" style="font-size: 18px;">download</span>
                        </a>
                    </div>
                </td>
            `;
            tbody.appendChild(tr);
        });
    }

    function renderPagination(meta) {
        const container = document.getElementById('paginationContainer');
        container.innerHTML = `
            <p class="mb-0 text-secondary" style="font-size: 14px;">
                Showing <span class="font-weight-bold text-dark">${meta.from || 0}</span> to <span class="font-weight-bold text-dark">${meta.to || 0}</span> of <span class="font-weight-bold text-dark">${meta.total}</span> documents
            </p>
            <div class="btn-group btn-group-sm">
                <button class="btn btn-outline-secondary" ${meta.current_page === 1 ? 'disabled' : ''} onclick="fetchDocuments(${meta.current_page - 1})">Previous</button>
                <button class="btn btn-outline-secondary" ${meta.current_page === meta.last_page ? 'disabled' : ''} onclick="fetchDocuments(${meta.current_page + 1})">Next</button>
            </div>
        `;
    }

    function openVerificationModal(id) {
        fetch(`/api/admin/documents/${id}`)
            .then(res => res.json())
            .then(res => {
                if (res.status === 'success') {
                    const doc = res.data;
                    const entity = doc.documentable || {};

                    document.getElementById('activeDocId').value = doc.id;
                    document.getElementById('modalDocTitle').textContent = `Verify ${doc.document_type.replace(/_/g, ' ').toUpperCase()}`;
                    document.getElementById('modalDocSubtitle').textContent = `User: ${entity.name || entity.owner_name || 'N/A'} (ID: #${doc.documentable_id})`;

                    document.getElementById('modalUserName').textContent = entity.name || entity.owner_name || 'N/A';
                    document.getElementById('modalUserRole').textContent = doc.documentable_type.includes('Restaurant') ? 'Restaurant Partner' : 'Delivery Partner';
                    document.getElementById('modalDocType').textContent = doc.document_type.replace(/_/g, ' ').toUpperCase();
                    document.getElementById('modalDocNumber').textContent = doc.document_number || 'N/A';
                    document.getElementById('modalUploadDate').textContent = new Date(doc.created_at).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' });
                    document.getElementById('modalExpiryDate').textContent = doc.expiry_date ? new Date(doc.expiry_date).toLocaleDateString('en-US', { month: 'short', day: 'numeric', year: 'numeric' }) : 'N/A';
                    
                    const badge = document.getElementById('modalStatusBadge');
                    badge.textContent = doc.status.replace(/_/g, ' ').toUpperCase();
                    badge.className = `badge py-2 px-3 text-uppercase font-weight-bold ${doc.status === 'approved' ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger'}`;

                    // Set preview file
                    const isPdf = doc.file_path.toLowerCase().endsWith('.pdf');
                    const img = document.getElementById('docPreviewImg');
                    const pdf = document.getElementById('docPreviewPdf');

                    if (isPdf) {
                        img.classList.add('d-none');
                        pdf.src = doc.file_path;
                        pdf.classList.remove('d-none');
                    } else {
                        pdf.classList.add('d-none');
                        img.src = doc.file_path;
                        img.classList.remove('d-none');
                    }

                    document.getElementById('btnOpenNewTab').href = doc.file_path;
                    document.getElementById('btnDownloadDoc').href = doc.file_path;

                    // Audit history timeline
                    renderAuditHistory(doc.histories);

                    resetZoom();

                    const modal = new bootstrap.Modal(document.getElementById('verificationModal'));
                    modal.show();
                }
            });
    }

    function renderAuditHistory(histories) {
        const container = document.getElementById('auditHistoryContainer');
        container.innerHTML = '';

        if (!histories || histories.length === 0) {
            container.innerHTML = '<small class="text-muted">No prior upload history recorded.</small>';
            return;
        }

        histories.forEach(h => {
            const div = document.createElement('div');
            div.className = 'history-item';
            div.innerHTML = `
                <div class="d-flex justify-content-between align-items-start" style="font-size: 12px;">
                    <strong class="text-dark text-capitalize">${h.action.replace(/_/g, ' ')}</strong>
                    <span class="text-muted">${new Date(h.created_at).toLocaleString()}</span>
                </div>
                <p class="mb-0 text-secondary" style="font-size: 12px;">${h.remarks || 'No remarks.'}</p>
                <small class="text-muted" style="font-size: 11px;">By: ${h.action_by_type || 'User'}</small>
            `;
            container.appendChild(div);
        });
    }

    function submitDecision(action) {
        const id = document.getElementById('activeDocId').value;
        const remarks = document.getElementById('actionRemarks').value;

        if ((action === 'reject' || action === 'reupload') && !remarks.trim()) {
            alert('Please enter a reason or remark for rejection / re-upload request.');
            return;
        }

        let endpoint = `/api/admin/documents/${id}/approve`;
        let payload = { remarks: remarks };

        if (action === 'reject') {
            endpoint = `/api/admin/documents/${id}/reject`;
            payload = { reason: remarks };
        } else if (action === 'reupload') {
            endpoint = `/api/admin/documents/${id}/request-reupload`;
            payload = { remarks: remarks };
        }

        fetch(endpoint, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify(payload)
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                alert(`Document ${action} action completed successfully!`);
                bootstrap.Modal.getInstance(document.getElementById('verificationModal')).hide();
                fetchDocuments();
            } else {
                alert('Action failed: ' + res.message);
            }
        });
    }

    // Zoom & Rotate controls
    function zoomIn() {
        currentZoom += 0.2;
        applyTransform();
    }
    function zoomOut() {
        if (currentZoom > 0.4) currentZoom -= 0.2;
        applyTransform();
    }
    function resetZoom() {
        currentZoom = 1.0;
        currentRotation = 0;
        applyTransform();
    }
    function rotateLeft() {
        currentRotation -= 90;
        applyTransform();
    }
    function rotateRight() {
        currentRotation += 90;
        applyTransform();
    }
    function applyTransform() {
        const img = document.getElementById('docPreviewImg');
        img.style.transform = `scale(${currentZoom}) rotate(${currentRotation}deg)`;
    }
</script>
@endsection
