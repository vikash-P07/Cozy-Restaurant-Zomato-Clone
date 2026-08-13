@extends('layouts.admin')

@section('title', 'FoodDash Admin - Customer Support Tickets')

@section('extra-css')
<style>
    .split-layout {
        height: calc(100vh - 180px);
        min-height: 500px;
    }
    .left-panel {
        border-right: 1px solid var(--border);
        height: 100%;
        overflow-y: auto;
    }
    .right-panel {
        height: 100%;
        display: flex;
        flex-direction: column;
        overflow-y: auto;
    }
    .ticket-card {
        border-radius: 12px;
        transition: background-color 0.2s;
        cursor: pointer;
    }
    .ticket-card:hover {
        background-color: #FFF0EF;
    }
    .ticket-card.active {
        background-color: #FFE9E8;
        border-color: var(--primary) !important;
    }
    .chat-bubble {
        border-radius: 12px;
        padding: 10px 14px;
        max-width: 75%;
        margin-bottom: 10px;
    }
    .chat-bubble.customer {
        background-color: #F3F4F6;
        align-self: flex-start;
    }
    .chat-bubble.agent {
        background-color: #FFE9E8;
        color: #1C1C1C;
        align-self: flex-end;
    }
    .chat-bubble.system {
        background-color: #FFFBEB;
        color: #B45309;
        align-self: center;
        text-align: center;
        font-size: 12px;
        border: 1px dashed #FCD34D;
        max-width: 90%;
    }
</style>
@endsection

@section('content')
<div class="row g-0 split-layout border shadow-sm rounded-4" style="background-color: #FFFFFF; overflow: hidden;">
    <!-- Left Panel: Ticket List (35%) -->
    <div class="col-12 col-md-4 left-panel d-flex flex-column">
        <!-- Search bar -->
        <div class="p-3 border-bottom">
            <form method="GET" action="{{ url('/orders/complaints') }}">
                <div class="input-group">
                    <span class="input-group-text bg-light border-end-0">
                        <span class="material-symbols-outlined text-muted" style="font-size: 20px;">search</span>
                    </span>
                    <input type="text" class="form-control bg-light border-start-0" name="search" placeholder="Search customer..." value="{{ $search }}">
                </div>
            </form>
        </div>

        <!-- Ticket Cards List -->
        <div class="flex-grow-1 p-3 d-flex flex-column gap-2" style="overflow-y: auto;">
            @forelse($tickets as $ticket)
            <a href="{{ url('/orders/complaints?ticket_id=' . $ticket['id'] . '&search=' . $search) }}" class="text-decoration-none text-dark">
                <div class="card p-3 border ticket-card {{ $selectedId == $ticket['id'] ? 'active' : '' }}" id="ticket-card-{{ $ticket['id'] }}">
                    <div class="d-flex justify-content-between align-items-start mb-1">
                        <span class="font-weight-bold text-dark" style="font-size: 14px;">{{ $ticket['customer'] }}</span>
                        <small class="text-muted" style="font-size: 11px;">{{ $ticket['time'] }}</small>
                    </div>
                    
                    <div class="d-flex align-items-center gap-1 mb-2">
                        <span class="text-danger font-weight-bold" style="font-size: 12px;">{{ $ticket['order_id'] }}</span>
                        <span class="text-secondary">•</span>
                        <span class="text-secondary text-truncate" style="font-size: 12px; font-weight: 500; max-width: 150px;">{{ $ticket['title'] }}</span>
                    </div>

                    <p class="text-secondary mb-2" style="font-size: 13px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;">
                        {{ $ticket['summary'] }}
                    </p>

                    <div class="d-flex justify-content-between align-items-center mt-2 pt-2 border-top">
                        <div class="d-flex align-items-center gap-1">
                            @if($ticket['priority'] == 'High')
                            <span class="rounded-circle bg-danger" style="width: 8px; height: 8px;"></span>
                            <span class="text-danger font-weight-bold" style="font-size: 11px;">High Priority</span>
                            @elseif($ticket['priority'] == 'Medium')
                            <span class="rounded-circle bg-warning" style="width: 8px; height: 8px;"></span>
                            <span class="text-warning font-weight-bold" style="font-size: 11px;">Medium Priority</span>
                            @else
                            <span class="rounded-circle bg-success" style="width: 8px; height: 8px;"></span>
                            <span class="text-success font-weight-bold" style="font-size: 11px;">Low Priority</span>
                            @endif
                        </div>
                        <span class="badge {{ $ticket['status'] === 'Resolved' ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger' }} py-1 px-2 rounded font-weight-bold list-status-badge" style="font-size: 10px;">{{ $ticket['status'] }}</span>
                    </div>
                </div>
            </a>
            @empty
            <div class="p-4 text-center text-secondary">
                <span class="material-symbols-outlined text-muted" style="font-size: 32px;">support_agent</span>
                <p class="mb-0 mt-1" style="font-size: 13px;">No tickets found.</p>
            </div>
            @endforelse
        </div>
    </div>

    <!-- Right Panel: Selected Ticket Details (65%) -->
    <div class="col-12 col-md-8 right-panel d-flex flex-column" id="rightComplaintsPanel">
        @if($activeTicket)
        <!-- Header -->
        <div class="p-3 border-bottom d-flex justify-content-between align-items-center bg-light">
            <div>
                <h3 class="h6 mb-1 font-weight-bold text-dark">{{ $activeTicket['title'] }}</h3>
                <div class="d-flex align-items-center gap-2">
                    <span class="badge {{ $activeTicket['priority'] === 'High' ? 'bg-danger-subtle text-danger' : 'bg-warning-subtle text-warning' }} font-weight-bold px-2 py-1" style="font-size: 11px;">{{ $activeTicket['priority'] }} Priority</span>
                    <span class="text-secondary" style="font-size: 12px;">Ticket ID: <strong>{{ $activeTicket['order_id'] }}</strong></span>
                </div>
            </div>
            <button class="btn btn-danger btn-sm px-3" id="resolveTicketBtn" onclick="resolveTicket({{ $activeTicket['id'] }})" style="background-color: var(--primary); border-color: var(--primary); font-size: 13px; border-radius: 8px;" {{ $activeTicket['status'] === 'Resolved' ? 'disabled' : '' }}>
                {{ $activeTicket['status'] === 'Resolved' ? 'Resolved' : 'Mark as Resolved' }}
            </button>
        </div>

        <!-- Scrollable content area -->
        <div class="flex-grow-1 p-3 d-flex flex-column gap-3" style="overflow-y: auto;" id="chatScrollArea">
            <!-- Customer info -->
            <div class="d-flex align-items-center gap-3 border-bottom pb-3 mb-2">
                <div class="rounded-circle bg-danger-subtle text-danger d-flex align-items-center justify-content-center font-weight-bold" style="width: 44px; height: 44px; justify-content: center; align-items: center; display: flex;">
                    {{ strtoupper(substr($activeTicket['customer'], 0, 2)) }}
                </div>
                <div>
                    <h4 class="h6 mb-0 font-weight-bold text-dark">{{ $activeTicket['customer'] }}</h4>
                    <small class="text-secondary">Assigned Customer Account | Priority Ticket Workspace</small>
                </div>
            </div>

            <!-- Ticket chat history -->
            <div class="d-flex flex-column flex-grow-1" id="chatBubbleHistory">
                @foreach($messages as $msg)
                    <div class="chat-bubble {{ $msg['sender'] === 'agent' ? 'agent' : 'customer' }}">
                        <p class="mb-1" style="font-size: 13px;">{{ $msg['text'] }}</p>
                        <small class="text-muted d-block text-end" style="font-size: 10px;">{{ $msg['time'] }}</small>
                    </div>
                @endforeach
            </div>
        </div>

        <!-- Chat Reply Box -->
        <div class="p-3 border-top bg-light">
            <form onsubmit="sendReply(event, {{ $activeTicket['id'] }})">
                <div class="input-group">
                    <input type="text" class="form-control" id="replyMessageInput" placeholder="Type a response to the customer..." required autocomplete="off" style="border-radius: 8px 0 0 8px;">
                    <button class="btn btn-danger px-4" type="submit" style="background-color: var(--primary); border-color: var(--primary); border-radius: 0 8px 8px 0;">
                        Send Reply
                    </button>
                </div>
            </form>
        </div>
        @else
        <div class="flex-grow-1 d-flex flex-column align-items-center justify-content-center text-secondary">
            <span class="material-symbols-outlined text-muted mb-2" style="font-size: 48px;">support_agent</span>
            <h5 class="h6">No Support Ticket Selected</h5>
            <small class="text-muted">Select a customer complaint from the list on the left to begin resolving issues.</small>
        </div>
        @endif
    </div>
