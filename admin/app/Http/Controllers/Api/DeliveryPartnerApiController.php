<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\DeliveryPartner;
use Illuminate\Http\Request;

class DeliveryPartnerApiController extends Controller
{
    public function updateKycDocStatus(Request $request, $id)
    {
        $partner = DeliveryPartner::findOrFail($id);

        $request->validate([
            'document_type' => 'required|in:aadhaar,license,rc',
            'status' => 'required|in:Approved,Rejected'
        ]);

        $col = $request->document_type . '_status';
        $partner->$col = $request->status;
        $partner->save();

        return response()->json([
            'status' => 'success',
            'message' => ucfirst($request->document_type) . ' status updated to ' . $request->status,
            'data' => [
                'document_type' => $request->document_type,
                'status' => $request->status
            ]
        ], 200);
    }

    public function kycDecide(Request $request, $id)
    {
        $partner = DeliveryPartner::findOrFail($id);

        $request->validate([
            'status' => 'required|in:Approved,Flagged',
            'reason' => 'nullable|string'
        ]);

        $partner->kyc_status = $request->status;
        if ($request->status === 'Flagged') {
            $partner->status = 'Suspended';
        } else {
            $partner->status = 'Active';
        }
        $partner->save();

        return response()->json([
            'status' => 'success',
            'message' => 'Partner KYC decision saved as ' . $request->status,
            'redirect' => '/delivery/queue'
        ], 200);
    }

    public function verifyVehicle(Request $request, $id)
    {
        $partner = DeliveryPartner::findOrFail($id);

        $request->validate([
            'verified' => 'required|boolean',
            'reason' => 'nullable|string'
        ]);

        $partner->vehicle_verified = $request->verified;
        $partner->flag_reason = $request->verified ? null : $request->reason;
        $partner->save();

        return response()->json([
            'status' => 'success',
            'message' => $request->verified ? 'Vehicle details approved successfully!' : 'Vehicle details flagged with issue.',
            'vehicle_verified' => $partner->vehicle_verified,
            'flag_reason' => $partner->flag_reason
        ], 200);
    }

    public function processPayout(Request $request, $id)
    {
        $partner = DeliveryPartner::findOrFail($id);
        $partner->payout_status = 'Paid';
        $partner->save();

        return response()->json([
            'status' => 'success',
            'message' => 'Payout processed successfully for ' . $partner->name,
            'payout_status' => 'Paid'
        ], 200);
    }

    public function processPayoutBulk(Request $request)
    {
        DeliveryPartner::where('payout_status', 'Pending')->update(['payout_status' => 'Paid']);

        return response()->json([
            'status' => 'success',
            'message' => 'All pending payouts processed successfully in bulk!'
        ], 200);
    }
}
