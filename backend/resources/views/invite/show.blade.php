@extends('invite.layout')

@section('content')
    <h1>Set your password</h1>
    <form method="POST" action="/invite">
        @csrf
        <input type="hidden" name="token" value="{{ old('token', $token) }}">
        <label>Email
            <input type="email" name="email" value="{{ old('email', $email) }}" autocomplete="username" required>
        </label>
        <label>New password
            <input type="password" name="password" autocomplete="new-password" required aria-describedby="rules">
        </label>
        <small id="rules">At least 8 characters, with a letter and a number.</small>
        @error('password') <p class="error" role="alert">{{ $message }}</p> @enderror
        <label>Confirm password
            <input type="password" name="password_confirmation" autocomplete="new-password" required>
        </label>
        @if ($errors->has('token') || $errors->has('email'))
            <p class="error" role="alert">This link has expired. Ask an admin to send a new one.</p>
        @endif
        <button type="submit">Set password</button>
    </form>
@endsection
