<?php

namespace Database\Seeders;

use App\Models\Partner;
use Illuminate\Database\Seeder;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;

class PartnerTableSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        //
        $auth = Firebase::project('merchantfuel')->auth();
        $users = $auth->listUsers();

        foreach ($users as $user) {
            $partner = [
                'firebase_token' => $user->uid,
                'business_name' => $user->displayName,
                'email' => $user->email,
                'business_email' => $user->email,
                'partner_name' => fake()->name(),
                'partner_image' => $user->photoUrl,
                'phone' => $user->phoneNumber,
                'tags' => fake()->text(),
                'address' => fake()->address(),
                'created_at' => $user->metadata->createdAt,
                'updated_at' => $user->metadata->lastLoginAt,
            ];

            // Insert partner data into the 'partner' table
            Partner::insert($partner);
        }
    }
}
