<?php

namespace App\Services;

use App\Models\BloodRequest;
use App\Models\User;

class Matching
{
    public const TYPES = ['O-', 'O+', 'A-', 'A+', 'B-', 'B+', 'AB-', 'AB+'];

    public function compatible(string $donor, string $recipient): bool
    {
        // The keys are recipient groups. This example is for red cells.
        $groups = ['O' => ['O'], 'A' => ['O', 'A'], 'B' => ['O', 'B'], 'AB' => ['O', 'A', 'B', 'AB']];
        $aboFits = in_array(substr($donor, 0, -1), $groups[substr($recipient, 0, -1)], true);
        $rhFits = str_ends_with($donor, '-') || str_ends_with($recipient, '+');
        return $aboFits && $rhFits;
    }

    public function waitDays(User $donor): int
    {
        if (!$donor->last_donated_on) {
            return 0;
        }
        $next = $donor->last_donated_on->addDays(config('nabd.interval_days'));
        return max(0, (int) today()->diffInDays($next, false));
    }

    public function distance(User $donor, BloodRequest $request): float
    {
        [$lat1, $lon1] = config('nabd.areas')[$donor->area];
        [$lat2, $lon2] = config('nabd.hospitals')[$request->hospital]['point'];
        $a = sin(deg2rad($lat2 - $lat1) / 2) ** 2
            + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin(deg2rad($lon2 - $lon1) / 2) ** 2;
        return 6371 * 2 * asin(sqrt(min(1, $a)));
    }

    public function matches(User $donor, BloodRequest $request): bool
    {
        return !$request->closed && $this->waitDays($donor) === 0
            && $this->compatible($donor->blood_type, $request->blood_type)
            && $this->distance($donor, $request) <= $donor->radius_km;
    }
}
