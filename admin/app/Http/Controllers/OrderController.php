<?php

namespace App\Http\Controllers;

use App\Models\Order;
use Illuminate\Http\Request;

class OrderController extends Controller
{
    public function tracking(Request $request)
    {
        $city = $request->get('city', 'Mumbai');
        $status = $request->get('status', 'All');

        $query = Order::whereIn('status', ['Preparing', 'Picked up', 'On the way']);

        if ($city && $city !== 'All') {
            $query->where('city', $city);
        }

        if ($status !== 'All') {
            $query->where('status', $status);
        }

        $activeOrders = $query->get()->map(function ($o) {
            return [
                'id' => '#' . $o->order_code,
                'customer' => $o->customer_name,
                'restaurant' => $o->restaurant_name,
                'status' => $o->status,
                'partner' => $o->delivery_partner_name ?: 'Assigning...',
                'eta' => $o->eta
            ];
        })->toArray();

        return view('orders.tracking', compact('activeOrders', 'city', 'status'));
    }

    public function refunds(Request $request)
    {
        $refundRequests = Order::where('refund_status', '!=', 'None')->get()->map(function ($o) {
            return [
                'id' => $o->id,
                'order_id' => '#' . $o->order_code,
                'customer' => $o->customer_name,
                'amount' => (float)$o->amount,
                'reason' => $o->refund_reason ?: 'Food quality was unacceptable.',
                'date' => $o->created_at ? $o->created_at->toDateString() : now()->toDateString(),
                'status' => $o->refund_status
            ];
        })->toArray();

        if (empty($refundRequests)) {
            $refundRequests = [
                [
                    'order_id' => '#ORD-9021',
                    'customer' => 'Sarah Jenkins',
                    'amount' => 45.50,
                    'reason' => 'Delivered food was completely cold.',
                    'date' => now()->toDateString(),
                    'status' => 'Pending'
                ]
            ];
        }

        $totalRequests = count($refundRequests);
        $totalRefunded = Order::where('refund_status', 'Approved')->sum('refund_amount');
        $pendingAmount = Order::where('refund_status', 'Pending')->sum('refund_amount');

        return view('orders.refunds', compact('refundRequests', 'totalRequests', 'totalRefunded', 'pendingAmount'));
    }

    public function cancellations(Request $request)
    {
        $filter = $request->get('filter', 'All');

        $cancelledOrders = Order::where('status', 'Cancelled')->get()->map(function ($o) {
            $cancelledByOptions = ['Customer', 'Restaurant', 'Admin'];
            $cancelledBy = $cancelledByOptions[$o->id % 3];
            return [
                'order_id' => '#' . $o->order_code,
                'customer' => $o->customer_name,
                'restaurant' => $o->restaurant_name,
                'cancelled_by' => $cancelledBy,
                'reason' => $o->refund_reason ?: 'Change of mind / incorrect address.',
                'amount' => (float)$o->amount,
                'date' => $o->created_at ? $o->created_at->toDateString() : now()->toDateString()
            ];
        });

        if ($filter !== 'All') {
            $cancelledOrders = $cancelledOrders->filter(function ($c) use ($filter) {
                return $c['cancelled_by'] === $filter;
            });
        }

        $cancellationRate = round((Order::where('status', 'Cancelled')->count() / (Order::count() ?: 1)) * 100, 1);

        return view('orders.cancellations', compact('cancelledOrders', 'filter', 'cancellationRate'));
    }

    public function complaints(Request $request)
    {
        $search = $request->get('search', '');
        $selectedId = $request->get('ticket_id', '');

        $query = \Illuminate\Support\Facades\DB::table('complaints');
        
        if ($search) {
            $query->where(function($q) use ($search) {
                $q->where('customer_name', 'like', "%{$search}%")
                  ->orWhere('subject', 'like', "%{$search}%");
            });
        }

        $dbComplaints = $query->orderBy('created_at', 'desc')->get();

        $tickets = $dbComplaints->map(function($c) {
            return [
                'id' => (string)$c->id,
                'order_id' => '#ORD-' . (1000 + $c->id),
                'customer' => $c->customer_name,
                'title' => $c->subject,
                'summary' => $c->description,
                'priority' => $c->priority,
                'status' => $c->status,
                'time' => date('M d, Y', strtotime($c->created_at))
            ];
        })->toArray();

        $activeTicket = null;
        $messages = [];

        if (!empty($tickets)) {
            $targetId = $selectedId ?: $tickets[0]['id'];
            $activeTicket = collect($tickets)->firstWhere('id', $targetId) ?? $tickets[0];

            // Load messages
            $dbMessages = \Illuminate\Support\Facades\DB::table('complaint_messages')
                ->where('complaint_id', $activeTicket['id'])
                ->orderBy('created_at', 'asc')
                ->get();

            foreach ($dbMessages as $msg) {
                $messages[] = [
                    'sender' => strtolower($msg->sender) === 'admin' ? 'agent' : 'customer',
                    'text' => $msg->message,
                    'time' => date('H:i A', strtotime($msg->created_at))
                ];
            }
        }

        return view('orders.complaints', compact('tickets', 'activeTicket', 'messages', 'search', 'selectedId'));
    }

    public function overall(Request $request)
    {
        $status = $request->get('status', 'Delivered');

        $query = Order::query();
        if ($status === 'Cancelled') {
            $query->where('status', 'Cancelled');
        } else {
            $query->where('status', 'Delivered');
        }

        $orders = $query->orderBy('created_at', 'desc')->get()->groupBy(function($item) {
            return $item->created_at ? $item->created_at->format('M d, Y') : now()->format('M d, Y');
        });

        return view('orders.overall', compact('orders', 'status'));
    }
}
