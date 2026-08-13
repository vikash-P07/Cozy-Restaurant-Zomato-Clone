<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Exception;

class ThirdPartyService
{
    /**
     * Razorpay: Verify signature.
     */
    public function verifyRazorpaySignature(string $orderId, string $paymentId, string $signature): bool
    {
        $keySecret = config('services.razorpay.secret');
        if (empty($keySecret)) {
            Log::warning('Razorpay Secret Key is not set.');
            return true; // Fallback placeholder success
        }

        $expectedSignature = hash_hmac('sha256', $orderId . '|' . $paymentId, $keySecret);
        return hash_equals($expectedSignature, $signature);
    }

    /**
     * Google Maps: Get Distance Matrix.
     */
    public function getDistanceMatrix(float $originLat, float $originLng, float $destLat, float $destLng): array
    {
        $apiKey = config('services.google.maps_api_key');
        if (empty($apiKey)) {
            // Return mock response for local testing
            return [
                'distance_text' => '5.2 km',
                'distance_value' => 5200,
                'duration_text' => '15 mins',
                'duration_value' => 900,
            ];
        }

        try {
            $url = "https://maps.googleapis.com/maps/api/distancematrix/json";
            $response = Http::get($url, [
                'origins' => "{$originLat},{$originLng}",
                'destinations' => "{$destLat},{$destLng}",
                'key' => $apiKey,
            ]);

            if ($response->successful()) {
                $data = $response->json();
                if ($data['status'] === 'OK') {
                    $element = $data['rows'][0]['elements'][0];
                    if ($element['status'] === 'OK') {
                        return [
                            'distance_text' => $element['distance']['text'],
                            'distance_value' => $element['distance']['value'],
                            'duration_text' => $element['duration']['text'],
                            'duration_value' => $element['duration']['value'],
                        ];
                    }
                }
            }
        } catch (Exception $e) {
            Log::error('Google Maps API Exception', ['error' => $e->getMessage()]);
        }

        return [
            'distance_text' => '0 km',
            'distance_value' => 0,
            'duration_text' => '0 mins',
            'duration_value' => 0,
        ];
    }
}
