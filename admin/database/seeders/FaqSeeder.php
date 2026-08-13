<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class FaqSeeder extends Seeder
{
    public function run(): void
    {
        $faqs = [
            // Orders
            ['category' => 'Orders', 'question' => 'How do I track my order?',                   'answer' => 'You can track your order in real-time from the Order Details page. The map will show the rider\'s live location.',                'audience' => 'customer', 'sort_order' => 1],
            ['category' => 'Orders', 'question' => 'Can I cancel my order?',                     'answer' => 'Orders can be cancelled within 2 minutes of placing. After the restaurant accepts, cancellation may not be possible.',            'audience' => 'customer', 'sort_order' => 2],
            ['category' => 'Orders', 'question' => 'What if my order is wrong or missing items?','answer' => 'Raise a support ticket from the Order Details page and our team will resolve it within 24 hours.',                                'audience' => 'customer', 'sort_order' => 3],
            ['category' => 'Orders', 'question' => 'How long does delivery take?',               'answer' => 'Average delivery time is 30-45 minutes depending on your location and restaurant preparation time.',                              'audience' => 'customer', 'sort_order' => 4],
            // Payments
            ['category' => 'Payments', 'question' => 'What payment methods are accepted?',       'answer' => 'We accept UPI, Credit/Debit Cards, Net Banking, Digital Wallets, and Cash on Delivery.',                                        'audience' => 'customer', 'sort_order' => 1],
            ['category' => 'Payments', 'question' => 'When will I get my refund?',               'answer' => 'Refunds are processed within 5-7 business days to your original payment method or instantly to your COZY Wallet.',               'audience' => 'customer', 'sort_order' => 2],
            ['category' => 'Payments', 'question' => 'How do I add money to my wallet?',         'answer' => 'Go to Profile → Wallet → Add Money. You can add between ₹100 and ₹50,000.',                                                    'audience' => 'customer', 'sort_order' => 3],
            // Delivery Riders
            ['category' => 'Earnings', 'question' => 'How are my earnings calculated?',          'answer' => 'You earn a base delivery fee + per-km charges + any customer tips. Bonuses are added for completing streaks.',                   'audience' => 'rider', 'sort_order' => 1],
            ['category' => 'Earnings', 'question' => 'When will I receive my payments?',         'answer' => 'Earnings are settled to your bank account every Monday for the previous week\'s deliveries.',                                    'audience' => 'rider', 'sort_order' => 2],
            ['category' => 'Earnings', 'question' => 'How do I withdraw my earnings?',           'answer' => 'Go to Earnings → Withdraw. Minimum withdrawal is ₹200. Transfers typically arrive within 24 hours.',                            'audience' => 'rider', 'sort_order' => 3],
            // Restaurant
            ['category' => 'Restaurant', 'question' => 'How do I update my menu?',              'answer' => 'Go to Menu in your restaurant dashboard. You can add, edit, or mark items as unavailable.',                                      'audience' => 'restaurant', 'sort_order' => 1],
            ['category' => 'Restaurant', 'question' => 'How is commission calculated?',          'answer' => 'Platform commission is deducted from each order subtotal. Your net payout is settled weekly.',                                   'audience' => 'restaurant', 'sort_order' => 2],
            ['category' => 'Restaurant', 'question' => 'How do I set my operating hours?',       'answer' => 'Go to Settings → Timings in your restaurant dashboard to set open/close times for each day of the week.',                       'audience' => 'restaurant', 'sort_order' => 3],
            // Account
            ['category' => 'Account', 'question' => 'How do I change my password?',             'answer' => 'Go to Profile → Settings → Change Password. You will need to verify your current password.',                                    'audience' => 'all', 'sort_order' => 1],
            ['category' => 'Account', 'question' => 'How do I delete my account?',              'answer' => 'Go to Profile → Settings → Delete Account. This is irreversible and all data will be permanently removed after 30 days.',       'audience' => 'all', 'sort_order' => 2],
            ['category' => 'Account', 'question' => 'I forgot my password, what should I do?',  'answer' => 'Tap "Forgot Password" on the login screen. We will send an OTP to your registered phone number or email.',                      'audience' => 'all', 'sort_order' => 3],
            ['category' => 'Account', 'question' => 'How do I update my address?',              'answer' => 'Go to Profile → Addresses to add, edit, or remove delivery addresses.',                                                          'audience' => 'customer', 'sort_order' => 4],
            ['category' => 'Account', 'question' => 'Is my data secure?',                       'answer' => 'Yes. All personal data is encrypted and stored securely. We never share your data with third parties without consent.',          'audience' => 'all', 'sort_order' => 5],
        ];

        foreach ($faqs as $faq) {
            DB::table('faqs')->updateOrInsert(
                ['question' => $faq['question']],
                array_merge($faq, ['is_active' => true, 'created_at' => now(), 'updated_at' => now()])
            );
        }

        $this->command->info('✓ FAQs seeded (' . count($faqs) . ' items).');
    }
}
