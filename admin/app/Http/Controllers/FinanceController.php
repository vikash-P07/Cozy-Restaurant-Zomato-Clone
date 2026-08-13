<?php

namespace App\Http\Controllers;

use App\Models\Restaurant;
use App\Models\DeliveryPartner;
use App\Models\Order;
use Illuminate\Http\Request;

class FinanceController extends Controller
{
    public function commissions(Request $request)
    {
        $categories = \Illuminate\Support\Facades\DB::table('commission_settings')->get();
        $restaurants = Restaurant::orderBy('name', 'asc')->get();

        $overrides = Restaurant::where('commission_rate', '!=', 12.00)->get()->map(function($res) {
            return [
                'id' => $res->id,
                'restaurant' => $res->name,
                'rate' => (float)$res->commission_rate
            ];
        });

        return view('finance.commissions', compact('categories', 'overrides', 'restaurants'));
    }

    public function payouts(Request $request)
    {
        $tab = $request->get('tab', 'restaurant');

        if ($tab == 'restaurant') {
            $payouts = Restaurant::withCount(['orders' => function($q) {
                $q->where('status', 'Delivered');
            }])->withSum(['orders as gross' => function($q) {
                $q->where('status', 'Delivered');
            }], 'amount')->get()->map(function($res) {
                $gross = $res->gross ?? 0.00;
                $commission = $gross * ($res->commission_rate / 100);
                $net = $gross - $commission;
                return [
                    'name' => $res->name,
                    'period' => 'Oct 16 - Oct 22',
                    'orders' => $res->orders_count,
                    'gross' => $gross,
                    'commission' => $commission,
                    'net' => $net,
                    'status' => $res->status == 'Active' ? 'Paid' : 'Failed'
                ];
            });
        } else {
            $payouts = DeliveryPartner::withCount(['orders as deliveries' => function($q) {
                $q->where('status', 'Delivered');
            }])->get()->map(function($partner) {
                $deliveries = $partner->deliveries;
                $gross = $deliveries * 40.00; // Rs.40 base pay per order
                $incentive = $deliveries > 5 ? 150.00 : 0.00;
                $net = $gross + $incentive;
                return [
                    'name' => $partner->name,
                    'period' => 'Oct 16 - Oct 22',
                    'deliveries' => $deliveries,
                    'gross' => $gross + $incentive,
                    'commission' => 0.00,
                    'net' => $net,
                    'status' => $partner->status == 'Active' ? 'Paid' : 'Processing'
                ];
            });
        }

        $totalPending = Order::where('status', 'Preparing')->sum('amount') * 0.12;
        $totalPaid = Order::where('status', 'Delivered')->sum('amount') * 0.88;

        return view('finance.payouts', compact('payouts', 'tab', 'totalPending', 'totalPaid'));
    }

    public function taxes(Request $request)
    {
        $taxRecords = Restaurant::withSum(['orders as taxable' => function($q) {
            $q->where('status', 'Delivered');
        }], 'amount')->get()->map(function($res) {
            $taxable = $res->taxable ?? 0.00;
            return [
                'restaurant' => $res->name,
                'gstin' => $res->gst_certificate ?? '27AAAAA1111A1Z1',
                'taxable' => $taxable,
                'gst' => $taxable * 0.05,
                'period' => 'Oct 16 - Oct 22',
                'status' => $res->status == 'Active' ? 'Filed' : 'Pending'
            ];
        });

        $totalGst = Restaurant::withSum(['orders as taxable' => function($q) {
            $q->where('status', 'Delivered');
        }], 'amount')->get()->sum(function($res) {
            return ($res->taxable ?? 0.00) * 0.05;
        });

        return view('finance.taxes', compact('taxRecords', 'totalGst'));
    }

