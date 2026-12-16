<?php

namespace App\Notifications;

use Illuminate\Bus\Queueable;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Notifications\Messages\MailMessage;
use Illuminate\Notifications\Notification;

/** Tells the student an admin refunded their order (docs/admin/af-p3-orders.md). Queued after commit; never names the admin. */
class OrderRefunded extends Notification implements ShouldQueue
{
    use Queueable;

    public function __construct(
        public readonly string $code,
        public readonly string $shop,
        public readonly int $amountSen,
        public readonly string $reason,
    ) {
        $this->afterCommit();
    }

    /** @return array<int, string> */
    public function via(object $notifiable): array
    {
        return ['mail'];
    }

    public function toMail(object $notifiable): MailMessage
    {
        return (new MailMessage)
            ->subject("Your StudyFuel order {$this->code} was refunded")
            ->greeting("Hi {$notifiable->name},")
            ->line("Your order {$this->code} at {$this->shop} was refunded: RM ".number_format($this->amountSen / 100, 2).'.')
            ->line("Reason: {$this->reason}")
            ->line('Refunds usually reach your original payment method within a few days.')
            ->line('Contact the StudyFuel team if you have questions.');
    }
}
