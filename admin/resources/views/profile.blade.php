@extends('layouts.admin')

@section('title', 'FoodDash Admin - Profile Settings')

@section('extra-css')
<!-- TailwindCSS exclusively for the profile page contents -->
<script src="https://cdn.tailwindcss.com?plugins=forms,container-queries"></script>
<style>
    .glass-card {
        background: rgba(255, 255, 255, 0.8);
        backdrop-filter: blur(12px);
        border: 1px solid rgba(229, 229, 229, 0.5);
    }
    .dark .glass-card {
        background: rgba(30, 30, 30, 0.8);
        border: 1px solid rgba(255, 255, 255, 0.1);
    }
    .floating-label-input:focus-within label,
    .floating-label-input input:not(:placeholder-shown) + label {
        transform: translateY(-1.5rem) scale(0.85);
        color: #b7122a;
    }
    .custom-toggle:checked + .toggle-dot {
        transform: translateX(100%);
        background-color: #ffffff;
    }
    .custom-toggle:checked + .toggle-bg {
        background-color: #b7122a;
    }
</style>
@endsection

@section('content')
<!-- Custom Toast Container for notifications -->
<div class="position-fixed bottom-0 end-0 p-3" style="z-index: 1050;">
    <div id="profileToast" class="toast align-items-center text-white border-0" role="alert" aria-live="assertive" aria-atomic="true">
        <div class="d-flex">
            <div class="toast-body" id="profileToastBody"></div>
            <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast" aria-label="Close"></button>
        </div>
    </div>
</div>

