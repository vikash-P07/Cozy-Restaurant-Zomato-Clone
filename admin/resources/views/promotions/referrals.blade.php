@extends('layouts.admin')

@section('title', 'FoodDash Admin - Referral Campaigns')

@section('content')
<!-- Page Header -->
<div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-2">
    <div>
        <h2 class="h4 mb-1">Referral Campaigns</h2>
        <p class="text-secondary mb-0">Create, monitor, and toggle customer referral bonus programs.</p>
    </div>
    
    <!-- Modal Trigger button -->
    <button class="btn btn-danger btn-sm shadow-sm d-flex align-items-center gap-1" type="button" data-bs-toggle="modal" data-bs-target="#createCampaignModal" style="background-color: var(--primary); border-color: var(--primary); border-radius: 8px; font-weight: 600; padding: 8px 16px;">
        <span class="material-symbols-outlined" style="font-size: 18px;">add</span>
        Create Campaign
    </button>
</div>

<!-- Active Campaigns Grid -->
<div class="row g-4 mb-5" id="campaignsContainer">
    @foreach($campaigns as $campaign)
    <div class="col-12 col-md-6 col-lg-4" id="campaign-card-{{ $campaign['id'] }}">
        <div class="card p-4 border shadow-sm h-100 d-flex flex-column justify-content-between" style="border-radius: 12px; background-color: #FFFFFF;">
            <div>
                <div class="d-flex justify-content-between align-items-start mb-3">
                    <span class="badge {{ $campaign['status'] === 'Active' ? 'bg-success-subtle text-success' : 'bg-secondary-subtle text-dark' }} py-2 px-3 rounded-pill font-weight-bold status-badge">{{ $campaign['status'] }}</span>
                    <div class="form-check form-switch">
                        <input class="form-check-input" type="checkbox" role="switch" onchange="toggleCampaignStatus({{ $campaign['id'] }}, this)" {{ $campaign['status'] === 'Active' ? 'checked' : '' }}>
                    </div>
                </div>

                <h3 class="h6 mb-3 font-weight-bold text-dark" style="font-size: 15px;">{{ $campaign['title'] }}</h3>
                
                <div class="row g-2 mb-3 bg-light p-3 rounded-3" style="font-size: 13px;">
                    <div class="col-12 text-center">
                        <span class="text-secondary d-block" style="font-size: 11px;">Reward Amount</span>
                        <strong class="text-dark" style="font-size: 16px;">₹{{ number_format($campaign['reward_amount'], 2) }}</strong>
                    </div>
                </div>
            </div>

            <div class="border-top pt-3 d-flex justify-content-between align-items-center" style="font-size: 13px;">
                <div>
                    <span class="text-secondary d-block" style="font-size: 11px;">Successful Referrals</span>
                    <strong class="text-dark">{{ $campaign['success_count'] }}</strong>
                </div>
                <div class="text-end">
                    <span class="text-secondary d-block" style="font-size: 11px;">Total Payout</span>
                    <strong class="text-danger font-weight-bold" style="font-size: 14px;">₹{{ number_format($campaign['total_payout'], 2) }}</strong>
                </div>
            </div>
        </div>
    </div>
    @endforeach
</div>

