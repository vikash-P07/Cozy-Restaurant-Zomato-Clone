<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\AppRelease;

class AppReleaseSeeder extends Seeder
{
    public function run(): void
    {
        // Customer App releases
        AppRelease::create([
            'app_type' => 'customer',
            'version_name' => '1.0.0',
            'version_code' => 1,
            'build_number' => '1.0.0.1',
            'release_notes' => 'Initial release of customer app.',
            'min_supported_version' => '1.0.0',
            'min_supported_code' => 1,
            'is_live' => false,
            'is_download_enabled' => true,
            'is_force_update' => false,
            'is_optional_update' => false,
        ]);

        AppRelease::create([
            'app_type' => 'customer',
            'version_name' => '1.1.0',
            'version_code' => 2,
            'build_number' => '1.1.0.2',
            'release_notes' => 'Bug fixes and improvements. Performance updates.',
            'min_supported_version' => '1.0.0',
            'min_supported_code' => 1,
            'is_live' => true,
            'is_download_enabled' => true,
            'is_force_update' => false,
            'is_optional_update' => true,
        ]);

        // Restaurant Partner releases
        AppRelease::create([
            'app_type' => 'restaurant',
            'version_name' => '1.0.0',
            'version_code' => 1,
            'build_number' => '1.0.0.1',
            'release_notes' => 'Initial release of restaurant partner app.',
            'min_supported_version' => '1.0.0',
            'min_supported_code' => 1,
            'is_live' => true,
            'is_download_enabled' => true,
            'is_force_update' => false,
            'is_optional_update' => false,
        ]);

        // Delivery Partner releases
        AppRelease::create([
            'app_type' => 'delivery',
            'version_name' => '1.0.0',
            'version_code' => 1,
            'build_number' => '1.0.0.1',
            'release_notes' => 'Initial release of delivery partner app.',
            'min_supported_version' => '1.0.0',
            'min_supported_code' => 1,
            'is_live' => true,
            'is_download_enabled' => true,
            'is_force_update' => false,
            'is_optional_update' => false,
        ]);
    }
}
