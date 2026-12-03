<div wire:poll.5s>
@forelse($requests as $request)
    <article class="panel" wire:key="request-{{ $request->id }}">
        <div class="request-title"><h3>{{ $request->blood_type }} red cells</h3>
            <span class="badge">{{ $request->closed ? 'Closed' : $request->urgency }}</span></div>
        <p>#{{ $request->id }} · {{ $request->units }} {{ Str::plural('unit', $request->units) }} needed ·
            {{ $request->pledges->where('status','accepted')->count() }} accepted ·
            {{ $request->pledges->where('status','completed')->count() }} completed ·
            {{ $request->pledges->where('status','declined')->count() }} declined</p>
        @foreach($request->pledges->where('status','accepted') as $pledge)
            <div class="pledge"><span><strong>{{ $pledge->donor->name }}</strong>
                @if($pledge->donor->phone) · {{ $pledge->donor->phone }} @endif</span>
                <form method="post" action="/responses/{{ $pledge->id }}/complete">@csrf<button>Record donation</button></form></div>
        @endforeach
        @unless($request->closed)
            <form method="post" action="/requests/{{ $request->id }}/close">@csrf<button class="quiet">Close request</button></form>
        @endunless
    </article>
@empty
    <p>Your hospital has no requests yet. Use the form above to post one.</p>
@endforelse
</div>
