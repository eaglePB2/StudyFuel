<?php

namespace Database\Seeders;

use App\Models\BusinessHours;
use App\Models\Day;
use App\Models\Partner;
use App\Models\RestHours;
use Google\Cloud\Storage\Connection\Rest;
use Illuminate\Database\Seeder;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Support\Facades\DB;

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

            $businesshours = [
                'partner_id' => Partner::where('firebase_token', $user->uid)->first()->id,
                'start_time' => "09:00:00",
                'end_time' => "18:00:00",
            ];

            // Insert businesshours data into the 'businesshours' table
            BusinessHours::insert($businesshours);

            $resthours = [
                'partner_id' => Partner::where('firebase_token', $user->uid)->first()->id,
                'start_time' => "12:00:00",
                'end_time' => "13:00:00",
            ];

            // Insert resthours data into the 'resthours' table
            RestHours::insert($resthours);


            // Soft delete the user if disabled is false
            if ($user->disabled) {
                // Get the partner by firebase_token and soft delete it
                Partner::where('firebase_token', $user->uid)->delete();
            }
        }

        $partner = [
            [
                'id'    => 1,
                'email' => 'wongsauyong@gmail.com',
                'shop_email' => '88vegetarianfood@gmail.com',
                'partner_name' => 'Wong Sau Yong',
                'phone' => '0123456781',
                'tags' => 'Mixed Rice, Halal Food, Chinese Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1004',
            ],
            [
                'id'    => 2,
                'email' => 'mohamadazwan@gmail.com',
                'shop_email' => 'hbhberkatenteprise@gmail.com',
                'partner_name' => 'Mohamad Azwan',
                'phone' => '0123456782',
                'tags' => 'Halal Food, Malay Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1005',
            ],
            [
                'id'    => 3,
                'email' => 'mohamadisa@gmail.com',
                'shop_email' => 'murnienterprise@gmail.com',
                'partner_name' => 'Mohamad Isa',
                'phone' => '0123456783',
                'tags' => 'Halal Food, Malay Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1007',
            ],
            [
                'id'    => 4,
                'email' => 'ravindersingh@gmail.com',
                'shop_email' => '5bucksenterprise@gmail.com',
                'partner_name' => 'Ravinder Singh',
                'phone' => '0123456784',
                'tags' => 'Halal Food, Indian Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1007',
            ],
            [
                'id'    => 5,
                'email' => 'eliza@gmail.com',
                'shop_email' => 'elizakitchen@gmail.com',
                'partner_name' => 'Eliza',
                'phone' => '0123456785',
                'tags' => 'Halal Food, Malay Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1003',
            ],
            [
                'id'    => 6,
                'email' => 'aiman@gmail.com',
                'shop_email' => 'rirossaenterprise@gmail.com',
                'partner_name' => 'Aiman',
                'phone' => '0123456786',
                'tags' => 'Halal Food, Malay Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1008',
            ],
            [
                'id'    => 7,
                'email' => 'najjah@gmail.com',
                'shop_email' => '2nnajjahenterprise@gmail.com',
                'partner_name' => 'Najjah',
                'phone' => '0123456787',
                'tags' => 'Halal Food, Malay Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1006',
            ]
        ];

        foreach ($partner as $data) {
            DB::table('partners')
                ->where('id', $data['id'])
                ->update([
                    'email'        => $data['email'],
                    'shop_email'   => $data['shop_email'],
                    'partner_name' => $data['partner_name'],
                    'phone'        => $data['phone'],
                    'tags'         => $data['tags'],
                    'address'      => $data['address'],
                ]);
        }

    }
}