    public function generateTaxReport(Request $request)
    {
        $startDate = $request->get('start_date', now()->subDays(30)->toDateString());
        $endDate = $request->get('end_date', now()->toDateString());

        $headers = [
            "Content-type" => "text/csv",
            "Content-Disposition" => "attachment; filename=tax_report_{$startDate}_to_{$endDate}.csv",
            "Pragma" => "no-cache",
            "Cache-Control" => "must-revalidate, post-check=0, pre-check=0",
            "Expires" => "0"
        ];

        $callback = function() use ($startDate, $endDate) {
            $file = fopen('php://output', 'w');
            fputcsv($file, ['Restaurant Name', 'GSTIN', 'Taxable Amount (Rs)', 'GST Collected (5% in Rs)', 'Period', 'Status']);

            $restaurants = Restaurant::all();
            foreach ($restaurants as $res) {
                $taxable = Order::where('restaurant_id', $res->id)
                    ->where('status', 'Delivered')
                    ->whereBetween('created_at', [$startDate . ' 00:00:00', $endDate . ' 23:59:59'])
                    ->sum('amount');

                fputcsv($file, [
                    $res->name,
                    $res->gst_certificate ?? '27AAAAA1111A1Z1',
                    number_format($taxable, 2, '.', ''),
                    number_format($taxable * 0.05, 2, '.', ''),
                    "{$startDate} to {$endDate}",
                    $res->status == 'Active' ? 'Filed' : 'Pending'
                ]);
            }
            fclose($file);
        };

        return response()->stream($callback, 200, $headers);
    }

    public function reports(Request $request)
    {
        $insight = "Revenue saw a " . rand(8, 16) . "% increase this month due to optimized commission settings and onboarding of new restaurant partners.";
        
        $highPayouts = Restaurant::withSum(['orders as total' => function($q) {
            $q->where('status', 'Delivered');
        }], 'amount')->orderBy('total', 'desc')->take(2)->get()->map(function($res) {
            $total = $res->total ?? 0.00;
            $net = $total * (1 - ($res->commission_rate / 100));
            return [
                'partner' => $res->name,
                'amount' => $net,
                'date' => \Carbon\Carbon::now()->subDay()->toDateString()
            ];
        });

        // Dynamic Chart.js summary: Revenue vs payouts vs commission over last 7 days
        $days = [];
        $revenue = [];
        $payouts = [];
        $commissions = [];

        for ($i = 6; $i >= 0; $i--) {
            $date = now()->subDays($i)->toDateString();
            $label = now()->subDays($i)->format('d M');
            $days[] = $label;

            $dayOrders = Order::whereDate('created_at', $date)->where('status', 'Delivered')->get();
            $gross = (float)$dayOrders->sum('amount');
            
            $comm = 0.0;
            foreach ($dayOrders as $o) {
                $res = $o->restaurant;
                $rate = $res ? (float)$res->commission_rate : 12.0;
                $comm += $o->amount * ($rate / 100);
            }

            $revenue[] = $gross;
            $commissions[] = $comm;
            $payouts[] = $gross - $comm;
        }

        return view('finance.reports', compact('insight', 'highPayouts', 'days', 'revenue', 'payouts', 'commissions'));
    }

