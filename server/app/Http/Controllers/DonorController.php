<?php

namespace App\Http\Controllers;

use App\Models\BloodRequest;
use App\Models\Pledge;
use App\Models\User;
use App\Services\DonationWorkflow;
use App\Services\Matching;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

class DonorController
{
    public function login(Request $request)
    {
        $data = $request->validate(['email' => 'required|email', 'password' => 'required|string']);
        $user = User::where('email', strtolower($data['email']))->where('role', 'donor')->first();
        abort_unless($user && Hash::check($data['password'], $user->password), 422, 'Check your donor email and password.');
        return $this->token($user);
    }

    public function register(Request $request)
    {
        $request->merge(['email' => strtolower((string) $request->input('email'))]);
        $data = $request->validate([
            'name' => 'required|string|max:60', 'email' => 'required|email|max:160|unique:users,email',
            'password' => 'required|string|min:8|max:72', 'blood_type' => ['required', Rule::in(Matching::TYPES)],
            'area' => ['required', Rule::in(array_keys(config('nabd.areas')))],
            'last_donated_on' => 'nullable|date_format:Y-m-d|before_or_equal:today',
        ]);
        return $this->token(User::create($data));
    }

    private function token(User $user)
    {
        $token = $user->createToken('nabd-phone', ['donor'], now()->addDays(7));
        return response()->json(['token' => $token->plainTextToken, 'id' => $user->id]);
    }

    public function home(Request $request, Matching $matching)
    {
        $user = $this->donor($request);
        $hospital = config('nabd.hospitals');
        $open = BloodRequest::where('closed', false)->with(['pledges' => fn ($q) => $q->where('user_id', $user->id)])
            ->withCount(['pledges as reserved' => fn ($q) => $q->whereIn('status', ['accepted', 'completed'])])->get();
        $cards = [];
        foreach ($open as $item) {
            $status = $item->pledges->first()?->status;
            $free = max(0, $item->units - $item->reserved);
            if ($status !== 'accepted' && (!$matching->matches($user, $item) || (!$free && !$status))) {
                continue;
            }
            $site = $hospital[$item->hospital];
            $cards[] = [
                'id' => $item->id, 'hospital' => $site['name'], 'blood_type' => $item->blood_type,
                'urgency' => $item->urgency, 'units' => $item->units, 'free' => $free,
                'km' => round($matching->distance($user, $item), 1), 'status' => $status ?? 'new',
                'address' => $status === 'accepted' ? $site['address'] : null,
                'point' => $status === 'accepted' ? $site['point'] : null,
            ];
        }
        $history = Pledge::where('user_id', $user->id)->where('status', 'completed')
            ->with('bloodRequest')->latest('completed_at')->get()->map(fn ($p) => [
                'hospital' => $hospital[$p->bloodRequest->hospital]['name'], 'date' => $p->completed_at->toDateString(),
            ]);
        return [
            'profile' => $user->only('id', 'name', 'blood_type', 'area', 'radius_km', 'phone') + [
                'last_donated_on' => $user->last_donated_on?->toDateString(), 'wait_days' => $matching->waitDays($user),
            ],
            'requests' => collect($cards)->sortBy([['km', 'asc'], ['id', 'desc']])->values(),
            'history' => $history,
        ];
    }

    public function profile(Request $request)
    {
        $user = $this->donor($request);
        $data = $request->validate([
            'blood_type' => ['required', Rule::in(Matching::TYPES)], 'area' => ['required', Rule::in(array_keys(config('nabd.areas')))],
            'radius_km' => 'required|integer|min:1|max:100', 'phone' => ['nullable', 'regex:/^[+0-9 ()-]{6,25}$/'],
        ]);
        $user->update($data);
        return response()->noContent();
    }

    public function respond(Request $request, BloodRequest $bloodRequest, DonationWorkflow $workflow)
    {
        $data = $request->validate(['decision' => ['required', Rule::in(['accepted', 'declined'])]]);
        $workflow->respond($this->donor($request), $bloodRequest, $data['decision']);
        return response()->noContent();
    }

    public function logout(Request $request)
    {
        $this->donor($request)->currentAccessToken()?->delete();
        return response()->noContent();
    }

    private function donor(Request $request): User
    {
        abort_unless($request->user()->role === 'donor', 403);
        return $request->user();
    }
}
