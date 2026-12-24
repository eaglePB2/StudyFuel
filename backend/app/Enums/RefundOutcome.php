<?php

namespace App\Enums;

/** What OrderCapture::refundIfPaid did for one dead order. */
enum RefundOutcome
{
    /** The money is (now) back with the student: refunded by us, earlier, or by hand at the provider. */
    case Refunded;

    /** Nothing to give back: never paid, or the order is paid or admin-refunded and not ours to undo. */
    case NothingToRefund;

    /** The student paid and the provider refused our refund. Stays `captured`; the next run tries again. */
    case Refused;
}
