@extends('layouts.admin')

@section('title', 'FoodDash Admin - Push Notifications')

@section('content')
<!-- Page Header -->
<div class="mb-4">
    <h2 class="h4 mb-1">Push Notifications Broadcast</h2>
    <p class="text-secondary mb-0">Create and manage targeted push notifications for all users.</p>
</div>

<!-- Tabs -->
<div class="d-flex border-bottom mb-4">
    <button class="btn border-0 py-2.5 px-4 font-weight-bold text-danger border-bottom border-2 border-danger notif-tab-btn" id="tab-send" onclick="switchNotifTab('send')">Send New</button>
    <button class="btn border-0 py-2.5 px-4 font-weight-bold text-secondary notif-tab-btn" id="tab-history" onclick="switchNotifTab('history')">History</button>
</div>

<!-- SEND NEW TAB -->
<div id="view-send" class="notif-panel">
    <div class="row g-4">
        <!-- Form Column -->
        <div class="col-12 col-lg-8">
            <form id="notificationForm" onsubmit="dispatchNotification(event)">
                <div class="card p-4 shadow-sm border mb-4" style="border-radius: 12px; background-color: #FFFFFF;">
                    <h5 class="font-weight-bold mb-4 pb-2 border-bottom text-dark">Compose Message</h5>
                    <div class="mb-3">
                        <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Notification Title</label>
                        <input type="text" class="form-control" id="notifTitle" required placeholder="e.g. Flash Sale Alert!" onkeyup="updateLivePreview()" style="border-radius: 8px; height: 48px;">
                    </div>
                    <div class="mb-3">
                        <div class="d-flex justify-content-between mb-2">
                            <label class="form-label font-weight-bold text-secondary mb-0" style="font-size: 13px;">Message Body</label>
                            <span class="font-caption text-secondary" style="font-size: 11px;"><span id="charCount">0</span>/150</span>
                        </div>
                        <textarea class="form-control" id="notifMessage" required rows="3" maxlength="150" placeholder="Tap to see today's special offers..." onkeyup="updateLivePreview()" style="border-radius: 8px;"></textarea>
                    </div>
                    <div class="mb-3">
                        <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Media Attachment (Optional)</label>
                        <div class="border-2 border-dashed p-4 rounded text-center cursor-pointer position-relative hover-bg-light" style="border-radius: 8px; border-color: var(--border);">
                            <span class="material-symbols-outlined text-muted" style="font-size: 32px;">image</span>
                            <p class="mb-1 text-dark font-weight-bold" style="font-size: 13px;">Click to upload an image</p>
                            <p class="font-caption text-secondary mb-0" style="font-size: 11px;">Recommended size: 1024x512px (JPG, PNG)</p>
                            <input type="file" class="opacity-0 position-absolute top-0 start-0 w-100 h-100 cursor-pointer" id="notifImageFile" onchange="previewNotifImage()">
                        </div>
                    </div>
                </div>

                <div class="card p-4 shadow-sm border mb-4" style="border-radius: 12px; background-color: #FFFFFF;">
                    <h5 class="font-weight-bold mb-4 pb-2 border-bottom text-dark">Targeting & Scheduling</h5>
                    <div class="mb-3">
                        <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Target Audience</label>
                        <select class="form-select" id="notifAudience" required onchange="toggleFilterInput()" style="border-radius: 8px; height: 48px;">
                            <option value="all_customers">All Users</option>
                            <option value="all_restaurants">Restaurants Only</option>
                            <option value="all_delivery_partners">Delivery Partners</option>
                            <option value="specific_city">Specific City...</option>
                        </select>
                    </div>
                    <div class="mb-3" id="filterInputCol" style="display: none;">
                        <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Target City</label>
                        <input type="text" class="form-control" id="notifFilter" placeholder="e.g. Mumbai" style="border-radius: 8px; height: 48px;">
                    </div>
                    <div class="flex items-center justify-between p-3 border rounded mb-3 bg-light" style="border-radius: 8px;">
                        <div>
                            <p class="mb-0 font-weight-bold text-dark" style="font-size: 13px;">Schedule for later</p>
                            <small class="text-secondary" style="font-size: 11px;">Send this notification at a specific time</small>
                        </div>
                        <div class="form-check form-switch">
                            <input class="form-check-input" type="checkbox" id="scheduleToggle" onchange="toggleScheduleDate()">
                        </div>
                    </div>
                    <div class="mb-3" id="scheduleDateCol" style="display: none;">
                        <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Schedule Time</label>
                        <input type="datetime-local" class="form-control" id="scheduledTime" style="border-radius: 8px; height: 48px;">
                    </div>
                </div>

                <div class="card p-3 border text-center mb-4" style="border-radius: 12px; background-color: #FFFFFF;">
                    <p class="text-secondary mb-2" style="font-size: 12px;">Estimated reach: <strong class="text-dark">45,210 Users</strong></p>
                    <button type="submit" class="btn btn-danger w-100 py-2.5 font-weight-bold" id="sendBtn" style="background-color: var(--primary); border-radius: 8px; height: 48px;">Send Broadcast</button>
                </div>
            </form>
        </div>

        <!-- Phone Preview Column -->
        <div class="col-12 col-lg-4">
            <div class="sticky-top" style="top: 20px;">
                <h5 class="font-weight-bold mb-3 text-center text-dark">Live Preview</h5>
                <!-- phone-frame -->
                <div class="mx-auto" style="width: 260px; height: 500px; border: 8px solid #1C1C1C; border-radius: 36px; overflow: hidden; background: url('https://lh3.googleusercontent.com/aida-public/AB6AXuCrxhK9RwAmWnmEYPPezFW_vL1j1h-AoT3ZZ75JEXdZ59friq1AYNtvbZt93vMNT0ZDfwkRFOTSABRGwb4dIDSXVHO5fP2Gyt_l0fQdNLB9drRNtcaOWPewvlWMgZ236qwmvt3y8UtukDWZK2UgTEekED1m10atk0De3h5sW1VCLc5kFGMJ61KmRDzIRwo_HnoWRde2Zs98OXL9n9aTbN6MiOUFXu0l-fPkgSY7wJ4e18zInhAn-yCHqg') no-repeat center; background-size: cover; position: relative;">
                    <div style="position: absolute; top: 0; left: 50%; transform: translateX(-50%); width: 100px; height: 18px; background-color: #1C1C1C; border-bottom-left-radius: 8px; border-bottom-right-radius: 8px; z-index: 10;"></div>
                    <!-- Status Bar -->
                    <div class="d-flex justify-content-between items-center px-3 pt-1 text-white" style="font-size: 8px; opacity: 0.8; height: 15px;">
                        <span>9:41</span>
                        <div class="d-flex gap-1">
                            <span class="material-symbols-outlined" style="font-size: 8px;">signal_cellular_4_bar</span>
                            <span class="material-symbols-outlined" style="font-size: 8px;">wifi</span>
                            <span class="material-symbols-outlined" style="font-size: 8px;">battery_full</span>
                        </div>
                    </div>
                    <!-- Notification Bubble -->
                    <div class="mt-4 px-2">
                        <div class="bg-white rounded-lg p-2.5 shadow-lg border" style="border-radius: 12px; background-color: rgba(255,255,255,0.95); backdrop-filter: blur(4px);">
                            <div class="d-flex align-items-center gap-1.5 mb-1">
                                <div class="w-4 h-4 bg-danger rounded-sm flex align-items-center justify-content-center text-white" style="background-color: var(--primary); justify-content: center; align-items: center; display: flex;">
                                    <span class="material-symbols-outlined" style="font-size: 10px;">fastfood</span>
                                </div>
                                <span class="text-dark font-weight-bold" style="font-size: 10px;">FoodDash</span>
                                <span class="text-muted ml-auto" style="font-size: 8px; margin-left: auto;">now</span>
                            </div>
                            <h6 class="font-weight-bold text-dark mb-0.5" id="previewTitle" style="font-size: 11px;">Flash Sale Alert!</h6>
                            <p class="text-secondary mb-0" id="previewMessage" style="font-size: 10px; line-height: 1.2;">Tap to see today's special offers and get 50% off your next order.</p>
                            <img id="previewImage" src="" class="rounded border w-100 mt-1 d-none" style="height: 80px; object-fit: cover;">
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- HISTORY TAB -->
<div id="view-history" class="notif-panel d-none">
    <div class="card shadow-sm border p-3 mb-3 d-flex flex-row gap-3 align-items-center" style="border-radius: 12px; background-color: #FFFFFF;">
        <div class="flex-grow-1">
            <input type="text" class="form-control" id="historySearch" placeholder="Search title or message..." onkeyup="loadHistory()" style="border-radius: 8px;">
        </div>
        <div style="width: 180px;">
            <select class="form-select" id="historyStatusFilter" onchange="loadHistory()" style="border-radius: 8px;">
                <option value="">All Statuses</option>
                <option value="sent">Sent</option>
                <option value="scheduled">Scheduled</option>
                <option value="failed">Failed</option>
            </select>
        </div>
    </div>

    <div class="card shadow-sm border" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead>
                    <tr class="table-light" style="font-size: 13px;">
                        <th class="px-4 py-3 text-secondary font-weight-medium">Broadcast Details</th>
                        <th class="px-3 py-3 text-secondary font-weight-medium text-center">Audience</th>
                        <th class="px-3 py-3 text-secondary font-weight-medium text-end">Recipients</th>
                        <th class="px-3 py-3 text-secondary font-weight-medium text-center">Status</th>
                        <th class="px-3 py-3 text-secondary font-weight-medium">Date Created</th>
                        <th class="px-4 py-3 text-center text-secondary font-weight-medium">Actions</th>
                    </tr>
                </thead>
                <tbody id="historyTableBody" style="font-size: 14px;">
                    <!-- Dynamically loaded -->
                </tbody>
            </table>
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    function switchNotifTab(tab) {
        document.querySelectorAll('.notif-tab-btn').forEach(btn => {
            btn.className = 'btn border-0 py-2.5 px-4 font-weight-bold text-secondary notif-tab-btn';
            btn.style.borderBottom = '';
        });
        const activeBtn = document.getElementById('tab-' + tab);
        activeBtn.className = 'btn border-0 py-2.5 px-4 font-weight-bold text-danger border-bottom border-2 border-danger notif-tab-btn';

        document.querySelectorAll('.notif-panel').forEach(p => p.classList.add('d-none'));
        document.getElementById('view-' + tab).classList.remove('d-none');
    }

    function updateLivePreview() {
        const title = document.getElementById('notifTitle').value;
        const msg = document.getElementById('notifMessage').value;
        
        document.getElementById('previewTitle').textContent = title || 'Flash Sale Alert!';
        document.getElementById('previewMessage').textContent = msg || 'Tap to see today\'s special offers and get 50% off your next order.';
        document.getElementById('charCount').textContent = msg.length;
    }

    function previewNotifImage() {
        const file = document.getElementById('notifImageFile').files[0];
        const preview = document.getElementById('previewImage');
        if (file) {
            const reader = new FileReader();
            reader.onload = function(e) {
                preview.src = e.target.result;
                preview.classList.remove('d-none');
            };
            reader.readAsDataURL(file);
        } else {
            preview.classList.add('d-none');
        }
    }

    let cachedUsers = [];

    function toggleFilterInput(presetFilter = '') {
        const aud = document.getElementById('notifAudience').value;
        const col = document.getElementById('filterInputCol');
        
        if (aud === 'specific_city') {
            col.innerHTML = `
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Target City</label>
                <input type="text" class="form-control" id="notifFilter" placeholder="e.g. Mumbai" value="${presetFilter}" required style="border-radius: 8px; height: 48px;">
            `;
            col.style.display = 'block';
        } else if (aud === 'specific_users') {
            col.innerHTML = `
                <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Select Target Users (Hold Ctrl to select multiple)</label>
                <select class="form-select" id="notifFilter" multiple required style="border-radius: 8px; height: 120px;">
                    <option value="">Loading users...</option>
                </select>
            `;
            col.style.display = 'block';
            if (cachedUsers.length > 0) {
                renderUserSelect(presetFilter);
            } else {
                fetch('/api/cms/lookup/users')
                    .then(res => res.json())
                    .then(data => {
                        cachedUsers = data;
                        renderUserSelect(presetFilter);
                    });
            }
        } else {
            col.style.display = 'none';
            col.innerHTML = '';
        }
    }

    function renderUserSelect(presetFilter) {
        const select = document.getElementById('notifFilter');
        if (!select) return;
        select.innerHTML = '';
        const presets = presetFilter ? String(presetFilter).split(',') : [];
        cachedUsers.forEach(u => {
            const selected = presets.includes(String(u.id)) ? 'selected' : '';
            select.innerHTML += `<option value="${u.id}" ${selected}>${u.name} (${u.email})</option>`;
        });
    }

    function toggleScheduleDate() {
        const checked = document.getElementById('scheduleToggle').checked;
        const col = document.getElementById('scheduleDateCol');
        const btn = document.getElementById('sendBtn');

        if (checked) {
            col.style.display = 'block';
            document.getElementById('scheduledTime').required = true;
            btn.textContent = 'Schedule Broadcast';
        } else {
            col.style.display = 'none';
            document.getElementById('scheduledTime').required = false;
            btn.textContent = 'Send Broadcast';
        }
    }

    function dispatchNotification(event) {
        event.preventDefault();
        const isScheduled = document.getElementById('scheduleToggle').checked;
        const aud = document.getElementById('notifAudience').value;
        const formData = new FormData();
        formData.append('title', document.getElementById('notifTitle').value);
        formData.append('message', document.getElementById('notifMessage').value);
        formData.append('target_audience', aud);
        
        if (aud === 'specific_users') {
            const select = document.getElementById('notifFilter');
            const selectedVals = Array.from(select.selectedOptions).map(o => o.value);
            formData.append('target_filter', selectedVals.join(','));
        } else if (aud === 'specific_city') {
            formData.append('target_filter', document.getElementById('notifFilter').value);
        }

        const file = document.getElementById('notifImageFile').files[0];
        if (file) {
            formData.append('image', file);
        }

        let url = '/api/notifications/send';
        if (isScheduled) {
            url = '/api/notifications/schedule';
            formData.append('scheduled_at', document.getElementById('scheduledTime').value);
        }

        fetch(url, {
            method: 'POST',
            body: formData
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                alert(isScheduled ? 'Broadcast scheduled successfully!' : 'Push notification broadcast sent successfully!');
                document.getElementById('notificationForm').reset();
                updateLivePreview();
                document.getElementById('previewImage').classList.add('d-none');
                toggleScheduleDate();
                toggleFilterInput();
                loadHistory();
                switchNotifTab('history');
            }
        });
    }

    function loadHistory() {
        const search = document.getElementById('historySearch').value;
        const status = document.getElementById('historyStatusFilter').value;
        
        fetch(`/api/notifications/history?search=${encodeURIComponent(search)}&status=${status}`)
            .then(res => res.json())
            .then(res => {
                if (res.status === 'success') {
                    renderHistory(res.data.data);
                }
            });
    }

    function renderHistory(items) {
        const tbody = document.getElementById('historyTableBody');
        tbody.innerHTML = '';

        if (items.length === 0) {
            tbody.innerHTML = `
                <tr>
                    <td colspan="6" class="text-center py-4 text-secondary">No push alerts broadcasted yet.</td>
                </tr>
            `;
            return;
        }

        items.forEach(item => {
            const statusClass = item.status === 'sent' 
                ? 'bg-success-subtle text-success' 
                : (item.status === 'scheduled' ? 'bg-warning-subtle text-warning' : 'bg-danger-subtle text-danger');

            const actions = item.status === 'scheduled'
                ? `<button class="btn btn-outline-danger btn-sm px-3" onclick="cancelScheduled(${item.id})">Cancel</button>`
                : `<button class="btn btn-outline-secondary btn-sm px-3" onclick="duplicateBroadcast(${JSON.stringify(item).replace(/"/g, '&quot;')})">Duplicate</button>`;

            tbody.innerHTML += `
                <tr>
                    <td class="px-4 py-3">
                        <strong class="text-dark d-block">${item.title}</strong>
                        <span class="text-secondary" style="font-size:12px;">${item.message}</span>
                    </td>
                    <td class="px-3 py-3 text-center text-uppercase font-weight-bold" style="font-size:11px;">
                        ${item.target_audience.replace(/_/g, ' ')}
                    </td>
                    <td class="px-3 py-3 text-end font-weight-bold">${item.sent_count} recipients</td>
                    <td class="px-3 py-3 text-center">
                        <span class="badge ${statusClass} py-2 px-3 rounded-pill font-weight-bold">${item.status}</span>
                    </td>
                    <td class="px-3 py-3 text-secondary" style="font-size:13px;">
                        ${item.scheduled_at ? new Date(item.scheduled_at).toLocaleString() : new Date(item.created_at).toLocaleString()}
                    </td>
                    <td class="px-4 py-3 text-center">
                        ${actions}
                    </td>
                </tr>
            `;
        });
    }

    function cancelScheduled(id) {
        if (!confirm('Are you sure you want to cancel this scheduled notification?')) return;
        fetch(`/api/notifications/${id}`, {
            method: 'DELETE'
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                loadHistory();
            }
        });
    }

    function duplicateBroadcast(item) {
        document.getElementById('notifTitle').value = item.title;
        document.getElementById('notifMessage').value = item.message;
        document.getElementById('notifAudience').value = item.target_audience;
        toggleFilterInput(item.target_filter || '');
        updateLivePreview();
        switchNotifTab('send');
    }

    loadHistory();
</script>
@endsection
