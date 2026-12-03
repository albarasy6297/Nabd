@extends('layout')
@section('title', 'Blood requests')
@section('content')
<p class="eyebrow">{{ $hospital }}</p>
<h1>Blood requests</h1>
<section class="panel">
    <h2>Post a request</h2>
    <form method="post" action="/requests" class="form-row">
        @csrf
        <label>Recipient red-cell group<select name="blood_type">@foreach(\App\Services\Matching::TYPES as $type)<option>{{ $type }}</option>@endforeach</select></label>
        <label>Units needed<input type="number" name="units" value="1" min="1" max="20" required></label>
        <label>Urgency<select name="urgency"><option>Urgent</option><option>Standard</option></select></label>
        <button>Post request</button>
    </form>
</section>
<h2>Response board</h2>
<livewire:request-board />
@endsection