<div class="max-w-6xl mx-auto space-y-6">
    <!-- Header Section -->
    <div class="flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
            <h2 class="text-2xl font-bold tracking-tight text-gray-900 dark:text-white">Profile Settings</h2>
            <p class="text-sm text-gray-500">Manage your account information and security preferences.</p>
        </div>
        <div class="flex gap-3">
            <button onclick="discardChanges()" class="px-6 py-2 border border-red-700 text-red-700 rounded-lg text-sm font-semibold hover:bg-red-50 transition-colors active:scale-95">Discard</button>
            <button id="saveChangesBtn" onclick="saveProfile()" class="px-6 py-2 bg-red-700 hover:bg-red-800 text-white rounded-lg text-sm font-semibold shadow-md transition-all active:scale-95 flex items-center gap-2">
                <span id="saveSpinner" class="spinner-border spinner-border-sm d-none" role="status" aria-hidden="true"></span>
                Save Changes
            </button>
        </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <!-- Left Column (Personal & Contact Info) -->
        <div class="lg:col-span-2 space-y-6">
            <!-- Section 1: Personal Info -->
            <section class="glass-card rounded-xl p-6 shadow-sm bg-white dark:bg-zinc-900 border border-gray-200 dark:border-zinc-800">
                <h3 class="text-lg font-bold mb-6 flex items-center gap-2 text-gray-900 dark:text-white">
                    <span class="material-symbols-outlined text-red-700">person</span>
                    Personal Information
                </h3>
                <div class="flex flex-col md:flex-row gap-8">
                    <!-- Photo Upload Container -->
                    <div class="flex flex-col items-center gap-4">
                        <div class="relative group cursor-pointer" onclick="document.getElementById('photoInput').click()">
                            <div class="w-32 h-32 rounded-full overflow-hidden border-4 border-gray-100 shadow-inner bg-gray-50 flex items-center justify-center">
                                <img id="avatarPreview" class="w-full h-full object-cover" src="{{ $authenticated_admin->avatar ?? 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150' }}" onerror="this.src='https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150'"/>
                            </div>
                            <div class="absolute inset-0 bg-black/40 rounded-full flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity">
                                <span class="material-symbols-outlined text-white text-3xl">photo_camera</span>
                            </div>
                            <button type="button" class="absolute -bottom-2 -right-2 bg-red-700 text-white p-2 rounded-full shadow-lg border-2 border-white hover:scale-110 transition-transform">
                                <span class="material-symbols-outlined text-sm">edit</span>
                            </button>
                        </div>
                        <input type="file" id="photoInput" class="hidden" accept="image/*" onchange="previewAndUploadPhoto(event)"/>
                        <button onclick="document.getElementById('photoInput').click()" class="text-red-700 text-xs font-bold hover:underline">Change Photo</button>
                    </div>

                    <!-- Personal Fields -->
                    <div class="flex-1 grid grid-cols-1 md:grid-cols-2 gap-y-6 gap-x-4">
                        <div class="relative floating-label-input">
                            <input class="block w-full px-4 py-3 text-sm bg-transparent border-gray-300 border rounded-lg focus:ring-1 focus:ring-red-700 focus:border-red-700 outline-none transition-all" id="fullname" placeholder=" " type="text" value="{{ $authenticated_admin->name ?? '' }}"/>
                            <label class="absolute left-4 top-3.5 text-gray-400 transition-all pointer-events-none bg-white px-1 text-xs" for="fullname">Full Name</label>
                        </div>
                        <div class="relative floating-label-input">
                            <input class="block w-full px-4 py-3 text-sm bg-transparent border-gray-300 border rounded-lg focus:ring-1 focus:ring-red-700 focus:border-red-700 outline-none transition-all" id="username" placeholder=" " type="text" value="{{ $authenticated_admin->username ?? '' }}"/>
                            <label class="absolute left-4 top-3.5 text-gray-400 transition-all pointer-events-none bg-white px-1 text-xs" for="username">Username</label>
                        </div>
                        <div class="relative floating-label-input">
                            <input class="block w-full px-4 py-3 text-sm bg-transparent border-gray-300 border rounded-lg focus:ring-1 focus:ring-red-700 focus:border-red-700 outline-none transition-all" id="email" placeholder=" " type="email" value="{{ $authenticated_admin->email ?? '' }}"/>
                            <label class="absolute left-4 top-3.5 text-gray-400 transition-all pointer-events-none bg-white px-1 text-xs" for="email">Email Address</label>
                        </div>
                        <div class="relative floating-label-input">
                            <input class="block w-full px-4 py-3 text-sm bg-transparent border-gray-300 border rounded-lg focus:ring-1 focus:ring-red-700 focus:border-red-700 outline-none transition-all" id="mobile" placeholder=" " type="tel" value="{{ $authenticated_admin->phone ?? '' }}"/>
                            <label class="absolute left-4 top-3.5 text-gray-400 transition-all pointer-events-none bg-white px-1 text-xs" for="mobile">Mobile Number</label>
                        </div>
                        <div class="relative">
                            <label class="block text-[11px] text-gray-400 mb-1 ml-1">Gender</label>
                            <select id="gender" class="block w-full px-4 py-2.5 text-sm bg-transparent border-gray-300 border rounded-lg focus:ring-1 focus:ring-red-700 focus:border-red-700 outline-none">
                                <option value="Male" {{ ($authenticated_admin->gender ?? '') === 'Male' ? 'selected' : '' }}>Male</option>
                                <option value="Female" {{ ($authenticated_admin->gender ?? '') === 'Female' ? 'selected' : '' }}>Female</option>
                                <option value="Other" {{ ($authenticated_admin->gender ?? '') === 'Other' ? 'selected' : '' }}>Other</option>
                                <option value="Prefer not to say" {{ ($authenticated_admin->gender ?? '') === 'Prefer not to say' ? 'selected' : '' }}>Prefer not to say</option>
                            </select>
                        </div>
                        <div class="relative">
                            <label class="block text-[11px] text-gray-400 mb-1 ml-1">Date of Birth</label>
                            <input id="dob" class="block w-full px-4 py-2.5 text-sm bg-transparent border-gray-300 border rounded-lg focus:ring-1 focus:ring-red-700 focus:border-red-700 outline-none transition-all" type="date" value="{{ $authenticated_admin->dob ?? '' }}"/>
                        </div>
                    </div>
                </div>
            </section>

            <!-- Section 2: Contact Info -->
            <section class="glass-card rounded-xl p-6 shadow-sm bg-white dark:bg-zinc-900 border border-gray-200 dark:border-zinc-800">
                <h3 class="text-lg font-bold mb-6 flex items-center gap-2 text-gray-900 dark:text-white">
                    <span class="material-symbols-outlined text-red-700">location_on</span>
                    Contact Information
                </h3>
                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div class="md:col-span-2 relative floating-label-input">
                        <input class="block w-full px-4 py-3 text-sm bg-transparent border-gray-300 border rounded-lg focus:ring-1 focus:ring-red-700 focus:border-red-700 outline-none transition-all" id="address" placeholder=" " type="text" value="{{ $authenticated_admin->address ?? '' }}"/>
                        <label class="absolute left-4 top-3.5 text-gray-400 transition-all pointer-events-none bg-white px-1 text-xs" for="address">Street Address</label>
                    </div>
                    <div class="relative floating-label-input">
                        <input class="block w-full px-4 py-3 text-sm bg-transparent border-gray-300 border rounded-lg focus:ring-1 focus:ring-red-700 focus:border-red-700 outline-none transition-all" id="city" placeholder=" " type="text" value="{{ $authenticated_admin->city ?? '' }}"/>
                        <label class="absolute left-4 top-3.5 text-gray-400 transition-all pointer-events-none bg-white px-1 text-xs" for="city">City</label>
                    </div>
                    <div class="relative floating-label-input">
                        <input class="block w-full px-4 py-3 text-sm bg-transparent border-gray-300 border rounded-lg focus:ring-1 focus:ring-red-700 focus:border-red-700 outline-none transition-all" id="state" placeholder=" " type="text" value="{{ $authenticated_admin->state ?? '' }}"/>
                        <label class="absolute left-4 top-3.5 text-gray-400 transition-all pointer-events-none bg-white px-1 text-xs" for="state">State</label>
                    </div>
                    <div class="relative floating-label-input">
                        <input class="block w-full px-4 py-3 text-sm bg-transparent border-gray-300 border rounded-lg focus:ring-1 focus:ring-red-700 focus:border-red-700 outline-none transition-all" id="country" placeholder=" " type="text" value="{{ $authenticated_admin->country ?? '' }}"/>
                        <label class="absolute left-4 top-3.5 text-gray-400 transition-all pointer-events-none bg-white px-1 text-xs" for="country">Country</label>
                    </div>
                    <div class="relative floating-label-input">
                        <input class="block w-full px-4 py-3 text-sm bg-transparent border-gray-300 border rounded-lg focus:ring-1 focus:ring-red-700 focus:border-red-700 outline-none transition-all" id="pincode" placeholder=" " type="text" value="{{ $authenticated_admin->pincode ?? '' }}"/>
                        <label class="absolute left-4 top-3.5 text-gray-400 transition-all pointer-events-none bg-white px-1 text-xs" for="pincode">Pincode</label>
                    </div>
                </div>
            </section>
        </div>

        <!-- Right Column (Account & Security Status) -->
        <div class="space-y-6">
            <!-- Account Status -->
            <section class="glass-card rounded-xl p-6 shadow-sm bg-white dark:bg-zinc-900 border border-gray-200 dark:border-zinc-800">
                <h3 class="text-md font-bold mb-4 text-gray-900 dark:text-white">Account Status</h3>
                <div class="space-y-4">
                    <div class="flex items-center justify-between p-3 bg-gray-50 rounded-lg">
                        <div class="flex items-center gap-3">
                            <span class="material-symbols-outlined text-red-700">admin_panel_settings</span>
                            <span class="text-sm font-medium">Role</span>
                        </div>
                        <span class="text-sm text-gray-600">{{ ucfirst($authenticated_admin->role ?? 'Super Admin') }}</span>
                    </div>
                    <div class="flex items-center justify-between p-3 bg-gray-50 rounded-lg">
                        <div class="flex items-center gap-3">
                            <span class="material-symbols-outlined text-red-700">badge</span>
                            <span class="text-sm font-medium">Employee ID</span>
                        </div>
                        <span class="text-sm text-gray-600">ADM-{{ $authenticated_admin->id ?? '98234' }}</span>
                    </div>
                    <div class="flex items-center justify-between p-3 bg-gray-50 rounded-lg">
                        <div class="flex items-center gap-3">
                            <span class="material-symbols-outlined text-red-700">check_circle</span>
                            <span class="text-sm font-medium">Status</span>
                        </div>
                        <span class="px-2 py-0.5 bg-green-700 text-white text-[10px] rounded-full font-bold uppercase tracking-wider">{{ $authenticated_admin->status ?? 'Active' }}</span>
                    </div>
                    <div class="pt-4 border-t border-gray-200">
                        <div class="flex items-center gap-2 text-xs text-gray-400 mb-2">
                            <span class="material-symbols-outlined text-sm">calendar_today</span>
                            <span>Created: {{ $authenticated_admin->created_at ? $authenticated_admin->created_at->format('M d, Y') : 'Oct 12, 2022' }}</span>
                        </div>
                        <div class="flex items-center gap-2 text-xs text-gray-400">
                            <span class="material-symbols-outlined text-sm">login</span>
                            <span>Last Login: {{ $authenticated_admin->last_login_at ? $authenticated_admin->last_login_at->diffForHumans() : 'Just Now' }}</span>
                        </div>
                    </div>
                </div>
            </section>

            <!-- Security Settings -->
            <section class="glass-card rounded-xl p-6 shadow-sm bg-white dark:bg-zinc-900 border border-gray-200 dark:border-zinc-800">
                <h3 class="text-md font-bold mb-6 text-gray-900 dark:text-white">Security & Login</h3>
                <div class="space-y-2">
                    <button data-bs-toggle="modal" data-bs-target="#changePasswordModal" class="w-full flex items-center justify-between p-3 hover:bg-gray-50 rounded-lg transition-colors group">
                        <div class="flex items-center gap-3">
                            <span class="material-symbols-outlined text-gray-400 group-hover:text-red-700">lock</span>
                            <span class="text-sm text-gray-700">Change Password</span>
                        </div>
                        <span class="material-symbols-outlined text-gray-400">chevron_right</span>
                    </button>
                    <div class="flex items-center justify-between p-3">
                        <div class="flex items-center gap-3">
                            <span class="material-symbols-outlined text-gray-400">shield</span>
                            <span class="text-sm text-gray-700">Two-Factor Auth</span>
                        </div>
                        <label class="relative inline-flex items-center cursor-pointer">
                            <input id="twoFactorToggle" type="checkbox" {{ ($authenticated_admin->two_factor_enabled ?? false) ? 'checked' : '' }} onchange="toggleTwoFactor(this)" class="sr-only peer custom-toggle"/>
                            <div class="w-11 h-6 bg-gray-200 peer-focus:outline-none rounded-full peer toggle-bg transition-colors"></div>
                            <div class="absolute left-1 top-1 w-4 h-4 bg-white rounded-full transition-transform toggle-dot"></div>
                        </label>
                    </div>
                    <button onclick="loadActiveSessions()" data-bs-toggle="modal" data-bs-target="#activeSessionsModal" class="w-full flex items-center justify-between p-3 hover:bg-gray-50 rounded-lg transition-colors group">
                        <div class="flex items-center gap-3">
                            <span class="material-symbols-outlined text-gray-400 group-hover:text-red-700">devices</span>
                            <span class="text-sm text-gray-700">Active Sessions</span>
                        </div>
                        <span class="material-symbols-outlined text-gray-400">chevron_right</span>
                    </button>
                    <button onclick="loadLoginHistory()" data-bs-toggle="modal" data-bs-target="#loginHistoryModal" class="w-full flex items-center justify-between p-3 hover:bg-gray-50 rounded-lg transition-colors group">
                        <div class="flex items-center gap-3">
                            <span class="material-symbols-outlined text-gray-400 group-hover:text-red-700">history</span>
                            <span class="text-sm text-gray-700">Login History</span>
                        </div>
                        <span class="material-symbols-outlined text-gray-400">chevron_right</span>
                    </button>
                </div>
            </section>

            <!-- Danger Zone -->
            <section class="border-2 border-red-200 rounded-xl p-6 bg-red-50/30">
                <h3 class="text-md font-bold text-red-700 mb-4">Danger Zone</h3>
                <div class="space-y-3">
                    <button onclick="logoutAdmin()" class="w-full py-2.5 border border-red-700 text-red-700 rounded-lg text-sm font-semibold hover:bg-red-700 hover:text-white transition-all flex items-center justify-center gap-2 active:scale-[0.98]">
                        <span class="material-symbols-outlined text-sm">logout</span>
                        Logout from Session
                    </button>
                    <button data-bs-toggle="modal" data-bs-target="#deleteAccountModal" class="w-full py-2.5 border border-red-700 text-red-700 rounded-lg text-sm font-semibold hover:bg-red-700 hover:text-white transition-all flex items-center justify-center gap-2 active:scale-[0.98]">
                        <span class="material-symbols-outlined text-sm">warning</span>
                        Delete Admin Account
                    </button>
                </div>
            </section>
        </div>
    </div>
