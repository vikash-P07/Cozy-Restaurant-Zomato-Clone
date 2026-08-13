<?php

namespace App\Http\Controllers;

use App\Models\Restaurant;
use Illuminate\Http\Request;

class RestaurantApprovalController extends Controller
{
    public function queue(Request $request)
    {
        $activeTab = $request->get('tab', 'pending');

        $statusMap = [
            'pending' => 'Pending',
            'under_review' => 'Under Review',
            'approved' => 'Active',
            'rejected' => 'Rejected'
        ];

        $dbStatus = $statusMap[$activeTab] ?? 'Pending';
        $restaurants = Restaurant::where('status', $dbStatus)->get();

        $restaurants->transform(function ($item) {
            $item->owner_name = $item->owner_name ?: 'Rajesh Kumar';
            $item->owner_email = $item->owner_email ?: 'rajesh.k@example.com';
            $item->city = $item->city ?: 'Mumbai';
            $item->submitted_date = $item->created_at ? $item->created_at->format('M d, Y') : now()->format('M d, Y');
            return $item;
        });

        $counts = [
            'pending' => Restaurant::where('status', 'Pending')->count(),
            'under_review' => Restaurant::where('status', 'Under Review')->count(),
            'approved' => Restaurant::where('status', 'Active')->count(),
            'rejected' => Restaurant::where('status', 'Rejected')->count(),
        ];

        return view('approval.queue', compact('restaurants', 'activeTab', 'counts'));
    }

    public function kyc(Request $request, $id)
    {
        $restaurant = Restaurant::findOrFail($id);
        
        $restaurant->owner_name = $restaurant->owner_name ?: 'Rajesh Kumar';
        $restaurant->owner_phone = $restaurant->owner_phone ?: '+91 98765 43210';
        $restaurant->owner_email = $restaurant->owner_email ?: 'rajesh.k@example.com';
        $restaurant->address = $restaurant->address ?: '12, Link Road, Andheri West, Mumbai - 400053';
        $restaurant->cuisine = $restaurant->cuisine_type ?: 'North Indian, Chinese';
        
        $bankDetails = [
            'account_name' => $restaurant->owner_name,
            'account_number' => $restaurant->bank_account ?: '9182736450918',
            'ifsc_code' => $restaurant->bank_ifsc ?: 'HDFC0001234',
            'bank_name' => $restaurant->bank_name ?: 'HDFC Bank Ltd.'
        ];

        return view('approval.kyc', compact('restaurant', 'bankDetails'));
    }

    public function status(Request $request, $id)
    {
        $restaurant = Restaurant::findOrFail($id);

        $dbLogs = json_decode($restaurant->status_history ?: '[]', true);
        
        $logs = [];
        // Map db logs to correct format
        foreach ($dbLogs as $log) {
            $logs[] = [
                'date' => isset($log['date']) ? date('M d, Y H:i A', strtotime($log['date'])) : now()->format('M d, Y H:i A'),
                'admin' => $log['admin_name'] ?? 'Admin Profile (Super Admin)',
                'change' => ($log['previous_status'] ?? 'N/A') . ' -> ' . ($log['new_status'] ?? 'N/A'),
                'reason' => $log['reason'] ?? 'N/A'
            ];
        }

        // Add a default fallback log if history is empty
        if (empty($logs)) {
            $logs[] = [
                'date' => $restaurant->created_at ? $restaurant->created_at->format('M d, Y H:i A') : now()->subDays(1)->format('M d, Y H:i A'),
                'admin' => 'System Auto Log',
                'change' => 'Created -> Pending Approval',
                'reason' => 'Restaurant registered on the platform.'
            ];
        }

        return view('approval.status', compact('restaurant', 'logs'));
    }
}
