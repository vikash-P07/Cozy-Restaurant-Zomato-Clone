<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Models\Restaurant;
use App\Models\DeliveryPartner;
use App\Models\Role;
use App\Models\Permission;
use Illuminate\Http\Request;

class UserController extends Controller
{
    public function customers(Request $request)
    {
        $status = $request->get('status');
        $search = $request->get('search');
        
        $query = User::where('role', 'customer');

        if ($status && $status !== 'all') {
            $query->where('status', $status);
        }

        if ($search) {
            $query->where(function($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                  ->orWhere('email', 'like', "%{$search}%")
                  ->orWhere('phone', 'like', "%{$search}%");
            });
        }

        $customers = $query->withCount(['orders as total_orders' => function($q) {
            $q->where('status', 'Delivered');
        }])->withSum(['orders as total_spent' => function($q) {
            $q->where('status', 'Delivered');
        }], 'amount')->paginate(10);

        return view('users.customers', compact('customers'));
    }

    public function restaurants(Request $request)
    {
        $status = $request->get('status');
        $search = $request->get('search');
        $query = Restaurant::query();

        if ($status && $status !== 'all') {
            $query->where('status', $status);
        }

        if ($search) {
            $query->where(function($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                  ->orWhere('cuisine_type', 'like', "%{$search}%")
                  ->orWhere('city', 'like', "%{$search}%");
            });
        }

        $restaurants = $query->withCount('orders as total_orders')->get();

        return view('users.restaurants', compact('restaurants', 'status'));
    }

    public function deliveryPartners(Request $request)
    {
        $status = $request->get('status');
        $city = $request->get('city');
        $search = $request->get('search');

        $query = DeliveryPartner::query();

        if ($status && $status !== 'all') {
            $query->where('status', $status);
        }

        if ($city) {
            $query->where('city', $city);
        }

        if ($search) {
            $query->where(function($q) use ($search) {
                $q->where('name', 'like', "%{$search}%")
                  ->orWhere('vehicle_number', 'like', "%{$search}%")
                  ->orWhere('phone', 'like', "%{$search}%");
            });
        }

        $partners = $query->withCount(['orders as total_deliveries' => function($q) {
            $q->where('status', 'Delivered');
        }])->get();

        $totalCount = DeliveryPartner::count();
        $onlineCount = DeliveryPartner::where('status', 'Active')->count();
        $pendingKyc = DeliveryPartner::where('kyc_status', 'Pending')->count();

        return view('users.delivery-partners', compact('partners', 'totalCount', 'onlineCount', 'pendingKyc', 'status', 'city'));
    }

    public function roles()
    {
        $rolesList = Role::with('users')->withCount(['users', 'permissions'])->get()->map(function ($role) {
            $icon = 'admin_panel_settings';
            $class = 'danger';
            if (str_contains(strtolower($role->name), 'finance')) {
                $icon = 'payments';
                $class = 'warning';
            } elseif (str_contains(strtolower($role->name), 'support')) {
                $icon = 'support_agent';
                $class = 'success';
            } elseif (str_contains(strtolower($role->name), 'operation') || str_contains(strtolower($role->name), 'ops')) {
                $icon = 'storefront';
                $class = 'info';
            }
            return [
                'id' => $role->id,
                'name' => $role->name,
                'description' => $role->description,
                'permissions_count' => $role->permissions_count,
                'users_count' => $role->users_count,
                'users' => $role->users->pluck('name')->toArray(),
                'icon' => $icon,
                'class' => $class
            ];
        });

        $roles = $rolesList;
        $modules = ['Orders', 'Finance', 'Users', 'Restaurants', 'Promotions'];
        $permissions = ['View', 'Edit', 'Delete', 'Approve'];

        return view('users.roles', compact('roles', 'modules', 'permissions'));
    }
}