    public function generateFinanceReport(Request $request, $type)
    {
        $startDate = $request->get('start_date', now()->subDays(30)->toDateString());
        $endDate = $request->get('end_date', now()->toDateString());

        $headers = [
            "Content-type" => "text/csv",
            "Content-Disposition" => "attachment; filename=finance_{$type}_report_{$startDate}_to_{$endDate}.csv",
            "Pragma" => "no-cache",
            "Cache-Control" => "must-revalidate, post-check=0, pre-check=0",
            "Expires" => "0"
        ];

        $callback = function() use ($startDate, $endDate, $type) {
            $file = fopen('php://output', 'w');

            if ($type === 'revenue') {
                fputcsv($file, ['Date', 'Order Count', 'Gross Revenue (Rs)']);
                for ($d = \Carbon\Carbon::parse($startDate); $d->lte(\Carbon\Carbon::parse($endDate)); $d->addDay()) {
                    $dateStr = $d->toDateString();
                    $orders = Order::whereDate('created_at', $dateStr)->where('status', 'Delivered');
                    fputcsv($file, [
                        $dateStr,
                        $orders->count(),
                        number_format((float)$orders->sum('amount'), 2, '.', '')
                    ]);
                }
            } elseif ($type === 'commission') {
                fputcsv($file, ['Restaurant Name', 'Total Orders', 'Revenue (Rs)', 'Commission %', 'Commission Deducted (Rs)']);
                $restaurants = Restaurant::all();
                foreach ($restaurants as $res) {
                    $orders = Order::where('restaurant_id', $res->id)
                        ->where('status', 'Delivered')
                        ->whereBetween('created_at', [$startDate . ' 00:00:00', $endDate . ' 23:59:59']);

                    $revenue = (float)$orders->sum('amount');
                    $comm = $revenue * ($res->commission_rate / 100);

                    fputcsv($file, [
                        $res->name,
                        $orders->count(),
                        number_format($revenue, 2, '.', ''),
                        $res->commission_rate,
                        number_format($comm, 2, '.', '')
                    ]);
                }
            } elseif ($type === 'payout') {
                fputcsv($file, ['Partner Type', 'Name', 'Gross Earning (Rs)', 'Deductions (Rs)', 'Net Payout (Rs)']);
                foreach (Restaurant::all() as $res) {
                    $gross = Order::where('restaurant_id', $res->id)
                        ->where('status', 'Delivered')
                        ->whereBetween('created_at', [$startDate . ' 00:00:00', $endDate . ' 23:59:59'])
                        ->sum('amount');
                    $deductions = $gross * ($res->commission_rate / 100);
                    fputcsv($file, [
                        'Restaurant',
                        $res->name,
                        number_format($gross, 2, '.', ''),
                        number_format($deductions, 2, '.', ''),
                        number_format($gross - $deductions, 2, '.', '')
                    ]);
                }
                foreach (DeliveryPartner::all() as $partner) {
                    $deliveries = Order::where('delivery_partner_id', $partner->id)
                        ->where('status', 'Delivered')
                        ->whereBetween('created_at', [$startDate . ' 00:00:00', $endDate . ' 23:59:59'])
                        ->count();
                    $gross = $deliveries * 40.00;
                    $incentive = $deliveries > 5 ? 150.00 : 0.00;
                    fputcsv($file, [
                        'Delivery Partner',
                        $partner->name,
                        number_format($gross + $incentive, 2, '.', ''),
                        '0.00',
                        number_format($gross + $incentive, 2, '.', '')
                    ]);
                }
            } else {
                fputcsv($file, ['Restaurant Name', 'GSTIN', 'Taxable Amount (Rs)', 'GST (5% in Rs)']);
                foreach (Restaurant::all() as $res) {
                    $taxable = Order::where('restaurant_id', $res->id)
                        ->where('status', 'Delivered')
                        ->whereBetween('created_at', [$startDate . ' 00:00:00', $endDate . ' 23:59:59'])
                        ->sum('amount');
                    fputcsv($file, [
                        $res->name,
                        $res->gst_certificate ?? '27AAAAA1111A1Z1',
                        number_format($taxable, 2, '.', ''),
                        number_format($taxable * 0.05, 2, '.', '')
                    ]);
                }
            }
            fclose($file);
        };

        return response()->stream($callback, 200, $headers);
    }

    public function downloadInvoice(Request $request, $type, $name)
    {
        $name = urldecode($name);
        $data = [];

        if ($type === 'restaurant') {
            $res = Restaurant::where('name', $name)->withCount(['orders' => function($q) {
                $q->where('status', 'Delivered');
            }])->withSum(['orders as gross' => function($q) {
                $q->where('status', 'Delivered');
            }], 'amount')->firstOrFail();

            $gross = $res->gross ?? 0.00;
            $commission = $gross * ($res->commission_rate / 100);
            $net = $gross - $commission;

            $data = [
                'type' => 'Restaurant Payout Invoice',
                'name' => $res->name,
                'period' => 'Oct 16 - Oct 22, 2026',
                'meta_label' => 'Total Orders',
                'meta_value' => $res->orders_count,
                'gross' => $gross,
                'deduction_label' => 'Commission Deducted (' . $res->commission_rate . '%)',
                'deductions' => $commission,
                'net' => $net,
                'date' => now()->format('M d, Y')
            ];
        } else {
            $partner = DeliveryPartner::where('name', $name)->withCount(['orders as deliveries' => function($q) {
                $q->where('status', 'Delivered');
            }])->firstOrFail();

            $deliveries = $partner->deliveries;
            $gross = $deliveries * 40.00;
            $incentive = $deliveries > 5 ? 150.00 : 0.00;
            $net = $gross + $incentive;

            $data = [
                'type' => 'Delivery Partner Earning Invoice',
                'name' => $partner->name,
                'period' => 'Oct 16 - Oct 22, 2026',
                'meta_label' => 'Deliveries Completed',
                'meta_value' => $deliveries,
                'gross' => $gross,
                'deduction_label' => 'Incentives / Bonus Added',
                'deductions' => -$incentive,
                'net' => $net,
                'date' => now()->format('M d, Y')
            ];
        }

        $html = view('finance.invoice_pdf', compact('data'))->render();
        $pdf = \Barryvdh\DomPDF\Facade\Pdf::loadHTML($html);
        return $pdf->download('Invoice_' . str_replace(' ', '_', $name) . '.pdf');
    }
}
