<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Restaurant;
use Illuminate\Http\Request;

class FinanceApiController extends Controller
{
    public function updateSettings(Request $request)
    {
        $request->validate([
            'commissions' => 'required|array'
        ]);

        foreach ($request->commissions as $key => $rate) {
            \Illuminate\Support\Facades\DB::table('commission_settings')
                ->where('category_key', $key)
                ->update(['rate' => $rate, 'updated_at' => now()]);
        }

        return response()->json([
            'status' => 'success',
            'message' => 'Default category commission settings saved successfully!'
        ], 200);
    }

    public function overrideCommission(Request $request, $id)
    {
        $request->validate([
            'commission_rate' => 'required|numeric|min:0|max:100'
        ]);

        $restaurant = Restaurant::findOrFail($id);
        $restaurant->commission_rate = $request->commission_rate;
        $restaurant->save();

        return response()->json([
            'status' => 'success',
            'message' => 'Commission override updated successfully for ' . $restaurant->name,
            'data' => [
                'id' => $restaurant->id,
                'name' => $restaurant->name,
                'commission_rate' => $restaurant->commission_rate
            ]
        ], 200);
    }
}
