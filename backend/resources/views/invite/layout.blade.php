<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="robots" content="noindex">
    <title>StudyFuel</title>
    <link rel="icon" href="/brand/studyfuel-mark.svg" type="image/svg+xml">
    <link rel="stylesheet" href="/fonts/filament/filament/inter/index.css">
    <style>
        :root { color-scheme: light dark; --primary: #004AAD; --text: #1a1a1a; --bg: #f5f6f8; --card: #fff; --line: #c9ccd1; }
        @media (prefers-color-scheme: dark) { :root { --primary: #6b9cf0; --text: #f0f0f0; --bg: #101216; --card: #1a1d23; --line: #3a3f48; } }
        * { box-sizing: border-box; }
        body { margin: 0; min-height: 100vh; display: grid; place-items: center; padding: 1rem; background: var(--bg); color: var(--text); font: 16px/1.5 'Inter Variable', Inter, system-ui, sans-serif; }
        main { width: 100%; max-width: 24rem; background: var(--card); border: 1px solid var(--line); border-radius: .75rem; padding: 1.5rem; }
        img { width: 3rem; height: 3rem; }
        h1 { font-size: 1.25rem; margin: .75rem 0 1rem; }
        label { display: block; font-weight: 500; margin-top: 1rem; }
        input { width: 100%; margin-top: .25rem; padding: .625rem .75rem; font: inherit; color: inherit; background: transparent; border: 1px solid var(--line); border-radius: .5rem; }
        input:focus-visible, a:focus-visible, button:focus-visible { outline: 2px solid var(--primary); outline-offset: 2px; }
        button { width: 100%; margin-top: 1.5rem; padding: .75rem; font: inherit; font-weight: 600; color: #fff; background: #004AAD; border: 0; border-radius: .5rem; cursor: pointer; }
        .error { color: #b3261e; font-size: .875rem; margin: .5rem 0 0; }
        @media (prefers-color-scheme: dark) { .error { color: #f2b8b5; } }
        a { color: var(--primary); }
        small { color: inherit; opacity: .75; }
    </style>
</head>
<body>
<main>
    <img src="/brand/studyfuel-mark.svg" alt="StudyFuel">
    @yield('content')
</main>
</body>
</html>
