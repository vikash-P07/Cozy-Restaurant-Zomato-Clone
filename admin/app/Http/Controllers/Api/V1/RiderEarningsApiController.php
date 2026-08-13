<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\DeliveryPartner;
use App\Models\Order;
use App\Models\Earning;
use App\Models\Settlement;
use App\Models\WithdrawRequest;
use App\Models\Tip;
use App\Models\Bonus;
use App\Models\Wallet;
use App\Models\WalletTransaction;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;

class RiderEarningsApiController extends Controller
{
    private function getRiderPartner(Request $request)
    {
        $user = $request->user();
        if (!$user || $user->role !== 'delivery') {
            abort(response()->json(['success' => false, 'message' => 'Unauthorized'], 401));
        }

        $partner = DeliveryPartner::where('email', $user->email)
            ->orWhere('phone', $user->phone)
            ->first();

        if (!$partner) {
            abort(response()->json(['success' => false, 'message' => 'Delivery Partner profile not found'], 404));
        }

        return [$user, $partner];
    }

    /**
     * Ensure earnings records exist for all completed orders of this partner
     */
    private function syncEarnings($user, $partner)
    {
        // Get all completed orders for this partner
        $orders = Order::where('delivery_partner_id', $partner->id)
            ->where('status', 'delivered')
            ->get();

        $wallet = Wallet::firstOrCreate(
            ['user_id' => $user->id],
            ['balance' => 0.00]
        );

        foreach ($orders as $order) {
            $exists = Earning::where('order_id', $order->id)->exists();
            if (!$exists) {
                // Perform calculations
                $basePay = 40.00;
                $distance = 15.00;
                $peak = 10.00;
                $rain = 15.00;
                $festival = 20.00;
                $tip = (float)($order->delivery_tip ?? 0.00);
                $referral = 0.00;
                $other = 5.00;
                $commission = 5.00;
                $tax = 2.00;

                $finalEarnings = $basePay + $distance + $peak + $rain + $festival + $tip + $referral + $other - $commission - $tax;

                DB::transaction(function () use ($user, $order, $basePay, $distance, $peak, $rain, $festival, $tip, $referral, $other, $commission, $tax, $finalEarnings, $wallet) {
                    // Create Earning
                    Earning::create([
                        'rider_id' => $user->id,
                        'order_id' => $order->id,
                        'base_delivery_fee' => $basePay,
                        'distance_charges' => $distance,
                        'peak_hour_bonus' => $peak,
                        'rain_bonus' => $rain,
                        'festival_bonus' => $festival,
                        'customer_tip' => $tip,
                        'referral_bonus' => $referral,
                        'other_incentives' => $other,
                        'admin_commission' => $commission,
                        'tax_deduction' => $tax,
                        'amount' => $finalEarnings,
                        'status' => 'Settled',
                    ]);

                    // Add to wallet balance
                    $wallet->balance += $finalEarnings;
                    $wallet->save();

                    // Log Wallet Transaction
                    WalletTransaction::create([
                        'wallet_id' => $wallet->id,
                        'amount' => $finalEarnings,
                        'type' => 'credit',
                        'description' => "Earnings for Order #{$order->order_code}",
                    ]);

                    // Log Tip separately if any
                    if ($tip > 0) {
                        Tip::create([
                            'rider_id' => $user->id,
                            'order_id' => $order->id,
                            'amount' => $tip,
                        ]);
                    }

                    // Log Bonuses
                    if ($peak > 0) {
                        Bonus::create([
                            'rider_id' => $user->id,
                            'amount' => $peak,
                            'type' => 'Peak Hour',
                            'description' => 'Peak Hour Incentive',
                        ]);
                    }
                    if ($rain > 0) {
                        Bonus::create([
                            'rider_id' => $user->id,
                            'amount' => $rain,
                            'type' => 'Rain',
                            'description' => 'Rain Incentive',
                        ]);
                    }
                });
            }
        }
    }

