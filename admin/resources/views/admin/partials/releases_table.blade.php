@if($releases->isEmpty())
    <div class="text-center py-5">
        <span class="material-symbols-outlined text-muted" style="font-size: 48px;">info</span>
        <h5 class="font-weight-bold text-muted mt-2">No release versions published yet</h5>
        <p class="text-secondary small">Click the "Publish New Version" button to upload your first app release.</p>
    </div>
@else
    <div class="table-responsive">
        <table class="table align-middle table-hover">
            <thead>
                <tr>
                    <th>App info</th>
                    <th>Version & Build</th>
                    <th>Update type</th>
                    <th>Download settings</th>
                    <th>Downloads</th>
                    <th>Release date</th>
                    <th class="text-end">Actions</th>
                </tr>
            </thead>
            <tbody>
                @foreach($releases as $release)
                    <tr>
                        <!-- App Icon & Name -->
                        <td>
                            <div class="d-flex align-items-center gap-3">
                                @if($release->app_icon_path)
                                    <img src="{{ url($release->app_icon_path) }}" class="rounded-circle border" style="width: 42px; height: 42px; object-fit: cover;" alt="App Icon">
                                @else
                                    <div class="rounded-circle bg-danger-subtle text-danger d-flex align-items-center justify-content-center font-weight-bold" style="width: 42px; height: 42px; font-size: 18px;">
                                        {{ strtoupper(substr($appType, 0, 1)) }}
                                    </div>
                                @endif
                                <div>
                                    <h6 class="font-weight-bold text-dark mb-0">{{ ucwords($appType) }} App</h6>
                                    @if($release->is_live)
                                        <span class="badge bg-success-subtle text-success border border-success-subtle rounded-pill font-weight-bold" style="font-size: 10px; padding: 2px 8px;">LIVE</span>
                                    @else
                                        <span class="badge bg-secondary-subtle text-secondary border border-secondary-subtle rounded-pill font-weight-bold" style="font-size: 10px; padding: 2px 8px;">INACTIVE</span>
                                    @endif
                                </div>
                            </div>
                        </td>

                        <!-- Version & Build -->
                        <td>
                            <div>
                                <span class="font-weight-bold text-dark">v{{ $release->version_name }}</span>
                                <small class="text-muted d-block" style="font-size: 11px;">Code: {{ $release->version_code }} @if($release->build_number) | Build: {{ $release->build_number }} @endif</small>
                            </div>
                        </td>

                        <!-- Update Type -->
                        <td>
                            @if($release->is_force_update)
                                <span class="badge bg-danger-subtle text-danger border border-danger-subtle rounded font-weight-bold" style="font-size: 10px;">FORCE UPDATE</span>
                            @elseif($release->is_optional_update)
                                <span class="badge bg-info-subtle text-info border border-info-subtle rounded font-weight-bold" style="font-size: 10px;">OPTIONAL UPDATE</span>
                            @else
                                <span class="badge bg-light text-secondary border rounded font-weight-bold" style="font-size: 10px;">NO ALERT</span>
                            @endif
                            <small class="text-muted d-block mt-1" style="font-size: 11px;">Min Supported Code: {{ $release->min_supported_code }}</small>
                        </td>

                        <!-- Download Settings -->
                        <td>
                            @if($release->play_store_url)
                                <span class="badge bg-primary-subtle text-primary border border-primary-subtle rounded font-weight-bold" style="font-size: 10px;">PLAY STORE LINK</span>
                                <a href="{{ $release->play_store_url }}" target="_blank" class="d-block text-truncate small mt-1" style="max-width: 150px; font-size: 10px;">View Link</a>
                            @elseif($release->file_path)
                                @if($release->is_download_enabled)
                                    <span class="badge bg-success-subtle text-success border border-success-subtle rounded font-weight-bold" style="font-size: 10px;">DIRECT APK</span>
                                    <a href="{{ url($release->file_path) }}" target="_blank" class="d-block small mt-1" style="font-size: 10px;">Download File</a>
                                @else
                                    <span class="badge bg-warning-subtle text-warning border border-warning-subtle rounded font-weight-bold" style="font-size: 10px;">DOWNLOAD DISABLED</span>
                                @endif
                            @else
                                <span class="text-danger small">No file/link</span>
                            @endif
                        </td>

                        <!-- Downloads Count -->
                        <td>
                            <div class="d-flex align-items-center gap-1">
                                <span class="material-symbols-outlined text-muted" style="font-size: 18px;">download</span>
                                <span class="font-weight-bold text-dark">{{ number_format($release->downloads_count) }}</span>
                            </div>
                        </td>

                        <!-- Release Date -->
                        <td>
                            <small class="text-muted">{{ $release->created_at->format('M d, Y h:i A') }}</small>
                        </td>

                        <!-- Action Buttons -->
                        <td>
                            <div class="d-flex align-items-center justify-content-end gap-2">
                                <!-- Set Live (Rollback / Activate) -->
                                @if(!$release->is_live)
                                    <form action="{{ route('admin.apk-management.toggle-live', $release->id) }}" method="POST" class="d-inline">
                                        @csrf
                                        <button type="submit" class="btn btn-sm btn-outline-success d-flex align-items-center gap-1" title="Make this version Live / Rollback to this version">
                                            <span class="material-symbols-outlined" style="font-size: 16px;">task_alt</span>
                                            Make Live
                                        </button>
                                    </form>
                                @endif

                                <!-- Toggle Download Enabled/Disabled -->
                                @if($release->file_path)
                                    <form action="{{ route('admin.apk-management.toggle-download', $release->id) }}" method="POST" class="d-inline">
                                        @csrf
                                        <button type="submit" class="btn btn-sm {{ $release->is_download_enabled ? 'btn-outline-warning' : 'btn-outline-primary' }} d-flex align-items-center gap-1" title="Toggle download status">
                                            <span class="material-symbols-outlined" style="font-size: 16px;">
                                                {{ $release->is_download_enabled ? 'do_not_disturb_on' : 'check_circle' }}
                                            </span>
                                            {{ $release->is_download_enabled ? 'Disable' : 'Enable' }}
                                        </button>
                                    </form>
                                @endif

                                <!-- Delete -->
                                <form action="{{ route('admin.apk-management.delete', $release->id) }}" method="POST" class="d-inline" onsubmit="return confirm('Are you sure you want to delete this release version? All physical files and analytics logs will be deleted permanently.')">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-sm btn-outline-danger p-1" title="Delete Release">
                                        <span class="material-symbols-outlined" style="font-size: 18px;">delete</span>
                                    </button>
                                </form>
                            </div>
                        </td>
                    </tr>
                @endforeach
            </tbody>
        </table>
    </div>
@endif