</div>

<!-- Modal: Change Password -->
<div class="modal fade" id="changePasswordModal" tabindex="-1" aria-labelledby="changePasswordModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title font-bold" id="changePasswordModalLabel">Change Password</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body space-y-4">
                <div>
                    <label class="block text-xs font-semibold text-gray-500 mb-1">Current Password</label>
                    <input type="password" id="currentPasswordInput" class="form-control rounded-lg" placeholder="••••••••"/>
                </div>
                <div>
                    <label class="block text-xs font-semibold text-gray-500 mb-1">New Password</label>
                    <input type="password" id="newPasswordInput" class="form-control rounded-lg" placeholder="••••••••"/>
                </div>
                <div>
                    <label class="block text-xs font-semibold text-gray-500 mb-1">Confirm New Password</label>
                    <input type="password" id="confirmPasswordInput" class="form-control rounded-lg" placeholder="••••••••"/>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Close</button>
                <button type="button" onclick="submitChangePassword()" class="btn btn-danger btn-sm bg-red-700 border-0">Save Changes</button>
            </div>
        </div>
    </div>
</div>

<!-- Modal: Active Sessions -->
<div class="modal fade" id="activeSessionsModal" tabindex="-1" aria-labelledby="activeSessionsModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title font-bold" id="activeSessionsModalLabel">Active Sessions</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <div class="table-responsive">
                    <table class="table align-middle">
                        <thead>
                            <tr>
                                <th>Device</th>
                                <th>OS</th>
                                <th>Browser</th>
                                <th>IP Address</th>
                                <th>Last Activity</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody id="activeSessionsTableBody">
                            <tr>
                                <td colspan="6" class="text-center text-muted">Loading...</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Modal: Login History -->
