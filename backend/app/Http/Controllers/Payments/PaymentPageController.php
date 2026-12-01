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

    /** Dev-only stand-in for PayPal's approval page (route exists only with the fake driver, local/testing). */
    public function fakePayPal(Request $request, string $id): Response|RedirectResponse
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

        return $this->page("Fake PayPal (dev only). <a href=\"{$approve}\">Approve</a> | <a href=\"{$cancel}\">Cancel</a>");
    }

    private function page(string $html): Response
    {

        return response("<!doctype html><html><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width, initial-scale=1\"><title>StudyFuel</title></head><body><p>{$html}</p></body></html>");
    }
}
