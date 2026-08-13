<?php

namespace App\Http\Controllers;

use App\Models\CmsLandingContent;
use App\Models\Restaurant;
use Illuminate\Http\Request;

class HomeController extends Controller
{
    public function index()
    {
        $sections = CmsLandingContent::all()->pluck('content', 'section');

        // Fallbacks if not seeded or empty
        $hero = $sections->get('hero', [
            'title' => 'Order food & more from your favorite restaurants',
            'subtitle' => 'Get fresh meals delivered fast. Discover top-rated local eats and exclusive deals tailored to your cravings.',
            'image_url' => '',
            'cta_text' => 'Find Food'
        ]);

        $whyChooseUs = $sections->get('why_choose_us', [
            [
                'icon' => 'schedule',
                'title' => 'Fast Delivery',
                'description' => 'Hot food delivered to your door in 30 minutes or less.'
            ],
            [
                'icon' => 'location_on',
                'title' => 'Live Tracking',
                'description' => 'Track your order in real-time from the kitchen to your address.'
            ],
            [
                'icon' => 'star',
                'title' => 'Best Restaurants',
                'description' => 'Curated selection of the top-rated local eateries.'
            ],
            [
                'icon' => 'local_offer',
                'title' => 'Great Offers',
                'description' => 'Daily discounts, exclusive deals, and loyalty rewards.'
            ]
        ]);

        $cuisines = $sections->get('cuisine_categories', [
            ['name' => 'Pizza', 'image_url' => 'https://lh3.googleusercontent.com/aida-public/AB6AXuCQXevPVGTdfCF5lJdpHBR1536_W68kRMr5RjpQ26lpujIG1NyCcCGEtNlqz2-vLCB_FGF3X-XlFn8RiKhlUoy1hclzHAaUnMeFb2KVxm-VGXTwiZF0kaih2Lyq8BmxKIBl_oATT2ug-7HEedwqgh9znsJQvxWkRwMa_YlLbX-OurqykhBk1LT77Fr3vwgv9JCR8lng054MyC8LzgPPHwWC4ufNC7qAtGJwRB5DHEVNKD2Vbar9N2GAYA'],
            ['name' => 'Burgers', 'image_url' => 'https://lh3.googleusercontent.com/aida-public/AB6AXuCfjMI9KcFqDgk3f-u7TOhFKVQLKKnKxi2g7F2ed45lDmbOvi_hdPqghdgleaeKrGawuLjHGGeQ46joKOk37g-L9gAkuM1BmrFnPsyJ8H2C_a_EhLXBDCbfsa2SSL6J3oP_87amamhRGsZVA5vt4GyrAbzhUEiu7Da5Ej4k12BNpBe59TU5vcd1mk8B1KCGCYzy4VmyO2U-v4RJMlzd8wCPvQVCmG3edaMdZsvJxUp8-edC4kJSWfuXDQ'],
            ['name' => 'Biryani', 'image_url' => 'https://lh3.googleusercontent.com/aida-public/AB6AXuBAKWvoUVWsjXPHuKARAZuVdRVnIt2v7zaAq4tV0qH5C5eqClCLNxX9esNsFl12nCtELGRV9mnDIyFoP55PuaTFNmsbA-MpGFlEkJV01f-8qeYCRPhjY5GrbahU9CiXj-GiFscQGgSY6me38BtM6myGvcCCZNT83gEgxDWsDYGtrKwe45Lpw5mgIeJGfskNucmc-8_NYdQv7dJnIbSFmk0I9TbnYbqLsvgvaCRay1Nyu7OSIp9RKjzg6w'],
            ['name' => 'Sushi', 'image_url' => 'https://lh3.googleusercontent.com/aida-public/AB6AXuC5FUhXHopEEQ0Fex5-QB7mXCX7GWE-nwJ8TBXdlYoiXzjrFO_tJW9iHko2DYJbfPGO992uV4qens3T5RnZaLiob0i26EcjBMZagDYFWaX6OPUe_9sPJr9vzKL0AudJuLs2VHfgJauUNuR5rcvZDmCngLpx-fwPWidt8z8Xg-jcoGb8oBYMv-F-Fj38b37ZrDwegPETMX9qb39jpkxoQQ3vAAJ4p23gaXGgpTiVLcqdtTjjIw1W_S1CMA']
        ]);

        $footerLinks = $sections->get('footer_links', [
            [
                'column_title' => 'Company',
                'links' => [
                    ['label' => 'About Us', 'url' => '#'],
                    ['label' => 'Careers', 'url' => '#'],
                    ['label' => 'Blog', 'url' => '#'],
                    ['label' => 'Contact', 'url' => '#']
                ]
            ],
            [
                'column_title' => 'For Partners',
                'links' => [
                    ['label' => 'Partner With Us', 'url' => '#'],
                    ['label' => 'Apps For You', 'url' => '#'],
                    ['label' => 'For Delivery Partners', 'url' => '#']
                ]
            ],
            [
                'column_title' => 'Legal',
                'links' => [
                    ['label' => 'Terms of Service', 'url' => '#'],
                    ['label' => 'Privacy Policy', 'url' => '#'],
                    ['label' => 'Cookie Policy', 'url' => '#']
                ]
            ]
        ]);

        $popularRestaurants = Restaurant::where('status', 'Active')
            ->take(12)
            ->get();

        $customerApp = \App\Models\AppRelease::where('app_type', 'customer')->where('is_live', true)->first();
        $restaurantApp = \App\Models\AppRelease::where('app_type', 'restaurant')->where('is_live', true)->first();
        $deliveryApp = \App\Models\AppRelease::where('app_type', 'delivery')->where('is_live', true)->first();

        return view('welcome', compact('hero', 'whyChooseUs', 'cuisines', 'footerLinks', 'popularRestaurants', 'customerApp', 'restaurantApp', 'deliveryApp'));
    }
}
