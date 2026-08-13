@extends('layouts.admin')

@section('title', 'FoodDash Admin - Role Management')

@section('content')
<!-- Page Header -->
<div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
    <div>
        <h2 class="h4 mb-1">Role Management</h2>
        <p class="text-secondary mb-0">Define internal roles and configure granular system access.</p>
    </div>
    <button class="btn btn-danger d-flex align-items-center gap-2" onclick="openAddRoleModal()" style="font-size: 14px; background-color: var(--primary); border-color: var(--primary); border-radius: 8px;">
        <span class="material-symbols-outlined">add</span>
        Add New Role
    </button>
</div>

<!-- Role Cards Grid -->
<div class="row g-3 mb-4">
    @foreach($roles as $role)
    <div class="col-12 col-md-6 col-lg-3">
        <div class="card p-3 border shadow-sm h-100 d-flex flex-column justify-content-between" style="border-radius: 12px; background-color: #FFFFFF;">
            <div>
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <div class="icon-circle" style="background-color: rgba(226, 55, 68, 0.1); color: var(--primary); width: 40px; height: 40px; border-radius: 50%; display: flex; align-items: center; justify-content: center;">
                        <span class="material-symbols-outlined">{{ $role['icon'] }}</span>
                    </div>
                    <button class="btn btn-link text-secondary p-0" onclick="editRoleDetails({{ json_encode($role) }})">
                        <span class="material-symbols-outlined" style="font-size: 20px;">edit</span>
                    </button>
                </div>
                <h5 class="h6 font-weight-bold text-dark mb-1">{{ $role['name'] }}</h5>
                <p class="text-secondary mb-3" style="font-size: 13px;">{{ $role['description'] }}</p>
            </div>
            
            <div class="pt-2 border-top d-flex justify-content-between align-items-center" style="font-size: 12px;">
                <div>
                    <span class="text-secondary d-block">Permissions</span>
                    <strong class="text-danger">{{ $role['permissions_count'] }}</strong>
                </div>
                <div class="text-end">
                    <span class="text-secondary d-block">Users</span>
                    <strong class="text-dark">{{ $role['users_count'] }}</strong>
                </div>
            </div>

            <div class="mt-3 text-start">
                <span class="text-secondary d-block" style="font-size: 11px; font-weight: 600;">Assigned Admins:</span>
                <div class="d-flex flex-wrap gap-1 mt-1">
                    @forelse($role['users'] as $uName)
                        <span class="badge bg-light text-dark border font-weight-medium" style="font-size: 10px; border-radius: 4px; padding: 3px 6px;">{{ $uName }}</span>
                    @empty
                        <span class="text-muted" style="font-size: 11px; font-style: italic;">None</span>
                    @endforelse
                </div>
            </div>
        </div>
    </div>
    @endforeach
</div>

<!-- Permission Matrix -->
<div class="card shadow-sm border mb-4" style="border-radius: 12px; overflow: hidden; background-color: #FFFFFF;">
    <div class="p-3 border-bottom d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3" style="background-color: var(--surface);">
        <div>
            <h3 class="h6 mb-0 font-weight-bold text-uppercase" style="font-size: 14px; letter-spacing: 0.5px;">Permission Matrix</h3>
            <small class="text-secondary">Select a role to configure granular access rights.</small>
        </div>
        <div class="d-flex align-items-center gap-2">
            <span class="text-secondary font-weight-bold" style="font-size: 13px;">Viewing:</span>
            <select class="form-select w-auto bg-light" id="activeRoleSelector" onchange="loadRolePermissions()" style="border-radius: 8px;">
                @foreach($roles as $role)
                <option value="{{ $role['id'] }}">{{ $role['name'] }}</option>
                @endforeach
            </select>
        </div>
    </div>
    
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0 text-center">
            <thead>
                <tr class="table-light" style="font-size: 13px;">
                    <th class="px-4 py-3 text-start text-secondary font-weight-medium">Module / Section</th>
                    @foreach($permissions as $perm)
                    <th class="px-3 py-3 text-secondary font-weight-medium">{{ $perm }}</th>
                    @endforeach
                </tr>
            </thead>
            <tbody style="font-size: 14px;">
                @foreach($modules as $module)
                <tr>
                    <td class="px-4 py-3 text-start font-weight-bold text-dark">{{ $module }}</td>
                    @foreach($permissions as $perm)
                    <td class="px-3 py-3">
                        <input class="form-check-input permission-checkbox" type="checkbox" 
                            id="perm-{{ $perm }}-{{ $module }}" 
                            data-permission="{{ $perm }} {{ $module }}"
                            style="width: 20px; height: 20px; cursor: pointer;">
                    </td>
                    @endforeach
                </tr>
                @endforeach
            </tbody>
        </table>
    </div>
    
    <div class="p-3 border-top d-flex justify-content-end gap-2" style="background-color: var(--surface);">
        <button class="btn btn-outline-secondary px-4" onclick="loadRolePermissions()" style="border-radius: 8px;">Reset</button>
        <button class="btn btn-danger px-4" onclick="saveRolePermissions()" style="background-color: var(--primary); border-color: var(--primary); border-radius: 8px;">Save Permissions</button>
    </div>
