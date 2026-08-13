<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Order;
use Illuminate\Http\Request;

class OrderApiController extends Controller
{
    public function getActiveTracking(Request $request)
    {
        $activeOrders = Order::whereIn('status', ['Preparing', 'Picked up', 'On the way'])
            ->get()
            ->map(function ($o) {
                return [
                    'id' => $o->id,
                    'order_code' => $o->order_code,
                    'customer' => $o->customer_name,
                    'restaurant' => $o->restaurant_name,
                    'status' => $o->status,
                    'partner' => $o->delivery_partner_name ?: 'Assigning partner...',
                    'eta' => $o->eta ?: '25 mins',
                    'latitude' => $o->latitude ?: 19.1196, // Defaults for Mumbai Andheri
                    'longitude' => $o->longitude ?: 72.8464
                ];
            });

        return response()->json([
            'status' => 'success',
            'data' => $activeOrders
        ], 200);
    }

    public function decideRefund(Request $request, $id)
    {
        $order = Order::findOrFail($id);

        $request->validate([
            'status' => 'required|in:Approved,Rejected',
            'reason' => 'nullable|string'
        ]);

        if ($request->status === 'Approved') {
            $order->refund_status = 'Approved';
            $order->refund_amount = $order->amount;
            $order->save();

            // Try to credit user wallet if it exists
            $user = $order->customer;
            if ($user && $user->wallet) {
                $wallet = $user->wallet;
                $wallet->balance += $order->amount;
                $wallet->save();
            }
        } else {
            $order->refund_status = 'Rejected';
            $order->refund_reason = $request->reason ?: 'Refund request rejected by admin.';
            $order->save();
        }

        return response()->json([
            'status' => 'success',
            'message' => 'Refund request ' . strtolower($request->status) . ' successfully.',
            'data' => [
                'refund_status' => $order->refund_status,
                'refund_amount' => $order->refund_amount
            ]
        ], 200);
    }

    public function getComplaintDetails($id)
    {
        $complaint = \Illuminate\Support\Facades\DB::table('complaints')->where('id', $id)->first();
        if (!$complaint) {
            return response()->json(['status' => 'error', 'message' => 'Ticket not found'], 404);
        }

        $messages = \Illuminate\Support\Facades\DB::table('complaint_messages')
            ->where('complaint_id', $id)
            ->orderBy('created_at', 'asc')
            ->get()
            ->map(function($msg) {
                return [
                    'id' => $msg->id,
                    'sender' => $msg->sender,
                    'message' => $msg->message,
                    'time' => date('M d, Y H:i A', strtotime($msg->created_at))
                ];
            });

        return response()->json([
            'status' => 'success',
            'data' => [
                'complaint' => $complaint,
                'messages' => $messages
            ]
        ], 200);
    }

    public function postComplaintReply(Request $request, $id)
    {
        $request->validate([
            'message' => 'required|string'
        ]);

        $complaint = \Illuminate\Support\Facades\DB::table('complaints')->where('id', $id)->first();
        if (!$complaint) {
            return response()->json(['status' => 'error', 'message' => 'Ticket not found'], 404);
        }

        $msgId = \Illuminate\Support\Facades\DB::table('complaint_messages')->insertGetId([
            'complaint_id' => $id,
            'sender' => 'Admin',
            'message' => $request->message,
            'created_at' => now(),
            'updated_at' => now()
        ]);

        $message = \Illuminate\Support\Facades\DB::table('complaint_messages')->where('id', $msgId)->first();

        return response()->json([
            'status' => 'success',
            'message' => 'Reply posted successfully',
            'data' => [
                'id' => $message->id,
                'sender' => $message->sender,
                'message' => $message->message,
                'time' => date('M d, Y H:i A', strtotime($message->created_at))
            ]
        ], 200);
    }

    public function resolveComplaint($id)
    {
        $complaint = \Illuminate\Support\Facades\DB::table('complaints')->where('id', $id)->first();
        if (!$complaint) {
            return response()->json(['status' => 'error', 'message' => 'Ticket not found'], 404);
        }

        \Illuminate\Support\Facades\DB::table('complaints')->where('id', $id)->update([
            'status' => 'Resolved',
            'updated_at' => now()
        ]);

        return response()->json([
            'status' => 'success',
            'message' => 'Ticket marked as Resolved successfully'
        ], 200);
    }
}
