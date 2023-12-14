<?php

namespace Database\Seeders;

use App\Models\Day;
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
                'shop_name' => $user->displayName,
                'email' => $user->email,
                'shop_email' => $user->email,
                'partner_name' => fake()->name(),
                'partner_image' => $user->photoUrl,
                'phone' => $user->phoneNumber,
                'tags' => "NULL",
                'address' => "NULL",
                'created_at' => $user->metadata->createdAt,
                'updated_at' => $user->metadata->passwordUpdatedAt,
            ];
            // Insert partner data into the 'partner' table
            Partner::insert($partner);

            $days = [
                'partner_id' => Partner::where('firebase_token', $user->uid)->first()->id,
                'is_sunday' => false,
                'is_monday' => true,
                'is_tuesday' => true,
                'is_wednesday' => true,
                'is_thursday' => true,
                'is_friday' => true,
                'is_saturday' => false,
                'created_at' => $user->metadata->createdAt,
                'updated_at' => $user->metadata->passwordUpdatedAt,
            ];

            // Insert days data into the 'days' table
            Day::insert($days);

            // Soft delete the user if disabled is false
            if ($user->disabled) {
                // Get the partner by firebase_token and soft delete it
                Partner::where('firebase_token', $user->uid)->delete();
            }
        }
    }
}
