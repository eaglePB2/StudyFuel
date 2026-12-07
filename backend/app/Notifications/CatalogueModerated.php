<?php

namespace App\Notifications;

use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

/** Tells a partner an admin hid or restored their shop, food or review (docs/admin/af-p2-catalogue.md). Queued; never names the admin. */
class CatalogueModerated extends Notification implements ShouldQueue
{
    use Queueable;

    /** @param string $what e.g. `Food "Nasi Lemak"`; $reason is null on a restore */
    public function __construct(public readonly string $what, public readonly bool $hidden, public readonly ?string $reason)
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
        $mail = (new MailMessage)
            ->subject($this->hidden ? 'Something of yours was hidden on StudyFuel' : 'Something of yours is visible again on StudyFuel')
            ->greeting("Hi {$notifiable->name},")
            ->line($this->hidden ? "An admin hid this from students: {$this->what}." : "An admin restored this: {$this->what}.");

        $this->reason && $mail->line("Reason: {$this->reason}");

        return $mail->line('Contact the StudyFuel team if you think this is a mistake.');
    }
}
