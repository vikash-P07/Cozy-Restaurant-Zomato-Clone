<?php

namespace App\Http\Controllers;

use App\Models\Document;
use App\Models\Restaurant;
use App\Models\DeliveryPartner;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;

class DocumentVerificationController extends Controller
{
    public function index(Request $request)
    {
        $today = Carbon::today();
        $thirtyDays = Carbon::today()->addDays(30);

        // Stats summary
        $pendingCount = Document::whereIn('status', ['pending', 'under_review', 'resubmitted'])->count();
        $approvedCount = Document::where('status', 'approved')->count();
        $rejectedCount = Document::where('status', 'rejected')->count();
        $reuploadCount = Document::where('status', 'reupload_requested')->count();
        $expiringCount = Document::whereNotNull('expiry_date')
            ->whereBetween('expiry_date', [$today, $thirtyDays])
            ->count();
        $todaysUploadsCount = Document::whereDate('created_at', $today)->count();
        $totalCount = Document::count();

        return view('verification.index', compact(
            'pendingCount',
            'approvedCount',
            'rejectedCount',
            'reuploadCount',
            'expiringCount',
            'todaysUploadsCount',
            'totalCount'
        ));
    }
}
