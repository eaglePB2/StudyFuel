<?php

namespace App\Notifications;

use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

/** The one-time set-password link of an admin or partner account (docs/admin/af-p1-accounts.md). Queued. */
class InviteNotification extends Notification implements ShouldQueue
{
    use Queueable;

    public function __construct(public readonly string $token, public readonly bool $reset = false)
    {
        $this->afterCommit();
    }

    /** @return array<int, string> */
    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    public function toMail(object $notifiable): MailMessage
    {
        $url = route('invite.show', ['token' => $this->token, 'email' => $notifiable->email]);
        $hours = config('auth.passwords.invites.expire') / 60;

        return (new MailMessage)
            ->subject($this->reset ? 'Reset your AdminFuel password' : 'Set up your StudyFuel account')
            ->greeting("Hi {$notifiable->name},")
            ->line($this->reset ? 'Use the link below to choose a new password.' : 'An admin created an account for you. Use the link below to choose your password.')
            ->action('Set password', $url)
            ->line("The link works once and expires in {$hours} hours. If you did not expect this, ignore this email.");
    }
}
