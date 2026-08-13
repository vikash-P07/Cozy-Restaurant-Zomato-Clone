<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class RolesAndPermissionsSeeder extends Seeder
{
    public function run(): void
    {
        // ---- Roles (id, name, description) ----
        $roles = [
            ['name' => 'super_admin',   'description' => 'Full system access'],
            ['name' => 'admin',         'description' => 'Platform administrator'],
            ['name' => 'customer',      'description' => 'App customer'],
            ['name' => 'restaurant',    'description' => 'Restaurant partner'],
            ['name' => 'delivery',      'description' => 'Delivery partner / rider'],
            ['name' => 'support',       'description' => 'Customer support agent'],
        ];

        foreach ($roles as $role) {
            DB::table('roles')->updateOrInsert(
                ['name' => $role['name']],
                array_merge($role, ['created_at' => now(), 'updated_at' => now()])
            );
        }

        // ---- Permissions (id, name, module, description) ----
        $permissions = [
            // Dashboard
            ['name' => 'view_dashboard',        'module' => 'dashboard',    'description' => 'View admin dashboard'],
            ['name' => 'view_analytics',         'module' => 'dashboard',    'description' => 'View analytics & reports'],
            // Users
            ['name' => 'view_users',             'module' => 'users',        'description' => 'View customer list'],
            ['name' => 'create_users',           'module' => 'users',        'description' => 'Create new users'],
            ['name' => 'edit_users',             'module' => 'users',        'description' => 'Edit user profiles'],
            ['name' => 'delete_users',           'module' => 'users',        'description' => 'Delete users'],
            ['name' => 'ban_users',              'module' => 'users',        'description' => 'Ban or suspend users'],
            // Restaurants
            ['name' => 'view_restaurants',       'module' => 'restaurants',  'description' => 'View restaurants'],
            ['name' => 'create_restaurants',     'module' => 'restaurants',  'description' => 'Create restaurants'],
            ['name' => 'edit_restaurants',       'module' => 'restaurants',  'description' => 'Edit restaurant details'],
            ['name' => 'delete_restaurants',     'module' => 'restaurants',  'description' => 'Delete restaurants'],
            ['name' => 'approve_restaurants',    'module' => 'restaurants',  'description' => 'Approve restaurant applications'],
            ['name' => 'suspend_restaurants',    'module' => 'restaurants',  'description' => 'Suspend restaurant accounts'],
            // Orders
            ['name' => 'view_orders',            'module' => 'orders',       'description' => 'View all orders'],
            ['name' => 'manage_orders',          'module' => 'orders',       'description' => 'Manage order status'],
            ['name' => 'cancel_orders',          'module' => 'orders',       'description' => 'Cancel orders'],
            ['name' => 'refund_orders',          'module' => 'orders',       'description' => 'Process order refunds'],
            // Delivery Partners
            ['name' => 'view_riders',            'module' => 'riders',       'description' => 'View delivery partners'],
            ['name' => 'create_riders',          'module' => 'riders',       'description' => 'Create rider accounts'],
            ['name' => 'edit_riders',            'module' => 'riders',       'description' => 'Edit rider profiles'],
            ['name' => 'delete_riders',          'module' => 'riders',       'description' => 'Delete riders'],
            ['name' => 'approve_riders',         'module' => 'riders',       'description' => 'Approve rider applications'],
            ['name' => 'suspend_riders',         'module' => 'riders',       'description' => 'Suspend rider accounts'],
            // Menu
            ['name' => 'view_menu',              'module' => 'menu',         'description' => 'View menu items'],
            ['name' => 'create_menu',            'module' => 'menu',         'description' => 'Create menu items'],
            ['name' => 'edit_menu',              'module' => 'menu',         'description' => 'Edit menu items'],
            ['name' => 'delete_menu',            'module' => 'menu',         'description' => 'Delete menu items'],
            // Payments
            ['name' => 'view_payments',          'module' => 'payments',     'description' => 'View all payments'],
            ['name' => 'process_payments',       'module' => 'payments',     'description' => 'Process payments/settlements'],
            ['name' => 'view_commissions',       'module' => 'payments',     'description' => 'View commission records'],
            ['name' => 'manage_commissions',     'module' => 'payments',     'description' => 'Edit commission settings'],
            // Promotions
            ['name' => 'view_coupons',           'module' => 'promotions',   'description' => 'View coupons'],
            ['name' => 'create_coupons',         'module' => 'promotions',   'description' => 'Create coupons'],
            ['name' => 'edit_coupons',           'module' => 'promotions',   'description' => 'Edit coupons'],
            ['name' => 'delete_coupons',         'module' => 'promotions',   'description' => 'Delete coupons'],
            ['name' => 'view_banners',           'module' => 'promotions',   'description' => 'View banners'],
            ['name' => 'create_banners',         'module' => 'promotions',   'description' => 'Create banners'],
            ['name' => 'edit_banners',           'module' => 'promotions',   'description' => 'Edit banners'],
            ['name' => 'delete_banners',         'module' => 'promotions',   'description' => 'Delete banners'],
            // Support
            ['name' => 'view_tickets',           'module' => 'support',      'description' => 'View support tickets'],
            ['name' => 'respond_tickets',        'module' => 'support',      'description' => 'Respond to support tickets'],
            ['name' => 'close_tickets',          'module' => 'support',      'description' => 'Close support tickets'],
            // Settings
            ['name' => 'view_settings',          'module' => 'settings',     'description' => 'View system settings'],
            ['name' => 'edit_settings',          'module' => 'settings',     'description' => 'Edit system settings'],
            // Reports
            ['name' => 'view_reports',           'module' => 'reports',      'description' => 'View reports'],
            ['name' => 'export_reports',         'module' => 'reports',      'description' => 'Export data reports'],
        ];

        foreach ($permissions as $perm) {
            DB::table('permissions')->updateOrInsert(
                ['name' => $perm['name']],
                array_merge($perm, ['created_at' => now(), 'updated_at' => now()])
            );
        }

        // ---- Assign all permissions to super_admin via role_user (if column exists) ----
        // The role_has_permissions pivot table may be Spatie-compatible
        if (DB::getSchemaBuilder()->hasTable('role_has_permissions')) {
            $superAdminRole = DB::table('roles')->where('name', 'super_admin')->first();
            if ($superAdminRole) {
                $allPermIds = DB::table('permissions')->pluck('id');
                foreach ($allPermIds as $permId) {
                    DB::table('role_has_permissions')->updateOrInsert(
                        ['permission_id' => $permId, 'role_id' => $superAdminRole->id]
                    );
                }
            }
        }

        $this->command->info('✓ Roles (' . count($roles) . ') and permissions (' . count($permissions) . ') seeded.');
    }
}
