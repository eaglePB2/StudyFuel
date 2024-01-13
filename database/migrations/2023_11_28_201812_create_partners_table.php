<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('partners', function (Blueprint $table) {
            $table->id();
            $table->string('firebase_token')->nullable()->unique()->default(null)->comment('when the user is come from app then we will store the firebase token here');
            $table->string('email')->unique()->nullable(); //for partner login
            $table->string('phone')->unique()->nullable();
            $table->string('partner_name')->nullable(); //owner name
            $table->string('partner_image')->nullable();
            $table->text('tags')->nullable();
            $table->string('shop_name')->unique()->nullable();
            $table->string('shop_email')->unique()->nullable();//for display the business_email to member
            $table->string('shop_phone')->unique()->nullable();//for display the business_phone to member
            $table->string('address')->nullable(); //change to address location like unit, name (eg:G1 ,Plaza Siswa)
            $table->boolean('is_break')->default(false);
            $table->string('random_code')->nullable(); //for generate the random code for the partner
            // $table->decimal('rating', 3, 2)->default(0);
            $table->softDeletes();// Soft delete column
            $table->timestamps(); // 'created' and 'modified' timestamps
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('partners');
    }
};
