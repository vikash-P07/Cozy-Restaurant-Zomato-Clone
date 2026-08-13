<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Restaurant;
use App\Models\DeliveryPartner;
use App\Models\Role;
use App\Models\Permission;
use App\Models\Order;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class UserApiController extends Controller
{
    // ==========================================
    // 1. CUSTOMERS MANAGEMENT
    // ==========================================

    public function toggleCustomerStatus($id)
    {
        $user = User::where('role', 'customer')->findOrFail($id);
        $user->status = $user->status === 'active' ? 'blocked' : 'active';
        $user->save();

        return response()->json([
            'status' => 'success',
            'user_status' => $user->status,
            'message' => 'Customer status updated to ' . $user->status
        ], 200);
    }

    public function getCustomerProfile($id)
    {
        $user = User::where('role', 'customer')->with('addresses', 'wallet')->findOrFail($id);

        $orders = Order::where('customer_id', $id)->orderBy('created_at', 'desc')->get();
        $totalSpent = $orders->where('status', 'Delivered')->sum('amount');
        $totalOrders = $orders->count();

        return response()->json([
            'status' => 'success',
            'data' => [
                'user' => $user,
                'total_spent' => $totalSpent,
                'total_orders' => $totalOrders,
                'orders' => $orders->take(10)->map(function($o) {
                    return [
                        'id' => $o->id,
                        'restaurant' => $o->restaurant_name ?? ($o->restaurant ? $o->restaurant->name : 'N/A'),
                        'amount' => $o->amount,
                        'status' => $o->status,
                        'date' => $o->created_at->format('M d, Y H:i')
                    ];
                })
            ]
        ], 200);
    }

    // ==========================================
    // 2. RESTAURANTS MANAGEMENT
    // ==========================================

    public function createRestaurant(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:100',
            'cuisine_type' => 'required|string|max:100',
            'address' => 'required|string',
            'city' => 'required|string|max:50',
            'phone' => 'required|string|max:15',
            'commission_rate' => 'required|numeric|min:0|max:100',
        ]);

        $restaurant = Restaurant::create([
            'name' => $request->name,
            'cuisine_type' => $request->cuisine_type,
            'address' => $request->address,
            'city' => $request->city,
            'owner_phone' => $request->phone,
            'commission_rate' => $request->commission_rate,
            'status' => 'Pending', // Default
            'rating' => 4.0
        ]);

        return response()->json([
            'status' => 'success',
            'message' => 'Restaurant partner added successfully',
            'data' => $restaurant
        ], 201);
    }

    public function updateRestaurant(Request $request, $id)
    {
        $restaurant = Restaurant::findOrFail($id);

        $request->validate([
            'name' => 'required|string|max:100',
            'cuisine_type' => 'required|string|max:100',
            'address' => 'required|string',
            'city' => 'required|string|max:50',
            'phone' => 'required|string|max:15',
            'commission_rate' => 'required|numeric|min:0|max:100',
        ]);

        $restaurant->update([
            'name' => $request->name,
            'cuisine_type' => $request->cuisine_type,
            'address' => $request->address,
            'city' => $request->city,
            'owner_phone' => $request->phone,
            'commission_rate' => $request->commission_rate,
        ]);

        return response()->json([
            'status' => 'success',
            'message' => 'Restaurant partner details updated successfully',
            'data' => $restaurant
        ], 200);
    }

    public function toggleRestaurantStatus($id)
    {
        $restaurant = Restaurant::findOrFail($id);
        $restaurant->status = $restaurant->status === 'Active' ? 'Suspended' : 'Active';
        $restaurant->save();

        return response()->json([
            'status' => 'success',
            'restaurant_status' => $restaurant->status,
            'message' => 'Restaurant status updated to ' . $restaurant->status
        ], 200);
    }

    // ==========================================
    // 3. DELIVERY PARTNERS
    // ==========================================

    public function getDeliveryPartnerProfile($id)
    {
        $partner = DeliveryPartner::findOrFail($id);
        $orders = Order::where('delivery_partner_id', $id)->orderBy('created_at', 'desc')->get();

        return response()->json([
            'status' => 'success',
            'data' => [
                'partner' => $partner,
                'deliveries_count' => $orders->where('status', 'Delivered')->count(),
                'orders' => $orders->take(10)->map(function($o) {
                    return [
                        'id' => $o->id,
                        'customer' => $o->customer_name ?? ($o->customer ? $o->customer->name : 'N/A'),
                        'amount' => $o->amount,
                        'status' => $o->status,
                        'date' => $o->created_at->format('M d, Y H:i')
                    ];
                })
            ]
        ], 200);
    }

    // ==========================================
    // 4. ADMIN ROLES & PERMISSIONS
    // ==========================================

    public function getRolePermissions($id)
    {
        $role = Role::with('permissions')->findOrFail($id);
        return response()->json([
            'status' => 'success',
            'data' => $role
        ]);
    }

    public function saveRole(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:50',
            'description' => 'nullable|string',
            'permissions' => 'nullable|array' // Array of permission strings e.g. ["View Orders", "Edit Finance"]
        ]);

        $role = Role::create([
            'name' => $request->name,
            'description' => $request->description
        ]);

        if ($request->has('permissions')) {
            $permissionIds = [];
            foreach ($request->permissions as $permName) {
                // Ensure permission exists in DB
                $perm = Permission::firstOrCreate([
                    'name' => $permName,
                    'module' => explode(' ', $permName)[1] ?? 'General',
                    'description' => 'Grants permission to ' . strtolower($permName)
                ]);
                $permissionIds[] = $perm->id;
            }
            $role->permissions()->sync($permissionIds);
        }

        return response()->json([
            'status' => 'success',
            'message' => 'New admin role created successfully',
            'data' => $role
        ], 201);
    }

    public function updateRole(Request $request, $id)
    {
        $role = Role::findOrFail($id);

        $request->validate([
            'name' => 'required|string|max:50',
            'description' => 'nullable|string',
            'permissions' => 'nullable|array'
        ]);

        $role->update($request->only(['name', 'description']));

        if ($request->has('permissions')) {
            $permissionIds = [];
            foreach ($request->permissions as $permName) {
                $perm = Permission::firstOrCreate([
                    'name' => $permName,
                    'module' => explode(' ', $permName)[1] ?? 'General',
                    'description' => 'Grants permission to ' . strtolower($permName)
                ]);
                $permissionIds[] = $perm->id;
            }
            $role->permissions()->sync($permissionIds);
        }

        return response()->json([
            'status' => 'success',
            'message' => 'Admin role permissions updated successfully',
            'data' => $role
        ], 200);
    }
}
