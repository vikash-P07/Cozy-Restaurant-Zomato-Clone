<?php

namespace App\Http\Controllers;

use App\Models\DeliveryPartner;
use Illuminate\Http\Request;

class DeliveryPartnerController extends Controller
{
    public function queue(Request $request)
    {
        $activeTab = $request->get('tab', 'pending');

        $statusMap = [
            'pending' => 'Pending',
            'approved' => 'Approved',
            'rejected' => 'Flagged'
        ];

        $dbStatus = $statusMap[$activeTab] ?? 'Pending';
        $partners = DeliveryPartner::where('kyc_status', $dbStatus)->get();

        $counts = [
            'pending' => DeliveryPartner::where('kyc_status', 'Pending')->count(),
            'approved' => DeliveryPartner::where('kyc_status', 'Approved')->count(),
            'rejected' => DeliveryPartner::where('kyc_status', 'Flagged')->count(),
        ];

        return view('delivery.queue', compact('partners', 'activeTab', 'counts'));
    }

    public function kyc(Request $request, $id)
    {
        $partner = DeliveryPartner::findOrFail($id);

        $partner->phone = $partner->phone ?: '+91 98210 99999';
        $partner->email = $partner->email ?: strtolower(str_replace(' ', '.', $partner->name)) . '@example.com';
        $partner->address = '45, Station Road, Bandra East, Mumbai - 400051';
        $partner->vehicle_type = ucfirst($partner->vehicle_type);
        $partner->vehicle_reg = $partner->vehicle_number ?: 'MH-02-EE-8921';
        $partner->vehicle_model = 'Bajaj Pulsar 150 (Black)';
        $partner->license_no = $partner->driving_license ?: 'DL-MH02-20182736450';
        
        $bankDetails = [
            'account_holder' => $partner->name,
            'account_number' => '50100482938210',
            'bank_name' => 'State Bank of India',
            'ifsc' => 'SBIN0000290'
        ];

        return view('delivery.kyc', compact('partner', 'bankDetails'));
    }

    public function vehicles(Request $request)
    {
        $status = $request->get('status');
        $city = $request->get('city');

        $query = DeliveryPartner::query();
        
        if ($status && $status !== 'all') {
            $query->where('status', $status);
        }

        $partners = $query->get()->map(function ($partner) {
            $partner->phone = $partner->phone ?: '+91 99338 55555';
            $partner->reg_number = $partner->vehicle_number ?: 'MH-02-AB-1234';
            $partner->insurance_status = ucfirst($partner->insurance_status);
            $partner->verification_status = $partner->vehicle_verified ? 'Verified' : 'Pending';
            return $partner;
        });

        return view('delivery.vehicles', compact('partners', 'status', 'city'));
    }

    public function earnings(Request $request)
    {
        $partners = DeliveryPartner::withCount(['orders as deliveries' => function($q) {
            $q->where('status', 'Delivered');
        }])->get()->map(function ($partner) {
            // Recalculate total if they have deliveries
            $deliveries = $partner->deliveries;
            if ($deliveries > 0 && $partner->total_earnings == 0) {
                $partner->base_pay = $deliveries * 40.00;
                $partner->incentives = $deliveries > 5 ? 150.00 : 0.00;
                $partner->deductions = 0.00;
                $partner->total_earnings = $partner->base_pay + $partner->incentives - $partner->deductions;
                $partner->save();
            }
            return $partner;
        });

        $totalPaid = $partners->where('payout_status', 'Paid')->sum('total_earnings');
        $totalPending = $partners->where('payout_status', 'Pending')->sum('total_earnings');
        $avgEarning = $partners->avg('total_earnings') ?: 0.00;

        return view('delivery.earnings', compact('partners', 'totalPaid', 'totalPending', 'avgEarning'));
    }
}
