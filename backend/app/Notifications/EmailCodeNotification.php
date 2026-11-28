<?php

namespace App\Notifications;

use App\Enums\EmailCodePurpose;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

class EmailCodeNotification extends Notification
{
    public function __construct(
        public readonly EmailCodePurpose $purpose,
        public readonly string $code,
        public readonly int $minutes,
    ) {}

    /** @return array<int, string> */
    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    public function toMail(object $notifiable): MailMessage
    {
        $verify = $this->purpose === EmailCodePurpose::Verify;

        return (new MailMessage)
            ->subject($verify ? 'Verify your StudyFuel email' : 'Reset your StudyFuel password')
            ->greeting("Hi {$notifiable->name},")
            ->line($verify ? 'Your email verification code is:' : 'Your password reset code is:')
            ->line("**{$this->code}**")
            ->line("It expires in {$this->minutes} minutes. If you did not ask for it, ignore this email.");
    }
}