<!-- Create Campaign Modal -->
<div class="modal fade" id="createCampaignModal" tabindex="-1" aria-labelledby="createCampaignModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content" style="border-radius: 12px; overflow: hidden;">
            <div class="modal-header bg-light">
                <h5 class="modal-title font-weight-bold text-dark" id="createCampaignModalLabel" style="font-size: 16px;">Create Referral Campaign</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <form onsubmit="submitCampaign(event)">
                <div class="modal-body p-4">
                    <div class="mb-3">
                        <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Campaign Name</label>
                        <input type="text" class="form-control form-control-sm bg-light" id="campaignTitleInput" placeholder="e.g. Holiday Double Dash" required style="border-radius: 6px;">
                    </div>
                    <div class="mb-3">
                        <label class="form-label text-secondary font-weight-bold" style="font-size: 11px;">Reward Amount (₹)</label>
                        <input type="number" class="form-control form-control-sm bg-light" id="rewardAmountInput" placeholder="e.g. 150" required style="border-radius: 6px;">
                    </div>
                </div>
                <div class="modal-footer border-top bg-light">
                    <button type="button" class="btn btn-sm btn-light border" data-bs-dismiss="modal" style="border-radius: 8px;">Cancel</button>
                    <button type="submit" class="btn btn-sm btn-danger px-4" style="background-color: var(--primary); border-color: var(--primary); border-radius: 8px;">Create Campaign</button>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    function toggleCampaignStatus(id, checkbox) {
        fetch(`/api/promotions/campaigns/${id}/toggle`, {
            method: 'PATCH',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            }
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                const card = document.getElementById('campaign-card-' + id);
                const badge = card.querySelector('.status-badge');
                if (res.is_active) {
                    badge.textContent = 'Active';
                    badge.className = 'badge bg-success-subtle text-success py-2 px-3 rounded-pill font-weight-bold status-badge';
                    checkbox.checked = true;
                } else {
                    badge.textContent = 'Inactive';
                    badge.className = 'badge bg-secondary-subtle text-dark py-2 px-3 rounded-pill font-weight-bold status-badge';
                    checkbox.checked = false;
                }
            }
        });
    }

    function submitCampaign(event) {
        event.preventDefault();
        const title = document.getElementById('campaignTitleInput').value;
        const reward = parseFloat(document.getElementById('rewardAmountInput').value);

        fetch(`/api/promotions/campaigns`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({
                title: title,
                reward_amount: reward
            })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                // Hide modal
                const modalEl = document.getElementById('createCampaignModal');
                const modal = bootstrap.Modal.getInstance(modalEl);
                modal.hide();

                // Append new card
                const container = document.getElementById('campaignsContainer');
                container.innerHTML += `
                    <div class="col-12 col-md-6 col-lg-4" id="campaign-card-${res.data.id}">
                        <div class="card p-4 border shadow-sm h-100 d-flex flex-column justify-content-between" style="border-radius: 12px; background-color: #FFFFFF;">
                            <div>
                                <div class="d-flex justify-content-between align-items-start mb-3">
                                    <span class="badge bg-success-subtle text-success py-2 px-3 rounded-pill font-weight-bold status-badge">Active</span>
                                    <div class="form-check form-switch">
                                        <input class="form-check-input" type="checkbox" role="switch" onchange="toggleCampaignStatus(${res.data.id}, this)" checked>
                                    </div>
                                </div>

                                <h3 class="h6 mb-3 font-weight-bold text-dark" style="font-size: 15px;">${res.data.title}</h3>
                                
                                <div class="row g-2 mb-3 bg-light p-3 rounded-3" style="font-size: 13px;">
                                    <div class="col-12 text-center">
                                        <span class="text-secondary d-block" style="font-size: 11px;">Reward Amount</span>
                                        <strong class="text-dark" style="font-size: 16px;">₹${reward.toFixed(2)}</strong>
                                    </div>
                                </div>
                            </div>

                            <div class="border-top pt-3 d-flex justify-content-between align-items-center" style="font-size: 13px;">
                                <div>
                                    <span class="text-secondary d-block" style="font-size: 11px;">Successful Referrals</span>
                                    <strong class="text-dark">0</strong>
                                </div>
                                <div class="text-end">
                                    <span class="text-secondary d-block" style="font-size: 11px;">Total Payout</span>
                                    <strong class="text-danger font-weight-bold" style="font-size: 14px;">₹0.00</strong>
                                </div>
                            </div>
                        </div>
                    </div>
                `;
                document.getElementById('campaignTitleInput').value = '';
                document.getElementById('rewardAmountInput').value = '';
                alert('Referral campaign created successfully!');
            }
        });
    }
</script>
@endsection
