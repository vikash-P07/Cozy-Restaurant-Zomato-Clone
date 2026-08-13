<?php

require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use App\Models\Document;
use App\Models\DocumentHistory;
use App\Models\Restaurant;
use App\Models\DeliveryPartner;
use App\Models\User;
use App\Models\Notification;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

echo "=== SEEDING CENTRALIZED DOCUMENT VERIFICATION DEMO DATA ===\n\n";

DB::statement('SET FOREIGN_KEY_CHECKS=0;');
if (Schema::hasTable('document_histories')) {
    DB::table('document_histories')->truncate();
}
if (Schema::hasTable('documents')) {
    DB::table('documents')->truncate();
}
DB::statement('SET FOREIGN_KEY_CHECKS=1;');

$restaurant = Restaurant::first();
$rider = DeliveryPartner::first();
$admin = User::where('role', 'admin')->first() ?? User::first();

if (!$restaurant || !$rider) {
    echo "Error: Restaurant or Rider account not found. Please run seed_production_demo_dataset.php first.\n";
    exit(1);
}

// -----------------------------------------------------------------------------
// 1. RESTAURANT DOCUMENTS
// -----------------------------------------------------------------------------
$restaurantDocsData = [
    [
        'type' => 'fssai_license',
        'number' => '12345678901234',
        'url' => 'https://images.unsplash.com/photo-1584433144859-1fc3ab64a957?w=600',
        'status' => 'approved',
        'expiry' => now()->addYears(2),
        'remarks' => 'Valid 14-digit FSSAI License verified with authority portal.'
    ],
    [
        'type' => 'gst_certificate',
        'number' => '23AAAAA1234A1Z5',
        'url' => 'https://images.unsplash.com/photo-1554224155-8d04cb21cd6c?w=600',
        'status' => 'approved',
        'expiry' => now()->addYears(3),
        'remarks' => 'GST Registration certificate verified.'
    ],
    [
        'type' => 'owner_aadhaar',
        'number' => '9876-5432-1098',
        'url' => 'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?w=600',
        'status' => 'pending',
        'expiry' => null,
        'remarks' => 'Pending initial verification by Admin.'
    ],
    [
        'type' => 'owner_pan',
        'number' => 'ABCDE1234F',
        'url' => 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=600',
        'status' => 'rejected',
        'expiry' => null,
        'remarks' => 'Image is blurry. PAN number is unreadable.'
    ],
    [
        'type' => 'trade_license',
        'number' => 'TL-BPL-2026-99',
        'url' => 'https://images.unsplash.com/photo-1450133064473-71024230f91b?w=600',
        'status' => 'reupload_requested',
        'expiry' => now()->addMonths(6),
        'remarks' => 'Document corner is cropped. Please upload complete page.'
    ],
    [
        'type' => 'cancelled_cheque',
        'number' => 'CHQ-5010020',
        'url' => 'https://images.unsplash.com/photo-1559526324-4b87b5e36e44?w=600',
        'status' => 'resubmitted',
        'expiry' => null,
        'remarks' => 'User re-uploaded updated bank cheque scan.'
    ],
    [
        'type' => 'kitchen_photos',
        'number' => 'N/A',
        'url' => 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600',
        'status' => 'approved',
        'expiry' => null,
        'remarks' => 'Hygiene standards verified.'
    ]
];

foreach ($restaurantDocsData as $docData) {
    $doc = Document::create([
        'documentable_type' => Restaurant::class,
        'documentable_id' => $restaurant->id,
        'document_type' => $docData['type'],
        'document_number' => $docData['number'],
        'file_path' => $docData['url'],
        'file_name' => $docData['type'] . '.jpg',
        'mime_type' => 'image/jpeg',
        'file_size' => rand(150000, 850000),
        'status' => $docData['status'],
        'rejection_reason' => in_array($docData['status'], ['rejected', 'reupload_requested']) ? $docData['remarks'] : null,
        'expiry_date' => $docData['expiry'],
        'verified_by' => $docData['status'] === 'approved' ? $admin->id : null,
        'verified_at' => $docData['status'] === 'approved' ? now() : null,
    ]);

    // Add Audit History Log
    DocumentHistory::create([
        'document_id' => $doc->id,
        'old_file_path' => $docData['url'],
        'new_file_path' => $docData['url'],
        'status' => $docData['status'],
        'action' => $docData['status'] === 'resubmitted' ? 'resubmitted' : ($docData['status'] === 'approved' ? 'approved' : 'uploaded'),
        'remarks' => $docData['remarks'],
        'action_by_type' => $docData['status'] === 'approved' ? 'Admin' : 'Restaurant',
        'action_by_id' => $docData['status'] === 'approved' ? $admin->id : $restaurant->id,
    ]);
}

