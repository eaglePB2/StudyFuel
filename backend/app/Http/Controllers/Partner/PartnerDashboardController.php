<?php

namespace App\Http\Controllers\Partner;

use App\Http\Controllers\Controller;
use App\Http\Requests\Partner\DashboardRequest;
use App\Http\Resources\PartnerReviewResource;
use App\Services\PartnerSales;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Symfony\Component\HttpFoundation\StreamedResponse;

/** docs/api/partner-dashboard-v1.md. Always the caller's own shop. */
class PartnerDashboardController extends Controller
{
    public function show(DashboardRequest $request): JsonResponse
    {
        return response()->json(['data' => $this->sales($request)->dashboard()]);
    }

    public function reviews(Request $request): AnonymousResourceCollection
    {
        $sales = new PartnerSales($request->user()->merchant, 'today');

        return PartnerReviewResource::collection($sales->reviews()->paginate(20)->withQueryString());
    }

    public function export(DashboardRequest $request): StreamedResponse
    {
        $sales = $this->sales($request);
        $name = 'studyfuel-sales-'.$sales->range.'-'.now($sales->zone)->format('Y-m-d').'.csv';

        $response = response()->streamDownload(function () use ($sales) {
            $out = fopen('php://output', 'w');
            fwrite($out, "\xEF\xBB\xBF");
            fputcsv($out, ['order_code', 'paid_at', 'status', 'customer', 'food', 'quantity', 'unit_price_rm', 'line_total_rm'], ',', '"', '');
            // shortcut: the window (at most 30 days of one stall) is held in memory, switch to lazy chunks if a stall outgrows that.
            foreach ($sales->exportOrders()->get() as $order) {
                foreach ($order->items as $item) {
                    fputcsv($out, [
                        self::text($order->code),
                        $order->paid_at->toImmutable()->setTimezone($sales->zone)->format('Y-m-d H:i'),
                        $order->status->value,
                        self::text($order->user->reviewerName()),
                        self::text($item->name),
                        $item->quantity,
                        self::ringgit($item->unit_price_sen),
                        self::ringgit($item->line_total_sen),
                    ], ',', '"', '');
                }
            }
            fclose($out);
        }, $name, ['Content-Type' => 'text/csv; charset=UTF-8']);
        $response->headers->set('Content-Disposition', "attachment; filename=\"{$name}\""); // quoted, as the contract shows

        return $response;
    }

    private function sales(DashboardRequest $request): PartnerSales
    {
        return new PartnerSales($request->user()->merchant, $request->validated('range'));
    }

    /** Spreadsheet formulas start with = + - @ tab or CR: the apostrophe makes the cell plain text. */
    private static function text(string $cell): string
    {
        return $cell !== '' && str_contains("=+-@\t\r", $cell[0]) ? "'".$cell : $cell;
    }

    /** 850 -> "8.50", integers only. */
    private static function ringgit(int $sen): string
    {
        return intdiv($sen, 100).'.'.str_pad((string) ($sen % 100), 2, '0', STR_PAD_LEFT);
    }
}
