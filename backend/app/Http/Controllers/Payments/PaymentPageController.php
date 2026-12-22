<?php

namespace App\Http\Controllers\Payments;

use App\Http\Controllers\Controller;
use App\Models\Payment;
use App\Payments\PaymentUrls;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

/**
 * Plain pages for the payment round trip. The app watches its web view for the return/cancel URLs and never
 * shows these; they exist in case a browser does load them.
 */
class PaymentPageController extends Controller
{
    public function returned(): Response
    {
        return $this->page('Payment received. You can close this page.');
    }

    public function cancelled(): Response
    {
        return $this->page('Payment cancelled. You can close this page.');
    }

    /** Dev-only card-payment demo page (route exists only with the demo driver, local/testing). Neutral on purpose: no provider branding. */
    public function demoCard(Request $request, string $id): Response|RedirectResponse
    {
        $payment = Payment::query()->where('driver', 'fake')->where('provider_order_id', $id)->with('order')->firstOrFail();

        if ($request->query('action') === 'approve') {
            $payment->update(['payload' => ['approved' => true] + ($payment->payload ?? [])]);

            return redirect()->away(PaymentUrls::return($payment->order));
        }
        if ($request->query('action') === 'cancel') {
            return redirect()->away(PaymentUrls::cancel($payment->order));
        }

        $approve = e($request->url().'?action=approve');
        $cancel = e($request->url().'?action=cancel');

        return $this->page(
            "<strong>Card payment (demo)</strong></p><p>No real card is used and no money moves.</p><p><a class=\"btn\" href=\"{$approve}\">Pay</a> <a class=\"btn alt\" href=\"{$cancel}\">Cancel</a>",
            'Card payment (demo)',
        );
    }

    private function page(string $html, string $title = 'StudyFuel'): Response
    {
        $css = 'body{font:18px system-ui,sans-serif;margin:32px 20px;color:#222}.btn{display:inline-block;padding:14px 28px;margin-right:12px;border-radius:8px;background:#1b5e20;color:#fff;text-decoration:none}.alt{background:#fff;color:#1b5e20;border:2px solid #1b5e20}';

        return response("<!doctype html><html><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"><title>{$title}</title><style>{$css}</style></head><body><p>{$html}</p></body></html>");
    }
}
