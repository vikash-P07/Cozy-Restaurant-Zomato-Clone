<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Restaurant;
use Illuminate\Http\Request;

class RestaurantApprovalApiController extends Controller
{
    public function updateDocumentStatus(Request $request, $id)
    {
        $restaurant = Restaurant::findOrFail($id);

        $request->validate([
            'document_type' => 'required|in:fssai,gst,pan,bank',
            'status' => 'required|in:Approved,Rejected'
        ]);

        $col = $request->document_type . '_status';
        $restaurant->$col = $request->status;
        $restaurant->save();

        return response()->json([
            'status' => 'success',
            'message' => ucfirst($request->document_type) . ' status updated to ' . $request->status,
            'data' => [
                'document_type' => $request->document_type,
                'status' => $request->status
            ]
        ], 200);
    }

    public function decide(Request $request, $id)
    {
        $restaurant = Restaurant::findOrFail($id);

        $request->validate([
            'status' => 'required|in:Active,Rejected',
            'rejection_reason' => 'nullable|string'
        ]);

        $prevStatus = $restaurant->status;
        $restaurant->status = $request->status;
        $restaurant->save();

        // Log history
        $history = json_decode($restaurant->status_history ?: '[]', true);
        $history[] = [
            'admin_id' => 1, // Mock super admin
            'admin_name' => 'Admin Profile (Super Admin)',
            'date' => now()->format('Y-m-d H:i:s'),
            'previous_status' => $prevStatus,
            'new_status' => $request->status,
            'reason' => $request->status === 'Active' ? 'KYC documents approved' : ($request->rejection_reason ?? 'Rejected by Administrator')
        ];
        $restaurant->status_history = json_encode($history);
        $restaurant->save();

        return response()->json([
            'status' => 'success',
            'message' => 'Restaurant approval decision saved successfully as ' . $request->status,
            'redirect' => '/approval/queue'
        ], 200);
    }

    public function toggleStatus(Request $request, $id)
    {
        $restaurant = Restaurant::findOrFail($id);

        $request->validate([
            'status' => 'required|in:Active,Suspended',
            'reason' => 'required|string'
        ]);

        $prevStatus = $restaurant->status;
        $restaurant->status = $request->status;
        $restaurant->save();

        // Log history
        $history = json_decode($restaurant->status_history ?: '[]', true);
        $history[] = [
            'admin_id' => 1,
            'admin_name' => 'Admin Profile (Super Admin)',
            'date' => now()->format('Y-m-d H:i:s'),
            'previous_status' => $prevStatus,
            'new_status' => $request->status,
            'reason' => $request->reason
        ];
        $restaurant->status_history = json_encode($history);
        $restaurant->save();

        return response()->json([
            'status' => 'success',
            'message' => 'Restaurant status updated to ' . $request->status,
            'status_history' => $history
        ], 200);
    }
}
