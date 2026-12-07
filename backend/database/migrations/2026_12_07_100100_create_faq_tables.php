<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /** The student FAQ the app used to ship, grouped. Our own copy (app/lib/features/profile/faq_data.dart, now removed). */
    private const SEED = [
        'About' => [
            ['What is Studyfuel?', 'Studyfuel lets you order food from campus stalls ahead of time and pick it up when it is ready, so you do not have to queue.'],
            ['How do I contact you?', 'Email help@studyfuel.example and include your order code if your question is about an order.'],
        ],
        'Ordering & pickup' => [
            ['How do I order and pick up?', 'Add food from one stall to your cart, check out and pay. Follow the order under Orders. When it is marked ready, open the order and show its QR code to the stall. If the code will not scan, read out the order code shown under it.'],
            ['Can I cancel an order?', 'You can back out while you are paying: leave the PayPal page before you approve and nothing is charged. Once an order is paid, the app cannot cancel it. Talk to the stall or contact us.'],
            ['How do ratings work?', 'After you collect an order, you can rate each food in it from 1 to 5 stars and add a comment. You can change your rating later. Ratings with a comment appear in the food reviews.'],
        ],
        'Payment' => [
            ['How does payment work?', 'You pay through PayPal when you check out. Your order is only sent to the stall once the payment goes through. Studyfuel never sees or stores your PayPal login.'],
        ],
        'Account' => [
            ['How do I change my details or password?', 'Open Profile, then Edit profile to change your name or phone, or Change password. Your email cannot be changed in the app. After a password change your other devices are signed out. If you forgot your password, use "Forgot password" on the login screen.'],
        ],
    ];

    public function up(): void
    {
        Schema::create('faq_categories', function (Blueprint $table) {
            $table->id();
            $table->string('name', 60)->unique();
            $table->integer('position');
            $table->timestamps();
        });

        Schema::create('faq_entries', function (Blueprint $table) {
            $table->id();
            $table->foreignId('faq_category_id')->constrained('faq_categories')->restrictOnDelete();
            $table->string('question', 200);
            $table->text('answer');
            $table->integer('position');
            $table->boolean('is_published')->default(true);
            $table->timestamps();
            $table->index(['faq_category_id', 'position']);
        });

        $this->seed();
    }

    public function down(): void
    {
        Schema::dropIfExists('faq_entries');
        Schema::dropIfExists('faq_categories');
    }

    /** Only into an empty FAQ, so re-running (or an admin's edits) is never overwritten. */
    private function seed(): void
    {
        if (DB::table('faq_categories')->exists()) {
            return;
        }

        $now = now();
        foreach (array_keys(self::SEED) as $i => $name) {
            $categoryId = DB::table('faq_categories')->insertGetId(['name' => $name, 'position' => $i + 1, 'created_at' => $now, 'updated_at' => $now]);
            foreach (self::SEED[$name] as $j => [$question, $answer]) {
                DB::table('faq_entries')->insert([
                    'faq_category_id' => $categoryId, 'question' => $question, 'answer' => $answer,
                    'position' => $j + 1, 'is_published' => true, 'created_at' => $now, 'updated_at' => $now,
                ]);
            }
        }
    }
};
