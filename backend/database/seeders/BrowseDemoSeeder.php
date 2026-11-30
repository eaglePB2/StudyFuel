<?php

namespace Database\Seeders;

use App\Enums\Role;
use App\Models\Food;
use App\Models\Merchant;
use App\Models\Tag;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

/**
 * Fictional demo shops so every browse state is visible (docs/api/browse-v1.md, "Seed data").
 * No real stalls, no images, no ratings. Idempotent: matched by shop name / (shop, food name) / tag slug,
 * hours are rebuilt on every run (so "closed today" always follows the current weekday).
 */
class BrowseDemoSeeder extends Seeder
{
    public function run(): void
    {
        $tags = [];
        foreach (['coffee', 'breakfast', 'rice', 'noodles', 'chicken', 'vegetarian', 'drinks', 'dessert', 'snacks', 'spicy'] as $name) {
            $tags[$name] = Tag::updateOrCreate(['slug' => Str::slug($name)], ['name' => $name]);
        }

        $today = CarbonImmutable::now(config('studyfuel.timezone'))->dayOfWeekIso;
        $everyDay = [1, 2, 3, 4, 5, 6, 7];

        // name => [owner email, active, description, hours: weekday => [opens, closes, break start, break end]]
        $shops = [
            'Kopi Corner (demo)' => [
                'owner' => 'merchant@studyfuel.test',
                'active' => true,
                'description' => 'Coffee and light breakfast near the library.',
                'hours' => self::hours([1, 2, 3, 4, 5], '07:30', '17:00') + self::hours([6], '08:00', '13:00'), // closed Sunday
            ],
            'Mamak Express (demo)' => [
                'owner' => 'demo-merchant-2@studyfuel.test',
                'active' => true,
                'description' => 'Rice, noodles and roti; closed one day a week (today, whichever day you seed on).',
                'hours' => self::hours(array_values(array_diff($everyDay, [$today])), '10:00', '22:00'), // NO row for today
            ],
            'Rice Bowl Station (demo)' => [
                'owner' => 'demo-merchant-3@studyfuel.test',
                'active' => true,
                'description' => 'Rice bowls with a lunch break from 12:00 to 14:00.',
                'hours' => self::hours($everyDay, '08:00', '18:00', '12:00', '14:00'),
            ],
            'Midnight Bites (demo)' => [
                'owner' => 'demo-merchant-4@studyfuel.test',
                'active' => true,
                'description' => 'Snacks and drinks, open all day.',
                'hours' => self::hours($everyDay, '00:00', '23:59:59'),
            ],
            'Closed Kitchen (demo)' => [
                'owner' => 'demo-merchant-5@studyfuel.test',
                'active' => false, // hidden everywhere
                'description' => 'Deactivated shop; must never show up in browse.',
                'hours' => self::hours($everyDay, '09:00', '17:00'),
            ],
        ];

        // shop => [food name, price_sen, stock, active, tags]
        $foods = [
            'Kopi Corner (demo)' => [
                ['Kopi O', 350, 40, true, ['coffee', 'drinks']],
                ['Kopi Latte', 650, 30, true, ['coffee', 'drinks']],
                ['Kaya Toast Set', 550, 25, true, ['breakfast', 'snacks']],
                ['Half-Boiled Eggs', 400, 20, true, ['breakfast']],
                ['Butter Croissant', 450, 0, true, ['breakfast', 'dessert']], // sold out
                ['Retired Curry Puff', 300, 15, false, ['snacks']], // inactive food
            ],
            'Mamak Express (demo)' => [
                ['Mee Goreng Mamak', 850, 30, true, ['noodles', 'spicy']],
                ['Roti Canai', 250, 60, true, ['breakfast', 'vegetarian']],
                ['Nasi Lemak Ayam', 950, 25, true, ['rice', 'chicken', 'spicy']],
                ['Teh Tarik', 300, 50, true, ['drinks']],
            ],
            'Rice Bowl Station (demo)' => [
                ['Chicken Teriyaki Bowl', 1100, 20, true, ['rice', 'chicken']],
                ['Veggie Fried Rice', 800, 20, true, ['rice', 'vegetarian']],
                ['Spicy Basil Rice', 900, 20, true, ['rice', 'spicy']],
                ['Egg Fried Noodles', 750, 20, true, ['noodles']],
            ],
            'Midnight Bites (demo)' => [
                ['Cheese Fries', 600, 40, true, ['snacks', 'vegetarian']],
                ['Iced Lemon Tea', 350, 50, true, ['drinks']],
                ['Chocolate Brownie', 500, 18, true, ['dessert']],
                ['Chicken Nuggets', 700, 30, true, ['snacks', 'chicken']],
            ],
            'Closed Kitchen (demo)' => [
                ['Ghost Curry', 1000, 10, true, ['rice', 'spicy']],
                ['Phantom Pudding', 400, 10, true, ['dessert']],
            ],
        ];

        $i = 2; // merchant@studyfuel.test is user 2 of DatabaseSeeder's per-role users
        foreach ($shops as $name => $shop) {
            $owner = User::firstOrNew(['email' => $shop['owner']]);
            $owner->forceFill([
                'name' => $shop['owner'] === 'merchant@studyfuel.test' ? $owner->name ?? 'Merchant Test' : 'Demo Merchant '.$i,
                'phone' => $owner->phone ?? '+601234570'.$i,
                'password' => $owner->exists ? $owner->password : 'demo-merchant-password',
                'role' => Role::Merchant,
                'email_verified_at' => $owner->email_verified_at ?? now(),
            ])->save();

            $merchant = Merchant::updateOrCreate(['name' => $name], [
                'user_id' => $owner->id,
                'description' => $shop['description'],
                'address' => 'Demo block, ground floor',
                'phone' => '+60312345'.str_pad((string) $i, 3, '0', STR_PAD_LEFT),
                'email' => 'shop'.$i.'@example.test',
                'is_active' => $shop['active'],
            ]);

            $merchant->hours()->delete();
            $merchant->hours()->createMany($shop['hours']);

            foreach ($foods[$name] as [$foodName, $price, $stock, $active, $foodTags]) {
                $food = Food::updateOrCreate(['merchant_id' => $merchant->id, 'name' => $foodName], [
                    'description' => $foodName.' (demo food).',
                    'price_sen' => $price,
                    'stock' => $stock,
                    'is_active' => $active,
                ]);
                $food->tags()->sync(array_map(fn (string $t) => $tags[$t]->id, $foodTags));
            }

            $i++;
        }
    }

    /**
     * @param  list<int>  $weekdays
     * @return array<int, array<string, mixed>> one row per open weekday
     */
    private static function hours(array $weekdays, string $opens, string $closes, ?string $breakStarts = null, ?string $breakEnds = null): array
    {
        $rows = [];
        foreach ($weekdays as $weekday) {
            $rows[$weekday] = [
                'weekday' => $weekday,
                'opens_at' => $opens,
                'closes_at' => $closes,
                'break_starts_at' => $breakStarts,
                'break_ends_at' => $breakEnds,
            ];
        }

        return $rows;
    }
}
