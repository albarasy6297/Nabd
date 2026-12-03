<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::create('users', function (Blueprint $t) {
            $t->id();
            $t->string('name');
            $t->string('email')->unique();
            $t->string('password');
            $t->string('role')->default('donor');
            $t->string('hospital')->nullable();
            $t->string('blood_type')->nullable();
            $t->string('area')->default('Campus');
            $t->unsignedSmallInteger('radius_km')->default(10);
            $t->string('phone')->nullable();
            $t->date('last_donated_on')->nullable();
            $t->rememberToken();
            $t->timestamps();
        });
        Schema::create('personal_access_tokens', function (Blueprint $t) {
            $t->id();
            $t->morphs('tokenable');
            $t->string('name');
            $t->string('token', 64)->unique();
            $t->text('abilities')->nullable();
            $t->timestamp('last_used_at')->nullable();
            $t->timestamp('expires_at')->nullable()->index();
            $t->timestamps();
        });
        Schema::create('blood_requests', function (Blueprint $t) {
            $t->id();
            $t->string('hospital');
            $t->string('blood_type');
            $t->unsignedSmallInteger('units');
            $t->string('urgency');
            $t->boolean('closed')->default(false);
            $t->timestamps();
        });
        Schema::create('pledges', function (Blueprint $t) {
            $t->id();
            $t->foreignId('user_id')->constrained()->cascadeOnDelete();
            $t->foreignId('blood_request_id')->constrained()->cascadeOnDelete();
            $t->string('status');
            $t->timestamp('completed_at')->nullable();
            $t->unique(['user_id', 'blood_request_id']);
            $t->timestamps();
        });
    }

    public function down(): void
    {
        foreach (['pledges', 'blood_requests', 'personal_access_tokens', 'users'] as $table) {
            Schema::dropIfExists($table);
        }
    }
};