</div>

<!-- Add/Edit Role Modal -->
<div class="modal fade" id="roleModal" tabindex="-1" aria-labelledby="roleModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content" style="border-radius: 12px; overflow: hidden;">
            <div class="modal-header bg-light">
                <h5 class="modal-title font-weight-bold text-dark" id="roleModalTitle">Add New Role</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <form id="roleForm" onsubmit="submitRoleForm(event)">
                <div class="modal-body p-4">
                    <input type="hidden" id="roleModalId">
                    <div class="mb-3">
                        <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Role Name</label>
                        <input type="text" class="form-control" id="roleName" required style="border-radius: 8px;">
                    </div>
                    <div class="mb-3">
                        <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Description</label>
                        <textarea class="form-control" id="roleDescription" rows="3" required style="border-radius: 8px;"></textarea>
                    </div>
                </div>
                <div class="modal-footer bg-light">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal" style="border-radius: 8px;">Cancel</button>
                    <button type="submit" class="btn btn-danger" style="background-color: var(--primary); border-radius: 8px;">Save Role</button>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    $(document).ready(function() {
        loadRolePermissions();
    });

    function loadRolePermissions() {
        const roleId = document.getElementById('activeRoleSelector').value;
        if (!roleId) return;

        // Reset all checkboxes first
        document.querySelectorAll('.permission-checkbox').forEach(cb => cb.checked = false);

        fetch(`/api/users/roles/${roleId}`)
            .then(res => res.json())
            .then(res => {
                if (res.status === 'success') {
                    const role = res.data;
                    (role.permissions || []).forEach(perm => {
                        // perm.name matches format "View Orders" etc.
                        const cb = document.querySelector(`[data-permission="${perm.name}"]`);
                        if (cb) cb.checked = true;
                    });
                }
            });
    }

    function saveRolePermissions() {
        const roleId = document.getElementById('activeRoleSelector').value;
        if (!roleId) return;

        const checkedPermissions = [];
        document.querySelectorAll('.permission-checkbox:checked').forEach(cb => {
            checkedPermissions.push(cb.getAttribute('data-permission'));
        });

        const select = document.getElementById('activeRoleSelector');
        const roleName = select.options[select.selectedIndex].text;

        fetch(`/api/users/roles/${roleId}`, {
            method: 'PUT',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({
                name: roleName,
                permissions: checkedPermissions
            })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                alert('Permissions updated successfully!');
                window.location.reload();
            }
        });
    }

    function openAddRoleModal() {
        document.getElementById('roleModalId').value = '';
        document.getElementById('roleForm').reset();
        document.getElementById('roleModalTitle').textContent = 'Add New Role';
        const modal = new bootstrap.Modal(document.getElementById('roleModal'));
        modal.show();
    }

    function editRoleDetails(role) {
        document.getElementById('roleModalId').value = role.id;
        document.getElementById('roleName').value = role.name;
        document.getElementById('roleDescription').value = role.description;
        document.getElementById('roleModalTitle').textContent = 'Edit Role details';
        const modal = new bootstrap.Modal(document.getElementById('roleModal'));
        modal.show();
    }

    function submitRoleForm(event) {
        event.preventDefault();
        const id = document.getElementById('roleModalId').value;
        const payload = {
            name: document.getElementById('roleName').value,
            description: document.getElementById('roleDescription').value
        };

        const url = id ? `/api/users/roles/${id}` : '/api/users/roles';
        const method = id ? 'PUT' : 'POST';

        fetch(url, {
            method: method,
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify(payload)
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                alert(id ? 'Role details updated!' : 'New role created!');
                window.location.reload();
            }
        });
    }
</script>
@endsection
