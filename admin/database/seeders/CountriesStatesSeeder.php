<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class CountriesStatesSeeder extends Seeder
{
    public function run(): void
    {
        // ---- India ----
        $indiaId = DB::table('countries')->updateOrInsert(
            ['code' => 'IN'],
            ['name' => 'India', 'code' => 'IN', 'phone_code' => '+91', 'currency' => 'INR',
             'currency_symbol' => '₹', 'is_active' => true, 'created_at' => now(), 'updated_at' => now()]
        );
        $india = DB::table('countries')->where('code', 'IN')->first();

        $states = [
            'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar', 'Chhattisgarh',
            'Goa', 'Gujarat', 'Haryana', 'Himachal Pradesh', 'Jharkhand',
            'Karnataka', 'Kerala', 'Madhya Pradesh', 'Maharashtra', 'Manipur',
            'Meghalaya', 'Mizoram', 'Nagaland', 'Odisha', 'Punjab',
            'Rajasthan', 'Sikkim', 'Tamil Nadu', 'Telangana', 'Tripura',
            'Uttar Pradesh', 'Uttarakhand', 'West Bengal',
            // Union Territories
            'Andaman and Nicobar Islands', 'Chandigarh', 'Dadra and Nagar Haveli and Daman and Diu',
            'Delhi', 'Jammu and Kashmir', 'Ladakh', 'Lakshadweep', 'Puducherry',
        ];

        $citiesByState = [
            'Maharashtra'    => ['Mumbai', 'Pune', 'Nagpur', 'Nashik', 'Aurangabad', 'Solapur', 'Kolhapur', 'Thane'],
            'Karnataka'      => ['Bangalore', 'Mysore', 'Hubli', 'Mangalore', 'Belgaum', 'Davangere', 'Bellary'],
            'Tamil Nadu'     => ['Chennai', 'Coimbatore', 'Madurai', 'Tiruchirappalli', 'Salem', 'Tirunelveli'],
            'Telangana'      => ['Hyderabad', 'Warangal', 'Nizamabad', 'Karimnagar', 'Khammam'],
            'Delhi'          => ['New Delhi', 'North Delhi', 'South Delhi', 'East Delhi', 'West Delhi', 'Central Delhi'],
            'Uttar Pradesh'  => ['Lucknow', 'Kanpur', 'Agra', 'Varanasi', 'Meerut', 'Allahabad', 'Ghaziabad', 'Noida'],
            'Gujarat'        => ['Ahmedabad', 'Surat', 'Vadodara', 'Rajkot', 'Bhavnagar', 'Jamnagar', 'Gandhinagar'],
            'Rajasthan'      => ['Jaipur', 'Jodhpur', 'Udaipur', 'Kota', 'Bikaner', 'Ajmer'],
            'Punjab'         => ['Ludhiana', 'Amritsar', 'Jalandhar', 'Patiala', 'Bathinda', 'Mohali'],
            'West Bengal'    => ['Kolkata', 'Howrah', 'Durgapur', 'Asansol', 'Siliguri', 'Bardhaman'],
            'Kerala'         => ['Thiruvananthapuram', 'Kochi', 'Kozhikode', 'Thrissur', 'Kollam', 'Palakkad'],
            'Bihar'          => ['Patna', 'Gaya', 'Bhagalpur', 'Muzaffarpur', 'Darbhanga'],
            'Madhya Pradesh' => ['Bhopal', 'Indore', 'Jabalpur', 'Gwalior', 'Ujjain', 'Sagar'],
            'Haryana'        => ['Faridabad', 'Gurugram', 'Panipat', 'Ambala', 'Rohtak', 'Hisar'],
            'Andhra Pradesh' => ['Visakhapatnam', 'Vijayawada', 'Guntur', 'Nellore', 'Kurnool', 'Tirupati'],
        ];

        foreach ($states as $stateName) {
            DB::table('states')->updateOrInsert(
                ['name' => $stateName, 'country_id' => $india->id],
                ['country_id' => $india->id, 'name' => $stateName, 'code' => strtoupper(substr($stateName, 0, 3)),
                 'is_active' => true, 'created_at' => now(), 'updated_at' => now()]
            );

            if (isset($citiesByState[$stateName])) {
                $state = DB::table('states')->where('name', $stateName)->where('country_id', $india->id)->first();
                if ($state) {
                    foreach ($citiesByState[$stateName] as $cityName) {
                        DB::table('cities')->updateOrInsert(
                            ['name' => $cityName, 'state_id' => $state->id],
                            ['state_id' => $state->id, 'name' => $cityName,
                             'is_active' => true, 'created_at' => now(), 'updated_at' => now()]
                        );
                    }
                }
            }
        }

        // ---- UAE ----
        DB::table('countries')->updateOrInsert(
            ['code' => 'AE'],
            ['name' => 'United Arab Emirates', 'code' => 'AE', 'phone_code' => '+971', 'currency' => 'AED',
             'currency_symbol' => 'د.إ', 'is_active' => true, 'created_at' => now(), 'updated_at' => now()]
        );

        // ---- USA ----
        DB::table('countries')->updateOrInsert(
            ['code' => 'US'],
            ['name' => 'United States', 'code' => 'US', 'phone_code' => '+1', 'currency' => 'USD',
             'currency_symbol' => '$', 'is_active' => true, 'created_at' => now(), 'updated_at' => now()]
        );

        // ---- UK ----
        DB::table('countries')->updateOrInsert(
            ['code' => 'GB'],
            ['name' => 'United Kingdom', 'code' => 'GB', 'phone_code' => '+44', 'currency' => 'GBP',
             'currency_symbol' => '£', 'is_active' => true, 'created_at' => now(), 'updated_at' => now()]
        );

        $this->command->info('✓ Countries, states, and cities seeded.');
    }
}
