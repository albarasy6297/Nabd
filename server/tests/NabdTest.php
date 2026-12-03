<?php

namespace Tests;

use App\Models\BloodRequest;
use App\Models\Pledge;
use App\Models\User;
use App\Services\DonationWorkflow;
use App\Services\Matching;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;

class NabdTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed();
    }

    public function test_the_red_cell_table_in_both_directions(): void
    {
        $allowed = [
            'O-' => ['O-'], 'O+' => ['O-', 'O+'],
            'A-' => ['O-', 'A-'], 'A+' => ['O-', 'O+', 'A-', 'A+'],
            'B-' => ['O-', 'B-'], 'B+' => ['O-', 'O+', 'B-', 'B+'],
            'AB-' => ['O-', 'A-', 'B-', 'AB-'], 'AB+' => Matching::TYPES,
        ];
        foreach ($allowed as $recipient => $donors) {
            foreach (Matching::TYPES as $donor) {
                $this->assertSame(in_array($donor, $donors, true), app(Matching::class)->compatible($donor, $recipient));
            }
        }
    }

    public function test_radius_and_contact_interval_filter_new_requests(): void
    {
        $sara = User::where('role', 'donor')->firstOrFail();
        $request = BloodRequest::firstOrFail();
        $match = app(Matching::class);
        $sara->radius_km = 1;
        $this->assertFalse($match->matches($sara, $request));
        $sara->radius_km = 10;
        $sara->last_donated_on = today()->subDays(89);
        $this->assertSame(1, $match->waitDays($sara));
        $this->assertFalse($match->matches($sara, $request));
        $sara->last_donated_on = today()->subDays(90);
        $this->assertTrue($match->matches($sara, $request));
    }

    public function test_a_donor_can_decline_accept_and_see_a_recorded_donation(): void
    {
        $donor = User::where('role', 'donor')->firstOrFail();
        $staff = User::where('role', 'staff')->firstOrFail();
        $request = BloodRequest::create(['hospital' => 'central', 'blood_type' => 'O-', 'units' => 1, 'urgency' => 'Urgent']);
        Sanctum::actingAs($donor);
        $path = "/api/requests/{$request->id}/response";
        $this->postJson($path, ['decision' => 'declined'])->assertNoContent();
        $this->postJson($path, ['decision' => 'accepted'])->assertNoContent();
        $this->postJson($path, ['decision' => 'accepted'])->assertNoContent();
        $this->assertDatabaseCount('pledges', 1);
        $this->assertTrue(collect($this->getJson('/api/home')->json('requests'))->contains(fn ($r) => $r['id'] === $request->id && $r['address'] !== null));
        $pledge = Pledge::firstOrFail();
        app(DonationWorkflow::class)->complete($staff, $pledge);
        app(DonationWorkflow::class)->complete($staff, $pledge);
        $this->assertTrue($request->fresh()->closed);
        $this->assertSame(today()->toDateString(), $donor->fresh()->last_donated_on->toDateString());
        Sanctum::actingAs($donor->fresh());
        $this->getJson('/api/home')->assertJsonPath('profile.wait_days', 90)->assertJsonCount(1, 'history');
    }

    public function test_staff_sees_accepted_contact_and_only_their_hospital(): void
    {
        $donor = User::where('role', 'donor')->firstOrFail();
        $donor->update(['phone' => '555 0100']);
        $staff = User::where('role', 'staff')->firstOrFail();
        $central = BloodRequest::where('hospital', 'central')->firstOrFail();
        $harbour = BloodRequest::where('hospital', 'harbour')->firstOrFail();
        $this->actingAs($staff, 'web')->get('/')->assertOk()->assertDontSee('555 0100');
        app(DonationWorkflow::class)->respond($donor, $central, 'accepted');
        $this->get('/')->assertSee('555 0100')->assertSee('Record donation');
        $this->post("/requests/{$harbour->id}/close")->assertForbidden();
        $this->post('/requests', ['blood_type' => 'B+', 'units' => 1, 'urgency' => 'Urgent'])->assertRedirect('/');
        $this->post("/responses/".Pledge::firstOrFail()->id."/complete")->assertRedirect('/');
        $this->get('/')->assertDontSee('555 0100')->assertSee('1 completed');
    }

    public function test_registration_login_validation_and_role_checks(): void
    {
        $this->getJson('/api/home')->assertUnauthorized();
        $this->postJson('/api/register', [])->assertUnprocessable();
        $this->postJson('/api/register', ['name' => 'Demo', 'email' => 'new@example.test',
            'password' => 'Demo-pass-1', 'blood_type' => 'B+', 'area' => 'Campus', 'role' => 'staff'])->assertOk()->assertJsonStructure(['token']);
        $donor = User::where('email', 'new@example.test')->firstOrFail();
        $this->assertSame('donor', $donor->role);
        $this->postJson('/api/login', ['email' => 'staff@example.test', 'password' => 'Nabd-demo-26'])->assertUnprocessable();
        Sanctum::actingAs($donor);
        $this->putJson('/api/profile', ['radius_km' => 0])->assertUnprocessable();
        $central = BloodRequest::where('hospital', 'central')->firstOrFail();
        $this->postJson("/api/requests/{$central->id}/response", ['decision' => 'accepted'])->assertConflict();
    }
}
