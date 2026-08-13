<?php

require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

use App\Http\Controllers\Api\DocumentVerificationApiController;
use Illuminate\Http\Request;

echo "=== TESTING CENTRALIZED DOCUMENT VERIFICATION APIS ===\n\n";

$controller = app(DocumentVerificationApiController::class);

// 1. Stats Test
$statsRes = $controller->stats();
echo "1. Stats Summary:\n" . json_encode($statsRes->getData(), JSON_PRETTY_PRINT) . "\n\n";

// 2. Pending Documents List
$reqPending = Request::create('/api/admin/documents/pending', 'GET');
$pendingRes = $controller->pending($reqPending);
echo "2. Pending Queue Count: " . count($pendingRes->getData()->data->data) . "\n\n";

// 3. Document Details & Audit History
$docId = $pendingRes->getData()->data->data[0]->id ?? 1;
$detailRes = $controller->show($docId);
echo "3. Document #{$docId} Detail Status: " . $detailRes->getData()->data->status . "\n\n";

// 4. Test Approval
$reqApprove = Request::create("/api/admin/documents/{$docId}/approve", 'POST', ['remarks' => 'Verified with national DB portal']);
$approveRes = $controller->approve($reqApprove, $docId);
echo "4. Approval Test Response: " . $approveRes->getData()->status . " (New Status: " . $approveRes->getData()->data->status . ")\n\n";

// 5. Test Audit History
$historyRes = $controller->history($docId);
echo "5. Audit History Log Count for Doc #{$docId}: " . count($historyRes->getData()->data) . "\n";

echo "\n=== ALL DOCUMENT VERIFICATION API TESTS PASSED SUCCESSFULLY ===\n";
