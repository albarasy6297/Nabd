@extends('layout')
@section('title', 'Staff sign in')
@section('content')
<section class="login">
    <h1>Staff sign in</h1>
    <p>Post blood requests and follow donor responses.</p>
    <form method="post" action="/login" class="stack">
        @csrf
        <label>Email<input name="email" type="email" autocomplete="username" required value="{{ old('email') }}"></label>
        <label>Password<input name="password" type="password" autocomplete="current-password" required></label>
        <button>Sign in</button>
    </form>
    @env('local') <p class="hint">Classroom account<br><strong>staff@example.test</strong><br>Password <strong>Nabd-demo-26</strong></p> @endenv
</section>
@endsection