    /**
     * GET /api/rider/earnings/dashboard
     */
    public function earningsDashboard(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        // Sync earnings first
        $this->syncEarnings($user, $partner);

        // Fetch wallet balance
        $wallet = Wallet::where('user_id', $user->id)->first();
        $walletBalance = $wallet ? (float)$wallet->balance : 0.00;

        // Date ranges
        $todayStart = Carbon::today();
        $todayEnd = Carbon::today()->endOfDay();

        $weekStart = Carbon::now()->startOfWeek();
        $weekEnd = Carbon::now()->endOfWeek();

        $monthStart = Carbon::now()->startOfMonth();
        $monthEnd = Carbon::now()->endOfMonth();

        // Query helper
        $baseQuery = Earning::where('rider_id', $user->id);

        $todayEarnings = (float)($baseQuery->clone()->whereBetween('created_at', [$todayStart, $todayEnd])->sum('amount'));
        $weekEarnings = (float)($baseQuery->clone()->whereBetween('created_at', [$weekStart, $weekEnd])->sum('amount'));
        $monthEarnings = (float)($baseQuery->clone()->whereBetween('created_at', [$monthStart, $monthEnd])->sum('amount'));
        $lifetimeEarnings = (float)($baseQuery->clone()->sum('amount'));

        $completedCount = $baseQuery->clone()->count();
        $avgEarnings = $completedCount > 0 ? ($lifetimeEarnings / $completedCount) : 0.00;

        // Pending Settlement
        $pendingSettlement = (float)($baseQuery->clone()->where('status', 'Pending')->sum('amount'));

        return response()->json([
            'status' => true,
            'message' => 'Rider earnings dashboard metrics loaded',
            'data' => [
                'today_earnings' => $todayEarnings,
                'weekly_earnings' => $weekEarnings,
                'monthly_earnings' => $monthEarnings,
                'lifetime_earnings' => $lifetimeEarnings,
                'wallet_balance' => $walletBalance,
                'pending_settlement' => $pendingSettlement,
                'completed_deliveries' => $completedCount,
                'average_earnings' => round($avgEarnings, 2)
            ]
        ]);
    }

    /**
     * GET /api/rider/earnings/history
     */
    public function earningsHistory(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);
        $limit = $request->query('limit', 15);

        $earnings = Earning::where('rider_id', $user->id)
            ->with('order')
            ->orderBy('id', 'desc')
            ->paginate($limit);

