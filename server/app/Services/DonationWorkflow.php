<?php

namespace App\Services;

use App\Models\BloodRequest;
use App\Models\Pledge;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class DonationWorkflow
{
    public function __construct(private Matching $matching) {}

    public function respond(User $user, BloodRequest $request, string $decision): void
    {
        DB::transaction(function () use ($user, $request, $decision) {
            $request = BloodRequest::lockForUpdate()->findOrFail($request->id);
            $donor = User::lockForUpdate()->findOrFail($user->id);
            $pledge = Pledge::firstOrNew(['user_id' => $donor->id, 'blood_request_id' => $request->id]);
            if ($pledge->status === $decision) {
                return;
            }
            abort_if($request->closed || $pledge->status === 'completed', 409, 'This request has ended.');
            $withdrawing = $pledge->status === 'accepted' && $decision === 'declined';
            abort_unless($withdrawing || $this->matching->matches($donor, $request), 409, 'This request no longer matches your profile.');
            if ($decision === 'accepted') {
                abort_if($request->pledges()->whereIn('status', ['accepted', 'completed'])->count() >= $request->units, 409, 'All places have been filled.');
                abort_if(Pledge::where('user_id', $donor->id)->where('status', 'accepted')->exists(), 409, 'You already accepted another request.');
            }
            $pledge->status = $decision;
            $pledge->save();
        }, 3);
    }

    public function complete(User $staff, Pledge $pledge): void
    {
        DB::transaction(function () use ($staff, $pledge) {
            $request = BloodRequest::lockForUpdate()->findOrFail($pledge->blood_request_id);
            abort_unless($request->hospital === $staff->hospital, 403);
            $donor = User::lockForUpdate()->findOrFail($pledge->user_id);
            $pledge->refresh();
            if ($pledge->status === 'completed') {
                return;
            }
            abort_if($request->closed || $pledge->status !== 'accepted', 409, 'Only an accepted response can be completed.');
            $pledge->update(['status' => 'completed', 'completed_at' => now()]);
            $donor->update(['last_donated_on' => today()]);
            if ($request->pledges()->where('status', 'completed')->count() >= $request->units) {
                $request->update(['closed' => true]);
            }
        }, 3);
    }

    public function close(User $staff, BloodRequest $request): void
    {
        DB::transaction(function () use ($staff, $request) {
            $request = BloodRequest::lockForUpdate()->findOrFail($request->id);
            abort_unless($request->hospital === $staff->hospital, 403);
            $request->update(['closed' => true]);
            $request->pledges()->where('status', 'accepted')->update(['status' => 'cancelled']);
        }, 3);
    }
}