<div class="modal fade" id="loginHistoryModal" tabindex="-1" aria-labelledby="loginHistoryModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title font-bold" id="loginHistoryModalLabel">Login History</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <div class="table-responsive">
                    <table class="table align-middle">
                        <thead>
                            <tr>
                                <th>Date</th>
                                <th>Time</th>
                                <th>Browser</th>
                                <th>Device / OS</th>
                                <th>IP Address</th>
                                <th>Status</th>
                            </tr>
                        </thead>
                        <tbody id="loginHistoryTableBody">
                            <tr>
                                <td colspan="6" class="text-center text-muted">Loading...</td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Modal: Delete Account -->
<div class="modal fade" id="deleteAccountModal" tabindex="-1" aria-labelledby="deleteAccountModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title text-danger font-bold" id="deleteAccountModalLabel">Confirm Account Deactivation</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body space-y-3">
                <p class="text-sm text-gray-600">Are you sure you want to deactivate your admin account? This action will set your status to Inactive, delete your avatar, and log you out. Please enter your password to confirm:</p>
                <input type="password" id="deleteAccountPassword" class="form-control rounded-lg" placeholder="Enter password"/>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Cancel</button>
                <button type="button" onclick="submitDeleteAccount()" class="btn btn-danger btn-sm bg-red-700 border-0">Deactivate Account</button>
            </div>
        </div>
    </div>
