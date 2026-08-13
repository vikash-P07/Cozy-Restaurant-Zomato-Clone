<?php
require __DIR__ . '/vendor/autoload.php';
$app = require_once __DIR__ . '/bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

$controller = app(\App\Http\Controllers\Api\UserApiController::class);

$customerProfile = $controller->getCustomerProfile(2);
echo "Customer Profile Output:\n" . json_encode($customerProfile->getData(), JSON_PRETTY_PRINT) . "\n\n";

$riderProfile = $controller->getDeliveryPartnerProfile(1);
echo "Delivery Partner Profile Output:\n" . json_encode($riderProfile->getData(), JSON_PRETTY_PRINT) . "\n\n";
