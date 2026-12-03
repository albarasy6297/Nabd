<!doctype html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>@yield('title') · Nabd</title>
    <link rel="stylesheet" href="/nabd.css">
    @livewireStyles
</head>
<body>
<header><div class="wrap top"><strong class="brand">Nabd</strong><span>Hospital workspace</span>
    @auth <form class="end" method="post" action="/logout">@csrf<button class="quiet">Sign out</button></form> @endauth
</div></header>
<main class="wrap">
    @if(session('notice')) <p class="notice" role="status">{{ session('notice') }}</p> @endif
    @if($errors->any()) <p class="error" role="alert">{{ $errors->first() }}</p> @endif
    @yield('content')
</main>
@livewireScripts
</body></html>
