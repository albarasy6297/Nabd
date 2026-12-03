<?php

namespace App\Livewire;

use App\Models\BloodRequest;
use Livewire\Component;

class RequestBoard extends Component
{
    public function render()
    {
        $staff = auth()->user();
        abort_unless($staff && $staff->role === 'staff', 403);
        $requests = BloodRequest::where('hospital', $staff->hospital)
            ->with('pledges.donor')->orderBy('closed')->latest('id')->get();
        return view('livewire.request-board', ['requests' => $requests]);
    }
}