echo "✓ Created 7 Restaurant Verification Documents for Spice Garden Restaurant.\n";

// -----------------------------------------------------------------------------
// 2. DELIVERY PARTNER DOCUMENTS
// -----------------------------------------------------------------------------
$riderDocsData = [
    [
        'type' => 'driving_license',
        'number' => 'DL-MP04-2022001',
        'url' => 'https://images.unsplash.com/photo-1589829545856-d10d557cf95f?w=600',
        'status' => 'approved',
        'expiry' => now()->addYears(4),
        'remarks' => 'Valid Commercial Two-Wheeler Driving License verified.'
    ],
    [
        'type' => 'vehicle_rc',
        'number' => 'RC-MP04-20261234',
        'url' => 'https://images.unsplash.com/photo-1584433144859-1fc3ab64a957?w=600',
        'status' => 'approved',
        'expiry' => now()->addYears(5),
        'remarks' => 'Vehicle Registration Certificate verified.'
    ],
    [
        'type' => 'vehicle_insurance',
        'number' => 'INS-MP04-9876',
        'url' => 'https://images.unsplash.com/photo-1450133064473-71024230f91b?w=600',
        'status' => 'pending',
        'expiry' => now()->addMonths(11),
        'remarks' => 'Pending review of insurance validity.'
    ],
    [
        'type' => 'aadhaar_card',
        'number' => '9876 5432 1098',
        'url' => 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=600',
        'status' => 'resubmitted',
        'expiry' => null,
        'remarks' => 'Rider re-uploaded clear Aadhaar scan.'
    ],
    [
        'type' => 'pan_card',
        'number' => 'XYZPR9876K',
        'url' => 'https://images.unsplash.com/photo-1554224155-8d04cb21cd6c?w=600',
        'status' => 'rejected',
        'expiry' => null,
        'remarks' => 'Name mismatch with bank account details.'
    ],
    [
        'type' => 'selfie_verification',
        'number' => 'N/A',
        'url' => 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=600',
        'status' => 'approved',
        'expiry' => null,
        'remarks' => 'Live selfie facial match verified.'
    ]
];

foreach ($riderDocsData as $docData) {
    $doc = Document::create([
        'documentable_type' => DeliveryPartner::class,
        'documentable_id' => $rider->id,
        'document_type' => $docData['type'],
        'document_number' => $docData['number'],
        'file_path' => $docData['url'],
        'file_name' => $docData['type'] . '.jpg',
        'mime_type' => 'image/jpeg',
        'file_size' => rand(150000, 850000),
        'status' => $docData['status'],
        'rejection_reason' => in_array($docData['status'], ['rejected', 'reupload_requested']) ? $docData['remarks'] : null,
        'expiry_date' => $docData['expiry'],
        'verified_by' => $docData['status'] === 'approved' ? $admin->id : null,
        'verified_at' => $docData['status'] === 'approved' ? now() : null,
    ]);

    // Audit History
    DocumentHistory::create([
        'document_id' => $doc->id,
        'old_file_path' => $docData['url'],
        'new_file_path' => $docData['url'],
        'status' => $docData['status'],
        'action' => $docData['status'] === 'resubmitted' ? 'resubmitted' : ($docData['status'] === 'approved' ? 'approved' : 'uploaded'),
        'remarks' => $docData['remarks'],
        'action_by_type' => $docData['status'] === 'approved' ? 'Admin' : 'DeliveryPartner',
        'action_by_id' => $docData['status'] === 'approved' ? $admin->id : $rider->id,
    ]);
}

echo "✓ Created 6 Delivery Partner Verification Documents for Rohit Yadav.\n";
echo "\n=== CENTRALIZED DOCUMENT VERIFICATION SEEDING COMPLETED SUCCESSFULLY ===\n";
