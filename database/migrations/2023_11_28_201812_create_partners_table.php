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
            $table->string('email')->unique(); //for partner login
            $table->string('business_email')->unique();//for display the business_email to member
            //$table->string('password');
            $table->string('partner_name'); //owner name
            $table->string('partner_image');
            $table->text('tags');
            $table->string('business_name');
            $table->string('location'); //change to address location like unit, name (eg:G1 ,Plaza Siswa)
            $table->decimal('rating', 3, 2);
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
