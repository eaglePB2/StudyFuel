<?php

namespace App\Console;

use App\Models\ToPay;
use App\Models\Member;
use App\Models\Product;
use Illuminate\Support\Facades\Log;
use Illuminate\Console\Scheduling\Schedule;
use Kreait\Laravel\Firebase\Facades\Firebase;
use Illuminate\Foundation\Console\Kernel as ConsoleKernel;

class Kernel extends ConsoleKernel
{
    /**
     * Define the application's command schedule.
     */
    protected function schedule(Schedule $schedule): void
    {
        // $schedule->command('inspire')->hourly();
        // App\Console\Kernel.php
        $schedule->call(function () {
            // Perform the action for orders older than 5 minutes
            ToPay::where('created_at', '<=', now()->subMinutes(5))
                ->where('status', null)
                ->where('is_paid', false)
                ->each(function ($topay) {
                    if ($topay->status == null && $topay->is_paid == false) {
                        $topay->status = false;
                        $topay->save();

                        $product = Product::find($topay->product_id);
                        $product->quantity = $product->quantity + $topay->product_quantity;
                        $product->save();
                    }
                });
        })->everyMinute();

        $schedule->call(function(){
                            $members = Member::withTrashed()->get();
                $auth = Firebase::project('studyfuel')->auth();

                $firestore = app('firebase.firestore');
                $database = $firestore->database();

                // Fetch user data for all members in a single query
                $membersEmails = collect($members)
                    ->pluck('email')
                    ->toArray();
                $usersFirestore = $database->collection('Users')->documents($membersEmails);

                foreach ($members as $member) {
                    $userEmail = $member->email;

                    // Find the corresponding Firestore document based on the email
                    $userFirestore = null;
                    foreach ($usersFirestore as $document) {
                        $documentEmail = basename($document->name());
                        if ($documentEmail === $userEmail) {
                            $userFirestore = $document;
                            break; // Exit the loop after finding the document
                        }
                    }

                    if ($userFirestore) {
                        // Compare existing data with new data
                        $userData = $userFirestore->data();
                        $newPhone = $userData['mobile_number'] ?? null;
                        $newUsername = $userData['username'] ?? null;

                        // Check if an update is needed
                        if ($member->phone !== $newPhone || $member->username !== $newUsername) {
                            $member = Member::find($member->id);
                            // Update the user's information
                            $member->phone = $newPhone;
                            $member->username = $newUsername;

                            $member->update();
                        }
                    }
                }
                Log::info('Fetch user data from Firestore and update the members table');
        })->everyThirtyMinutes();
    }

    /**
     * Register the commands for the application.
     */
    protected function commands(): void
    {
        $this->load(__DIR__ . '/Commands');

        require base_path('routes/console.php');
    }
}