</div>

@endsection

@section('extra-js')
<script>
    // Show Alert Toast helper
    function showToast(message, isSuccess = true) {
        const toastEl = document.getElementById('profileToast');
        const toastBody = document.getElementById('profileToastBody');
        toastEl.className = `toast align-items-center text-white border-0 bg-${isSuccess ? 'success' : 'danger'}`;
        toastBody.textContent = message;
        const toast = new bootstrap.Toast(toastEl);
        toast.show();
    }

    // Discard local inputs by reloading page
    function discardChanges() {
        window.location.reload();
    }

    // Save entire profile personal and contact details
    function saveProfile() {
        const saveSpinner = document.getElementById('saveSpinner');
        saveSpinner.classList.remove('d-none');

        const payload = {
            name: document.getElementById('fullname').value,
            username: document.getElementById('username').value,
            email: document.getElementById('email').value,
            phone: document.getElementById('mobile').value,
            gender: document.getElementById('gender').value,
            dob: document.getElementById('dob').value,
            address: document.getElementById('address').value,
            city: document.getElementById('city').value,
            state: document.getElementById('state').value,
            country: document.getElementById('country').value,
            pincode: document.getElementById('pincode').value,
            _token: '{{ csrf_token() }}'
        };

        fetch('/api/admin/profile', {
            method: 'PUT',
            headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json'
            },
            body: JSON.stringify(payload)
        })
        .then(res => res.json())
        .then(data => {
            saveSpinner.classList.add('d-none');
            if (data.status === 'success') {
                showToast(data.message, true);
                setTimeout(() => { window.location.reload(); }, 1000);
            } else {
                showToast(data.message || 'Validation failed. Check inputs.', false);
            }
        })
        .catch(err => {
            saveSpinner.classList.add('d-none');
            showToast('Failed to save profile changes.', false);
        });
    }

    // Preview and Upload profile picture
    function previewAndUploadPhoto(event) {
        const file = event.target.files[0];
        if (!file) return;

        // Preview locally first
        const reader = new FileReader();
        reader.onload = function(e) {
            document.getElementById('avatarPreview').src = e.target.result;
        };
        reader.readAsDataURL(file);

        // Upload to server
        const formData = new FormData();
        formData.append('photo', file);
        formData.append('_token', '{{ csrf_token() }}');

        fetch('/api/admin/profile/photo', {
            method: 'POST',
            body: formData
        })
        .then(res => res.json())
        .then(data => {
            if (data.status === 'success') {
                showToast(data.message, true);
                document.getElementById('avatarPreview').src = data.url;
            } else {
                showToast(data.message || 'Image upload failed.', false);
            }
        })
        .catch(err => {
            showToast('Failed to upload image.', false);
        });
    }

    // Submit Password Change
    function submitChangePassword() {
        const payload = {
            current_password: document.getElementById('currentPasswordInput').value,
            new_password: document.getElementById('newPasswordInput').value,
            confirm_password: document.getElementById('confirmPasswordInput').value,
            _token: '{{ csrf_token() }}'
        };

        fetch('/api/admin/change-password', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json'
            },
            body: JSON.stringify(payload)
        })
        .then(res => res.json())
        .then(data => {
            if (data.status === 'success') {
                showToast(data.message, true);
                const modal = bootstrap.Modal.getInstance(document.getElementById('changePasswordModal'));
                modal.hide();
                // Clear fields
                document.getElementById('currentPasswordInput').value = '';
                document.getElementById('newPasswordInput').value = '';
                document.getElementById('confirmPasswordInput').value = '';
            } else {
                showToast(data.message || 'Failed to change password.', false);
            }
        })
        .catch(err => {
            showToast('Error changing password.', false);
        });
    }

    // Toggle 2FA switch
    function toggleTwoFactor(checkbox) {
        const payload = {
            enabled: checkbox.checked ? 1 : 0,
            _token: '{{ csrf_token() }}'
        };

        fetch('/api/admin/two-factor', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json'
            },
            body: JSON.stringify(payload)
        })
        .then(res => res.json())
        .then(data => {
            if (data.status === 'success') {
                showToast(data.message, true);
                checkbox.checked = data.two_factor_enabled;
            } else {
                showToast(data.message || 'Failed to update 2FA status.', false);
                checkbox.checked = !checkbox.checked; // Revert
            }
        })
        .catch(err => {
            showToast('Error toggling Two-Factor Authentication.', false);
            checkbox.checked = !checkbox.checked; // Revert
        });
    }

    // Fetch and render Active Sessions
    function loadActiveSessions() {
        const tbody = document.getElementById('activeSessionsTableBody');
        tbody.innerHTML = '<tr><td colspan="6" class="text-center text-muted">Loading...</td></tr>';

        fetch('/api/admin/active-sessions')
        .then(res => res.json())
        .then(data => {
            if (data.status === 'success') {
                tbody.innerHTML = '';
                if (data.data.length === 0) {
                    tbody.innerHTML = '<tr><td colspan="6" class="text-center text-muted">No active sessions found.</td></tr>';
                    return;
                }
                data.data.forEach(session => {
                    const tr = document.createElement('tr');
                    tr.innerHTML = `
                        <td><span class="material-symbols-outlined text-gray-500 mr-2">${session.device === 'Mobile' ? 'smartphone' : 'desktop_windows'}</span>${session.device}</td>
                        <td>${session.os}</td>
                        <td>${session.browser}</td>
                        <td>${session.ip_address}</td>
                        <td>${session.last_activity} ${session.is_current ? '<span class="badge bg-success ms-2">Current</span>' : ''}</td>
                        <td>
                            <button onclick="terminateSession('${session.id}')" class="btn btn-outline-danger btn-xs py-1 px-2 rounded font-semibold text-xs hover:bg-red-700 hover:text-white transition-colors" ${session.is_current ? 'disabled' : ''}>
                                Terminate
                            </button>
                        </td>
                    `;
                    tbody.appendChild(tr);
                });
            }
        });
    }

    // Terminate Session
    function terminateSession(sessionId) {
        if (!confirm('Are you sure you want to terminate this session?')) return;

        fetch('/api/admin/active-sessions/logout', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json'
            },
            body: JSON.stringify({
                session_id: sessionId,
                _token: '{{ csrf_token() }}'
            })
        })
        .then(res => res.json())
        .then(data => {
            if (data.status === 'success') {
                showToast(data.message || 'Session terminated.', true);
                if (data.redirect) {
                    window.location.href = '/login';
                } else {
                    loadActiveSessions();
                }
            } else {
                showToast(data.message || 'Failed to terminate session.', false);
            }
        });
    }

    // Fetch and render Login History
    function loadLoginHistory() {
        const tbody = document.getElementById('loginHistoryTableBody');
        tbody.innerHTML = '<tr><td colspan="6" class="text-center text-muted">Loading...</td></tr>';

        fetch('/api/admin/login-history')
        .then(res => res.json())
        .then(data => {
            if (data.status === 'success') {
                tbody.innerHTML = '';
                if (data.data.length === 0) {
                    tbody.innerHTML = '<tr><td colspan="6" class="text-center text-muted">No history logs found.</td></tr>';
                    return;
                }
                data.data.forEach(log => {
                    const tr = document.createElement('tr');
                    tr.innerHTML = `
                        <td>${log.date}</td>
                        <td>${log.time}</td>
                        <td>${log.browser}</td>
                        <td>${log.device} / ${log.os}</td>
                        <td>${log.ip_address}</td>
                        <td><span class="badge bg-success uppercase tracking-wider text-[9px]">${log.status}</span></td>
                    `;
                    tbody.appendChild(tr);
                });
            }
        });
    }

    // Delete Account Request
    function submitDeleteAccount() {
        const password = document.getElementById('deleteAccountPassword').value;
        if (!password) {
            showToast('Password is required to deactivate account.', false);
            return;
        }

        fetch('/api/admin/account', {
            method: 'DELETE',
            headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json'
            },
            body: JSON.stringify({
                password: password,
                _token: '{{ csrf_token() }}'
            })
        })
        .then(res => res.json())
        .then(data => {
            if (data.status === 'success') {
                showToast('Account deactivated successfully.', true);
                setTimeout(() => { window.location.href = '/login'; }, 1500);
            } else {
                showToast(data.message || 'Deactivation failed.', false);
            }
        });
    }
</script>
@endsection