        return response()->json([
            'status' => true,
            'message' => 'Earnings history loaded',
            'data' => [
                'items' => collect($earnings->items())->map(function($e) {
                    return [
                        'id' => $e->id,
                        'order_code' => $e->order->order_code ?? 'N/A',
                        'amount' => (float)$e->amount,
                        'base_pay' => (float)$e->base_delivery_fee,
                        'distance_charges' => (float)$e->distance_charges,
                        'incentives' => (float)($e->peak_hour_bonus + $e->rain_bonus + $e->festival_bonus + $e->other_incentives),
                        'tips' => (float)$e->customer_tip,
                        'commission' => (float)$e->admin_commission,
                        'tax' => (float)$e->tax_deduction,
                        'status' => $e->status,
                        'date' => $e->created_at->toDateTimeString(),
                    ];
                }),
                'total' => $earnings->total(),
                'current_page' => $earnings->currentPage(),
                'last_page' => $earnings->lastPage()
            ]
        ]);
    }

    /**
     * GET /api/rider/wallet
     */
    public function wallet(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        $wallet = Wallet::firstOrCreate(
            ['user_id' => $user->id],
            ['balance' => 0.00]
        );

        $pendingSettlement = Earning::where('rider_id', $user->id)
            ->where('status', 'Pending')
            ->sum('amount');

        $totalWithdrawn = WithdrawRequest::where('rider_id', $user->id)
            ->where('status', 'Approved')
            ->sum('amount');

        return response()->json([
            'status' => true,
            'message' => 'Wallet balance details loaded',
            'data' => [
                'wallet_balance' => (float)$wallet->balance,
                'pending_settlement' => (float)$pendingSettlement,
                'total_withdrawn' => (float)$totalWithdrawn,
                'available_withdrawal' => (float)max(0, $wallet->balance)
            ]
        ]);
    }

    /**
     * GET /api/rider/wallet/transactions
     */
    public function walletTransactions(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);
        $limit = $request->query('limit', 15);
        $type = $request->query('type'); // credit, debit

        $wallet = Wallet::firstOrCreate(
            ['user_id' => $user->id],
            ['balance' => 0.00]
        );

        $query = WalletTransaction::where('wallet_id', $wallet->id);
        if ($type) {
            $query->where('type', $type);
        }

        $transactions = $query->orderBy('id', 'desc')->paginate($limit);

        return response()->json([
            'status' => true,
            'message' => 'Wallet transactions loaded',
            'data' => [
                'items' => collect($transactions->items())->map(function($t) {
                    return [
                        'id' => $t->id,
                        'amount' => (float)$t->amount,
                        'type' => $t->type,
                        'description' => $t->description,
                        'date' => $t->created_at->toDateTimeString(),
                    ];
                }),
                'total' => $transactions->total(),
                'current_page' => $transactions->currentPage(),
                'last_page' => $transactions->lastPage()
            ]
        ]);
    }

    /**
     * GET /api/rider/settlements
     */
    public function settlements(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        // Generate weekly settlements dynamically if none exist
        $exists = Settlement::where('rider_id', $user->id)->exists();
        if (!$exists) {
            $earnings = Earning::where('rider_id', $user->id)->get();
            $grouped = $earnings->groupBy(function($e) {
                return $e->created_at->format('o-W');
            });

            foreach ($grouped as $week => $weekEarnings) {
                $amount = $weekEarnings->sum('amount');
                $settleDate = $weekEarnings->last()->created_at->endOfWeek();
                Settlement::create([
                    'rider_id' => $user->id,
                    'settlement_code' => 'SET-' . $week,
                    'amount' => $amount,
                    'status' => $settleDate->isPast() ? 'Paid' : 'Pending',
                    'settlement_date' => $settleDate,
                    'reference_number' => 'REF-' . rand(10000000, 99999999),
                ]);
            }
        }

        $settlements = Settlement::where('rider_id', $user->id)
            ->orderBy('id', 'desc')
            ->get();

        return response()->json([
            'status' => true,
            'message' => 'Settlements loaded',
            'data' => [
                'settlements' => $settlements->map(function($s) {
                    return [
                        'id' => $s->id,
                        'settlement_code' => $s->settlement_code,
                        'amount' => (float)$s->amount,
                        'status' => $s->status,
                        'settlement_date' => $s->settlement_date,
                        'reference_number' => $s->reference_number,
                    ];
                })
            ]
        ]);
    }

    /**
     * GET /api/rider/incentives
     */
    public function incentives(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        // Fetch completed deliveries for targets
        $deliveriesCount = Order::where('delivery_partner_id', $partner->id)
            ->where('status', 'delivered')
            ->count();

        return response()->json([
            'status' => true,
            'message' => 'Incentives & Targets loaded',
            'data' => [
                'daily_target' => [
                    'title' => 'Daily Target',
                    'subtitle' => 'Complete 10 deliveries today',
                    'target' => 10,
                    'completed' => min(10, $deliveriesCount % 10),
                    'incentive' => 150.00,
                ],
                'weekly_challenge' => [
                    'title' => 'Weekly Milestone',
                    'subtitle' => 'Complete 50 deliveries this week',
                    'target' => 50,
                    'completed' => min(50, $deliveriesCount),
                    'incentive' => 800.00,
                ],
                'festival_incentive' => [
                    'title' => 'Festival Booster',
                    'subtitle' => 'Get +₹20 extra per delivery',
                    'active' => true,
                    'rate' => 20.00,
                ],
                'peak_hour_incentive' => [
                    'title' => 'Peak Hours Extra',
                    'subtitle' => 'Get +₹10 per delivery (7PM - 11PM)',
                    'active' => true,
                    'rate' => 10.00,
                ]
            ]
        ]);
    }

    /**
     * POST /api/rider/wallet/withdraw
     */
    public function withdraw(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        $validator = Validator::make($request->all(), [
            'amount' => 'required|numeric|min:100',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status'  => false,
                'message' => 'Minimum withdrawal amount is ₹100. Please enter a valid amount.',
                'errors'  => $validator->errors(),
            ], 422);
        }

        $amount = (float) $request->amount;

        // Explicit positive-amount guard (belt-and-suspenders)
        if ($amount <= 0) {
            return response()->json([
                'status'  => false,
                'message' => 'Withdrawal amount must be greater than zero.',
            ], 422);
        }

        $wallet = Wallet::firstOrCreate(
            ['user_id' => $user->id],
            ['balance' => 0.00]
        );

        // Balance check — must have sufficient available balance
        if ($wallet->balance < $amount) {
            return response()->json([
                'status'            => false,
                'message'           => 'Insufficient wallet balance. Your available balance is ₹' . number_format($wallet->balance, 2) . '.',
                'available_balance' => (float) $wallet->balance,
            ], 400);
        }

        // Daily withdrawal limit check (₹5,000 per day)
        $dailyLimit  = 5000.00;
        $todayTotal  = WithdrawRequest::where('rider_id', $user->id)
            ->whereDate('created_at', Carbon::today())
            ->whereIn('status', ['Pending', 'Approved'])
            ->sum('amount');

        if (($todayTotal + $amount) > $dailyLimit) {
            $remaining = max(0, $dailyLimit - $todayTotal);
            return response()->json([
                'status'              => false,
                'message'             => 'Daily withdrawal limit of ₹' . number_format($dailyLimit, 0) . ' exceeded. You can withdraw up to ₹' . number_format($remaining, 2) . ' more today.',
                'daily_limit'         => $dailyLimit,
                'today_withdrawn'     => (float) $todayTotal,
                'remaining_today'     => (float) $remaining,
            ], 422);
        }

        DB::transaction(function () use ($user, $amount, $wallet) {
            // Deduct from wallet balance
            $wallet->balance -= $amount;
            $wallet->save();

            // Create Withdraw Request
            WithdrawRequest::create([
                'rider_id'       => $user->id,
                'amount'         => $amount,
                'status'         => 'Pending',
                'bank_name'      => 'State Bank of India',
                'account_number' => 'XXXX-XXXX-3829',
                'ifsc_code'      => 'SBIN0002891',
            ]);

            // Log Wallet Transaction
            WalletTransaction::create([
                'wallet_id'   => $wallet->id,
                'amount'      => $amount,
                'type'        => 'debit',
                'description' => "Withdrawal request initiated",
            ]);
        });

        return response()->json([
            'status'            => true,
            'message'           => 'Withdrawal request submitted successfully! Funds will be credited in 24-48 hours.',
            'available_balance' => (float) $wallet->balance,
        ]);
    }

    /**
     * GET /api/rider/withdrawal-history
     */
    public function withdrawalHistory(Request $request)
    {
        list($user, $partner) = $this->getRiderPartner($request);

        $withdrawals = WithdrawRequest::where('rider_id', $user->id)
            ->orderBy('id', 'desc')
            ->get();

        return response()->json([
            'status' => true,
            'message' => 'Withdrawal history loaded',
            'data' => [
                'items' => $withdrawals->map(function($w) {
                    return [
                        'id' => $w->id,
                        'amount' => (float)$w->amount,
                        'status' => $w->status,
                        'bank_name' => $w->bank_name,
                        'account_number' => $w->account_number,
                        'date' => $w->created_at->toDateTimeString(),
                    ];
                })
            ]
        ]);
    }
}
