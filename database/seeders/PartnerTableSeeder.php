<?php

namespace Database\Seeders;

use App\Models\BusinessHours;
use App\Models\Day;
use App\Models\Partner;
use App\Models\RestHours;
use Google\Cloud\Storage\Connection\Rest;
use Illuminate\Database\Seeder;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;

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
                'shop_email' => $user->displayName . "@gmail.com",
                'partner_name' => fake()->name(),
                'phone' => $user->phoneNumber,
                'shop_phone' => $user->phoneNumber,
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
                'email' => 'wongsauyong@gmail.com',
                'shop_email' => '88vegetarianfood@gmail.com',
                'partner_name' => 'Wong Sau Yong',
                'phone' => '0123456781',
                'shop_phone' => '0723456781',
                'tags' => 'Mixed Rice, Halal Food, Chinese Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1004',
            ],
            [
                'email' => 'rhodaharber@gmail.com',
                'shop_email' => 'dlightbakery@gmail.com',
                'partner_name' => 'Rhoda Harber',
                'phone' => '0137856621',
                'shop_phone' => '0727856621',
                'tags' => 'Halal, Bread, CupCakes, Beverage, Various',
                'address' => 'Plaza Siswa, MXMR 0010',
            ],
            [
                'email' => 'mohamadazwan@gmail.com',
                'shop_email' => 'hbhberkatenteprise@gmail.com',
                'partner_name' => 'Mohamad Azwan',
                'phone' => '0123456782',
                'shop_phone' => '0723456782',
                'tags' => 'Halal Food, Malay Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1005',
            ],
            [
                'email' => 'emilyyap@gmail.com',
                'shop_email' => 'thefoodstation@gmail.com',
                'partner_name' => 'Emily Yap Jing Rou',
                'phone' => '01110968858',
                'shop_phone' => '0711096858',
                'tags' => 'Halal, Beverage, Coffee, Snacks, Bread',
                'address' => 'Learning Point, MEMR 0013',
            ],
            [
                'email' => 'mohamadisa@gmail.com',
                'shop_email' => 'murnienterprise@gmail.com',
                'partner_name' => 'Mohamad Isa',
                'phone' => '0123456783',
                'shop_phone' => '0723456783',
                'tags' => 'Halal Food, Malay Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1007',
            ],
            [
                'email' => 'ravindersingh@gmail.com',
                'shop_email' => '5bucksenterprise@gmail.com',
                'partner_name' => 'Ravinder Singh',
                'phone' => '0123456784',
                'shop_phone' => '0723456784',
                'tags' => 'Halal Food, Indian Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1007',
            ],
            [
                'email' => 'eliza@gmail.com',
                'shop_email' => 'elizakitchen@gmail.com',
                'partner_name' => 'Eliza',
                'phone' => '0123456785',
                'shop_phone' => '0723456785',
                'tags' => 'Halal Food, Malay Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1003',
            ],
            [
                'email' => 'aiman@gmail.com',
                'shop_email' => 'rirossaenterprise@gmail.com',
                'partner_name' => 'Aiman',
                'phone' => '0123456786',
                'shop_phone' => '0723456786',
                'tags' => 'Halal Food, Malay Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1008',
            ],
            [
                'email' => 'najjah@gmail.com',
                'shop_email' => '2nnajjahenterprise@gmail.com',
                'partner_name' => 'Najjah',
                'phone' => '0123456787',
                'shop_phone' => '0723456787',
                'tags' => 'Halal Food, Malay Food, Beverages',
                'address' => 'Plaza Siswa, MXMR 1006',
            ]
        ];

        foreach ($partner as $data) {
            DB::table('partners')
                ->where('email', $data['email'])
                ->update([
                    'shop_email'   => $data['shop_email'],
                    'partner_name' => $data['partner_name'],
                    'phone'        => $data['phone'],
                    'shop_phone'   => $data['shop_phone'],
                    'tags'         => $data['tags'],
                    'address'      => $data['address'],
                ]);
        }

        foreach (Partner::all() as $partner) {
            if ($partner->photo) {
                $partner->clearMediaCollection('photo');
            }
            File::copy(public_path('images/Seeder/Partner/' . $partner->id . '.png'), public_path('images/temp/' . $partner->id . '.png'));
            $partner->addMedia(public_path('images/temp/' . $partner->id . '.png'))->toMediaCollection('avatar');

            $partner->random_code =md5($partner->id.$partner->firebase_token.now()->timestamp.'Jiasheng_fuel');

            $partner->partner_image = $partner->avatar->ori_img;
            $partner->update();
    }
}

}
