<?php

namespace App\Http\Controllers;

use App\Enums\Role;
use App\Models\User;
use App\Support\Email;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\Str;
use Illuminate\Validation\Rules\Password as PasswordRule;
use Illuminate\View\View;

/** The set-password page behind an invite or an admin password reset link (docs/admin/af-p1-accounts.md). */
class InviteController extends Controller
{
    private const DUMMY_HASH = '$2y$12$usesomesillystringfore7hnbRJHxXVLeakoG8K30oukPsA.ztMG'; // fixed bcrypt of nothing real

    private const EXPIRED = 'This link has expired. Ask an admin to send a new one.';

    /** Always renders the form: whether the token is good is only decided on submit, so this page reveals nothing. */
    public function show(Request $request, string $token): View
    {
        return view('invite.show', ['token' => $token, 'email' => (string) $request->query('email')]);
    }

    public function store(Request $request): View|RedirectResponse
    {
        $data = $request->validate([
            'token' => ['required', 'string', 'max:200'],
            'email' => ['required', 'string', 'max:255'],
            // Same rules as `register` in docs/api/auth-v1.md.
            'password' => ['required', 'string', 'confirmed', PasswordRule::min(8)->letters()->numbers()],
        ]);

        $user = User::where('email', Email::normalise($data['email']))
            ->whereIn('role', [Role::Admin, Role::Merchant])->whereNull('deactivated_at')->first();

        // Unknown email, deactivated account, bad, expired or used token: all the same answer.
        // Unknown email: burn one hash check anyway, so response time doesn't tell which emails have invites.
        $user ?: Hash::check($data['token'], self::DUMMY_HASH);
        $status = $user ? Password::broker('invites')->reset(
            ['email' => $user->email, 'token' => $data['token']] + ['password' => $data['password']],
            function (User $user, string $password): void {
                $user->forceFill(['password' => $password, 'email_verified_at' => $user->email_verified_at ?? now(), 'remember_token' => Str::random(60)])->save();
                $user->tokens()->delete();
            },
        ) : null;

        if ($status !== Password::PASSWORD_RESET) {
            return view('invite.message', ['message' => self::EXPIRED]);
        }

        return $user->role === Role::Admin
            ? redirect('/admin/login')
            : view('invite.message', ['message' => 'Your account is ready. Sign in on the StudyFuel app']);
    }
}
