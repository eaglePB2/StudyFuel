<?php

namespace Database\Seeders;

use App\Models\Member;
use Illuminate\Database\Seeder;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;

class MemberTableSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        //
        $auth = Firebase::project('studyfuel')->auth();
        $users = $auth->listUsers();

        foreach ($users as $user) {
            $member = [
                'firebase_token' => $user->uid,
                'username' => $user->displayName,
                'email' => $user->email,
                'bio' => fake()->text(),
                'phone' => $user->phoneNumber,
                'created_at' => $user->metadata->createdAt,
                'updated_at' => $user->metadata->lastLoginAt,
            ];

            // Insert member data into the 'member' table
            Member::insert($member);
        }
    }
}
