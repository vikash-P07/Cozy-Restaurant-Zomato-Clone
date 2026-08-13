<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\Restaurant;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

class RestaurantEarningsApiController extends Controller
{
    private function getRestaurant(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            abort(response()->json(['success' => false, 'message' => 'Unauthorized'], 401));
        }
        return $restaurant;
    }

    /**
     * GET /api/restaurant/earnings/dashboard
     */
    public function dashboard(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $restaurantId = $restaurant->id;
        $commRate = (float)($restaurant->commission_rate ?? 12.00);

        // Date ranges
        $todayStart = Carbon::today();
        $todayEnd = Carbon::today()->endOfDay();

        $weekStart = Carbon::now()->startOfWeek();
        $weekEnd = Carbon::now()->endOfWeek();

        $monthStart = Carbon::now()->startOfMonth();
        $monthEnd = Carbon::now()->endOfMonth();

        // Query helper
        $baseQuery = Order::where('restaurant_id', $restaurantId)->where('status', Order::STATUS_DELIVERED);

        // Earnings sums (Gross subtotal sales)
        $todayGross = (float)($baseQuery->clone()->whereBetween('created_at', [$todayStart, $todayEnd])->sum('subtotal'));
        $weekGross = (float)($baseQuery->clone()->whereBetween('created_at', [$weekStart, $weekEnd])->sum('subtotal'));
        $monthGross = (float)($baseQuery->clone()->whereBetween('created_at', [$monthStart, $monthEnd])->sum('subtotal'));
        $lifetimeGross = (float)($baseQuery->clone()->sum('subtotal'));

        // Order count & AOV
        $completedCount = $baseQuery->clone()->count();
        $avgOrderValue = $completedCount > 0 ? ($lifetimeGross / $completedCount) : 0.00;

        // Calculations
        $commissionRateDecimal = $commRate / 100.0;

        $todayCommission = $todayGross * $commissionRateDecimal;
        $todayGst = $todayCommission * 0.18;
        $todayNet = $todayGross - $todayCommission - $todayGst;

        $weekCommission = $weekGross * $commissionRateDecimal;
        $weekGst = $weekCommission * 0.18;
        $weekNet = $weekGross - $weekCommission - $weekGst;

        $monthCommission = $monthGross * $commissionRateDecimal;
        $monthGst = $monthCommission * 0.18;
        $monthNet = $monthGross - $monthCommission - $monthGst;

        $lifetimeCommission = $lifetimeGross * $commissionRateDecimal;
        $lifetimeGst = $lifetimeCommission * 0.18;
        $lifetimeNet = $lifetimeGross - $lifetimeCommission - $lifetimeGst;

        return response()->json([
            'success' => true,
            'message' => 'Earnings dashboard metrics loaded',
            'data' => [
                'today' => [
                    'gross' => $todayGross,
                    'commission' => $todayCommission,
                    'gst' => $todayGst,
                    'net' => $todayNet
                ],
                'weekly' => [
                    'gross' => $weekGross,
                    'commission' => $weekCommission,
                    'gst' => $weekGst,
                    'net' => $weekNet
                ],
                'monthly' => [
                    'gross' => $monthGross,
                    'commission' => $monthCommission,
                    'gst' => $monthGst,
                    'net' => $monthNet
                ],
                'lifetime' => [
                    'gross' => $lifetimeGross,
                    'commission' => $lifetimeCommission,
                    'gst' => $lifetimeGst,
                    'net' => $lifetimeNet
                ],
                'metrics' => [
                    'completed_orders' => $completedCount,
                    'average_order_value' => round($avgOrderValue, 2)
                ]
            ]
        ]);
    }

    /**
     * GET /api/restaurant/earnings/history
     */
    public function history(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $restaurantId = $restaurant->id;
        $commRate = (float)($restaurant->commission_rate ?? 12.00);

        $limit = $request->query('limit', 15);

        // Fetch completed orders
        $orders = Order::where('restaurant_id', $restaurantId)
            ->where('status', Order::STATUS_DELIVERED)
            ->orderBy('id', 'desc')
            ->paginate($limit);

        $items = collect($orders->items())->map(function($order) use ($commRate) {
            $gross = (float)$order->subtotal;
            $commission = $gross * ($commRate / 100.0);
            $gst = $commission * 0.18;
            $net = $gross - $commission - $gst;

            return [
                'id' => $order->id,
                'order_code' => $order->order_code,
                'amount' => (float)$order->amount,
                'subtotal' => $gross,
                'commission' => round($commission, 2),
                'gst' => round($gst, 2),
                'net' => round($net, 2),
                'status' => 'Settled',
                'created_at' => $order->created_at->toDateTimeString()
            ];
        });

        return response()->json([
            'success' => true,
            'message' => 'Earnings history loaded',
            'data' => [
                'items' => $items,
                'total' => $orders->total(),
                'current_page' => $orders->currentPage(),
                'last_page' => $orders->lastPage()
            ]
        ]);
    }

    /**
     * GET /api/restaurant/settlements
     */
    public function settlements(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $restaurantId = $restaurant->id;
        $commRate = (float)($restaurant->commission_rate ?? 12.00);

        // Create weekly settlement mock items dynamically based on past orders
        $orders = Order::where('restaurant_id', $restaurantId)
            ->where('status', Order::STATUS_DELIVERED)
            ->orderBy('created_at', 'desc')
            ->get();

        $grouped = $orders->groupBy(function($order) {
            return $order->created_at->format('o-W'); // Year-WeekNumber group
        });

        $settlements = [];
        $index = 1001;

        foreach ($grouped as $week => $weekOrders) {
            $gross = $weekOrders->sum('subtotal');
            $commission = $gross * ($commRate / 100.0);
            $gst = $commission * 0.18;
            $net = $gross - $commission - $gst;

            // Date range of the week
            $firstOrderDate = $weekOrders->last()->created_at; // last because ordered desc
            $settleDate = $firstOrderDate->clone()->endOfWeek();

            $settlements[] = [
                'id' => $index++,
                'settlement_code' => 'SET-' . $week,
                'settlement_date' => $settleDate->toDateString(),
                'gross_amount' => round($gross, 2),
                'commission' => round($commission, 2),
                'gst' => round($gst, 2),
                'net_amount' => round($net, 2),
                'status' => $settleDate->isPast() ? 'Paid' : 'Pending',
                'type' => 'Weekly Direct Deposit',
                'orders_count' => $weekOrders->count()
            ];
        }

        return response()->json([
            'success' => true,
            'message' => 'Settlements loaded',
            'data' => [
                'settlements' => $settlements,
                'next_settlement_date' => Carbon::now()->next(Carbon::MONDAY)->toDateString()
            ]
        ]);
    }

    /**
     * GET /api/restaurant/transactions
     */
    public function transactions(Request $request)
    {
        return $this->history($request);
    }

    /**
     * GET /api/restaurant/commission
     */
    public function commission(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        return response()->json([
            'success' => true,
            'message' => 'Commission settings loaded',
            'data' => [
                'commission_rate' => (float)($restaurant->commission_rate ?? 12.00),
                'gst_rate' => 18.00,
                'packaging_charge_default' => 20.00,
                'delivery_charge_default' => 30.00
            ]
        ]);
    }

    /**
     * GET /api/restaurant/invoice/{id}
     */
    public function invoice(Request $request, $id)
    {
        // Output a clean PDF header mock to trigger file download/view
        $pdfContent = "%PDF-1.4\n1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << >> /Contents 4 0 R >>\nendobj\n4 0 obj\n<< /Length 50 >>\nstream\nBT /F1 24 Tf 50 700 Td (COZY Settlement Invoice #{$id}) Tj ET\nendstream\nendobj\nxref\n0 5\n0000000000 65535 f\n0000000009 00000 n\n0000000056 00000 n\n0000000111 00000 n\n0000000212 00000 n\ntrailer\n<< /Size 5 >>\nstartxref\n312\n%%EOF";

        return response($pdfContent, 200)
            ->header('Content-Type', 'application/pdf')
            ->header('Content-Disposition', 'attachment; filename="Invoice_' . $id . '.pdf"');
    }

    /**
     * POST /api/restaurant/earnings/transfer
     */
    public function transferToBank(Request $request)
    {
        $restaurant = $this->getRestaurant($request);
        $bankAccount = \App\Models\RestaurantBankAccount::where('restaurant_id', $restaurant->id)->first();
        if (!$bankAccount || empty($bankAccount->account_number)) {
            return response()->json([
                'success' => false,
                'message' => 'Please update your bank account details in Profile before requesting a transfer.'
            ], 400);
        }

        $amount = (float)$request->amount;
        $refNumber = 'TXN-' . strtoupper(uniqid());

        // 1. Create settlement entry
        $payout = \App\Models\RestaurantPayout::create([
            'restaurant_id' => $restaurant->id,
            'amount' => $amount,
            'status' => 'Paid',
            'payout_date' => now(),
            'reference_number' => $refNumber,
            'bank_account_number' => $bankAccount->account_number
        ]);

        // 2. Create Audit Log entry
        \App\Models\AuditLog::create([
            'user_id' => null,
            'action' => 'create',
            'model_type' => \App\Models\RestaurantPayout::class,
            'model_id' => $payout->id,
            'old_values' => null,
            'new_values' => $payout->toArray(),
            'ip_address' => $request->ip(),
            'user_agent' => $request->userAgent()
        ]);

        // 3. Create Activity Log entry
        \App\Models\ActivityLog::create([
            'user_id' => null,
            'user_name' => $restaurant->name,
            'action' => 'payout_initiated',
            'description' => "Payout of ₹{$amount} processed to bank account {$bankAccount->account_number} with reference {$refNumber}",
            'ip_address' => $request->ip()
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Payout initiated successfully! ₹' . $amount . ' is being transferred to ' . $bankAccount->account_name . ' (' . $bankAccount->account_number . ').'
        ]);
    }
}
