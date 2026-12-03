<?php

namespace App\Http\Controllers;

use App\Models\BloodRequest;
use App\Models\Pledge;
use App\Services\DonationWorkflow;
use App\Services\Matching;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Validation\Rule;

class StaffController
{
    public function loginForm()
    {
        return Auth::check() ? redirect('/') : view('staff.login');
    }

    public function login(Request $request)
    {
        $credentials = $request->validate(['email' => 'required|email', 'password' => 'required|string']);
        if (!Auth::attempt($credentials + ['role' => 'staff'])) {
            return back()->withErrors(['email' => 'Check your staff email and password.']);
        }
        $request->session()->regenerate();
        return redirect('/');
    }

    public function dashboard(Request $request)
    {
        abort_unless($request->user()->role === 'staff', 403);
        return view('staff.dashboard', ['hospital' => config('nabd.hospitals')[$request->user()->hospital]['name']]);
    }

    public function store(Request $request)
    {
        abort_unless($request->user()->role === 'staff', 403);
        $data = $request->validate([
            'blood_type' => ['required', Rule::in(Matching::TYPES)], 'units' => 'required|integer|min:1|max:20',
            'urgency' => ['required', Rule::in(['Standard', 'Urgent'])],
        ]);
        BloodRequest::create($data + ['hospital' => $request->user()->hospital]);
        return redirect('/')->with('notice', 'Request posted. Matching donors can now see it.');
    }

    public function close(Request $request, BloodRequest $bloodRequest, DonationWorkflow $workflow)
    {
        abort_unless($request->user()->role === 'staff', 403);
        $workflow->close($request->user(), $bloodRequest);
        return redirect('/')->with('notice', 'Request closed.');
    }

    public function complete(Request $request, Pledge $pledge, DonationWorkflow $workflow)
    {
        abort_unless($request->user()->role === 'staff', 403);
        $workflow->complete($request->user(), $pledge);
        return redirect('/')->with('notice', 'Donation recorded. The donor’s history is updated.');
    }

    public function logout(Request $request)
    {
        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();
        return redirect('/login');
    }
}