</div>
@endsection

@section('extra-js')
<script>
    // Scroll chat to bottom on load
    const chatScroll = document.getElementById('chatScrollArea');
    if (chatScroll) {
        chatScroll.scrollTop = chatScroll.scrollHeight;
    }

    function sendReply(event, id) {
        event.preventDefault();
        const input = document.getElementById('replyMessageInput');
        const text = input.value.trim();
        if (!text) return;

        fetch(`/api/orders/complaints/${id}/reply`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({
                message: text
            })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                // Prepend/Append bubble to history
                const container = document.getElementById('chatBubbleHistory');
                container.innerHTML += `
                    <div class="chat-bubble agent">
                        <p class="mb-1" style="font-size: 13px;">${res.data.message}</p>
                        <small class="text-muted d-block text-end" style="font-size: 10px;">${res.data.time}</small>
                    </div>
                `;
                input.value = '';
                chatScroll.scrollTop = chatScroll.scrollHeight;
            }
        });
    }

    function resolveTicket(id) {
        if (!confirm('Are you sure you want to resolve this support ticket?')) return;

        fetch(`/api/orders/complaints/${id}/resolve`, {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            }
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                // Update header resolve button state
                const btn = document.getElementById('resolveTicketBtn');
                btn.textContent = 'Resolved';
                btn.disabled = true;

                // Update list badge status on the left panel
                const card = document.getElementById('ticket-card-' + id);
                if (card) {
                    const badge = card.querySelector('.list-status-badge');
                    badge.textContent = 'Resolved';
                    badge.className = 'badge bg-success-subtle text-success py-1 px-2 rounded font-weight-bold list-status-badge';
                }

                alert('Ticket status successfully updated to Resolved.');
            }
        });
    }
</script>
@endsection
