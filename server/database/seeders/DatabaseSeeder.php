<?php

namespace Database\Seeders;

use App\Models\BloodRequest;
use App\Models\User;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        if (!app()->environment(['local', 'testing'])) {
            return;
        }
        User::firstOrCreate(['email' => 'sara@example.test'], [
            'name' => 'Sara', 'password' => 'Nabd-demo-26', 'blood_type' => 'O-',
            'area' => 'Campus', 'radius_km' => 10, 'last_donated_on' => today()->subDays(120),
        ]);
        $staff = User::firstOrNew(['email' => 'staff@example.test']);
        if (!$staff->exists) {
            $staff->fill(['name' => 'Ahmed', 'password' => 'Nabd-demo-26']);
            $staff->role = 'staff';
            $staff->hospital = 'central';
            $staff->save();
        }
        BloodRequest::firstOrCreate(['hospital' => 'central', 'blood_type' => 'O-', 'units' => 2, 'urgency' => 'Urgent']);
        BloodRequest::firstOrCreate(['hospital' => 'harbour', 'blood_type' => 'A+', 'units' => 1, 'urgency' => 'Standard']);
    }
}
