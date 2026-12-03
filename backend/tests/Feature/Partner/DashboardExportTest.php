<?php

use App\Enums\OrderStatus;
use App\Models\User;
use Carbon\CarbonImmutable;

const EXPORT = '/api/v1/partner/dashboard/export';
const CSV_HEADER = 'order_code,paid_at,status,customer,food,quantity,unit_price_rm,line_total_rm';

beforeEach(function () {
    salesNow();
    $this->shop = mkShop();
    $this->headers = bearer($this->shop->user);
});

function exportCsv(string $range = 'today'): array
{
    $response = test()->getJson(EXPORT.'?range='.$range, test()->headers)->assertOk();
    $body = $response->streamedContent();

    return [$response, $body, array_map('str_getcsv', array_filter(explode("\n", substr($body, 3))))];
}

it('sends a BOM, the header row and attachment headers', function () {
    [$response, $body] = exportCsv('7d');

    expect($response->headers->get('Content-Type'))->toBe('text/csv; charset=UTF-8')
        ->and($response->headers->get('Content-Disposition'))->toContain('attachment')->toContain('filename="studyfuel-sales-7d-2026-12-03.csv"')
        ->and(substr($body, 0, 3))->toBe("\xEF\xBB\xBF")
        ->and(trim(substr($body, 3)))->toBe(CSV_HEADER);
});

it('names the file by the local date, not the UTC date', function () {
    $this->travelTo(CarbonImmutable::parse('2026-12-04 00:30:00', 'Asia/Kuala_Lumpur')); // still 12-03 in UTC

    $this->getJson(EXPORT.'?range=today', $this->headers)->assertOk()
        ->assertHeader('Content-Disposition', 'attachment; filename="studyfuel-sales-today-2026-12-04.csv"');
});

it('writes one row per line of each sale in the window, by paid_at then line order', function () {
    $nasi = mkFood($this->shop, ['name' => 'Nasi Lemak', 'price_sen' => 850]);
    $teh = mkFood($this->shop, ['name' => 'Teh', 'price_sen' => 5]);
    $user = User::factory()->create(['name' => 'Aina binti Rahman']);
    $late = mkSale($this->shop, '2026-12-03 13:00:00', [[$teh, 2]], OrderStatus::Paid, user: $user);
    $early = mkSale($this->shop, '2026-12-03 09:07:59', [[$nasi, 2], [$teh, 1]], OrderStatus::Collected, user: $user);
    mkSale($this->shop, '2026-12-02 09:00:00'); // before today
    mkSale($this->shop, null, status: OrderStatus::PendingPayment);
    mkSale(mkShop(), '2026-12-03 10:00:00');

    [, , $rows] = exportCsv();

    expect($rows)->toBe([
        explode(',', CSV_HEADER),
        [$early->code, '2026-12-03 09:07', 'collected', 'Aina R.', 'Nasi Lemak', '2', '8.50', '17.00'],
        [$early->code, '2026-12-03 09:07', 'collected', 'Aina R.', 'Teh', '1', '0.05', '0.05'],
        [$late->code, '2026-12-03 13:00', 'paid', 'Aina R.', 'Teh', '2', '0.05', '0.10'],
    ]);
});

it('formats money from sen without floats', function (int $sen, string $rm) {
    $food = mkFood($this->shop, ['price_sen' => $sen]);
    mkSale($this->shop, '2026-12-03 09:00:00', [[$food, 1]]);

    [, , $rows] = exportCsv();

    expect($rows[1][6])->toBe($rm)->and($rows[1][7])->toBe($rm);
})->with([[850, '8.50'], [5, '0.05'], [0, '0.00'], [100, '1.00'], [123456, '1234.56']]);

it('quotes commas, quotes and newlines like fputcsv', function () {
    $food = mkFood($this->shop, ['name' => 'Mee, "Special"']);
    mkSale($this->shop, '2026-12-03 09:00:00', [[$food, 1]]);

    [, $body, $rows] = exportCsv();

    expect($body)->toContain('"Mee, ""Special"""')->and($rows[1][4])->toBe('Mee, "Special"');
});

it('prefixes formula-like text cells with an apostrophe', function (string $name) {
    $food = mkFood($this->shop, ['name' => $name]);
    $user = User::factory()->create(['name' => $name]);
    $order = mkSale($this->shop, '2026-12-03 09:00:00', [[$food, 1]], user: $user);

    [, $body] = exportCsv();
    $rows = array_map('str_getcsv', explode("\n", substr($body, 3)));

    $customer = $user->reviewerName(); // trimmed, so a leading tab or CR is gone from it
    expect($rows[1][4])->toBe("'".$name)->and($rows[1][3])->toBe(str_contains('=+-@	', $customer[0]) ? "'".$customer : $customer);
})->with(['=SUM(A1)', '+1', '-2', '@cmd', "\tTab", "\rCR"]);

it('leaves harmless text alone', function () {
    $food = mkFood($this->shop, ['name' => 'Kopi-O']);
    mkSale($this->shop, '2026-12-03 09:00:00', [[$food, 1]]);

    expect(exportCsv()[2][1][4])->toBe('Kopi-O');
});

it('422s on a bad range', function (string $query) {
    $this->getJson(EXPORT.$query, $this->headers)->assertUnprocessable()->assertJsonValidationErrors('range');
})->with(['', '?range=all', '?range=1d']);

it('throttles to 10 a minute per user: the 11th is 429', function () {
    foreach (range(1, 10) as $i) {
        $this->getJson(EXPORT.'?range=today', $this->headers)->assertOk();
    }

    $this->getJson(EXPORT.'?range=today', $this->headers)->assertTooManyRequests();
    $this->getJson(EXPORT.'?range=today', bearer(mkShop()->user))->assertOk(); // another stall has its own allowance
});
