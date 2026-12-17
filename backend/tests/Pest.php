<?php

use App\Enums\EmailCodePurpose;
use App\Enums\OrderStatus;
use App\Enums\Role;
use App\Models\Food;
use App\Models\FoodRating;
use App\Models\Merchant;
use App\Models\MerchantHour;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Payment;
use App\Models\Tag;
use App\Models\User;
use App\Notifications\EmailCodeNotification;
use App\Payments\CaptureResult;
use App\Payments\FakeGateway;
use App\Payments\GatewayOrder;
use App\Payments\PaymentGateway;
use App\Payments\PaymentGatewayException;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Hashing\HashManager;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Notification;
use Illuminate\Support\Str;
use Tests\TestCase;

// Tests run against the real PostgreSQL `studyfuel_test` database (see phpunit.xml),
// so enum/CHECK-constraint behaviour matches production.
pest()->extend(TestCase::class)->use(RefreshDatabase::class)->in('Feature');

// Unit tests boot the app (for config()) but never touch the database.
pest()->extend(TestCase::class)->in('Unit');

const AUTH = '/api/v1/auth';
const MENU = '/api/v1/partner/foods';
const TAGS = '/api/v1/partner/tags';

/** Valid register body; override any field. */
function registerBody(array $override = []): array
{
    return array_merge([
        'name' => 'Aina Rahman',
        'email' => 'aina@student.example.edu',
        'phone' => '012-345 6789',
        'password' => 'secret123',
        'password_confirmation' => 'secret123',
        'device_name' => 'Pixel 8',
    ], $override);
}

/** The most recent 6-digit code mailed to the user for the purpose (needs Notification::fake()). */
function sentCode(User $user, EmailCodePurpose $purpose): string
{
    $code = null;
    Notification::assertSentTo($user, EmailCodeNotification::class, function ($n) use (&$code, $purpose) {
        if ($n->purpose === $purpose) {
            $code = $n->code;
        }

        return true;
    });

    return $code ?? throw new RuntimeException("No {$purpose->value} code was sent.");
}

function bearer(User $user): array
{
    return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
}

/** Swap in a hasher that counts check() calls; read the count from the returned object's `n`. */
function countHashChecks(): object
{
    $counter = new stdClass;
    $counter->n = 0;

    Hash::swap(new class($counter) extends HashManager
    {
        public function __construct(private object $counter)
        {
            parent::__construct(app());
        }

        public function check($value, $hashedValue, array $options = []): bool
        {
            $this->counter->n++;

            return parent::check($value, $hashedValue, $options);
        }
    });

    return $counter;
}

/** Auth headers of a verified user (a fresh student unless given). */
function browseHeaders(?User $user = null): array
{
    return bearer($user ?? User::factory()->create());
}

/** A merchant (and its owner account); override any column. */
function mkShop(array $attrs = []): Merchant
{
    return Merchant::factory()->create($attrs);
}

/** A food of the shop; `$tags` are tag names (created on demand). */
function mkFood(Merchant $shop, array $attrs = [], array $tags = []): Food
{
    $food = Food::factory()->create(['merchant_id' => $shop->id] + $attrs);
    $food->tags()->sync(array_map(fn (string $t) => mkTag($t)->id, $tags));

    return $food;
}

function mkTag(string $name): Tag
{
    return Tag::firstOrCreate(['slug' => Str::slug($name)], ['name' => strtolower($name)]);
}

/** An active shop open every day 08:00-22:00 campus time (add a break with `$hours` columns). */
function mkOpenShop(array $attrs = [], array $hours = []): Merchant
{
    $shop = mkShop($attrs);
    foreach (range(1, 7) as $weekday) {
        MerchantHour::factory()->create(['merchant_id' => $shop->id, 'weekday' => $weekday, 'opens_at' => '08:00', 'closes_at' => '22:00'] + $hours);
    }

    return $shop;
}

/** Request body of quote / create: `$lines` are [Food, quantity] pairs. */
function cartBody(Merchant $shop, array $lines): array
{
    return [
        'merchant_id' => $shop->id,
        'items' => array_map(fn (array $l) => ['food_id' => $l[0]->id, 'quantity' => $l[1]], $lines),
    ];
}

/** A user with the given role (`role` is not mass-assignable). */
function userWithRole(Role $role): User
{
    $user = User::factory()->create();
    $user->forceFill(['role' => $role])->save();

    return $user;
}

/** What pressing Approve on the fake PayPal page does. */
function approveFakePayment(int $orderId): void
{
    $payment = Payment::query()->where('order_id', $orderId)->firstOrFail();
    $payment->update(['payload' => ['approved' => true]]);
}

/** Replaces the gateway with one that is unreachable (capture calls are still counted). */
function gatewayDown(): FakeGateway
{
    $gateway = new class extends FakeGateway
    {
        public function createOrder(Order $order): GatewayOrder
        {
            throw new PaymentGatewayException('down');
        }

        public function capture(Payment $payment): CaptureResult
        {
            $this->captureCalls++;

            throw new PaymentGatewayException('down');
        }
    };
    app()->instance(PaymentGateway::class, $gateway);

    return $gateway;
}

/**
 * Whether routes/web.php registers a URI containing `$needle` when the app runs in `$env`. The file is loaded into a throwaway
 * router, in this process. (These tests used to boot `php artisan route:list` as a subprocess per environment: a full app boot
 * that timed out at the 60 s Process default whenever the machine was busy.)
 */
function webRoutedIn(string $env, string $needle): bool
{
    $app = app();
    $realRouter = \Illuminate\Support\Facades\Route::getFacadeRoot();
    $realEnv = $app['env'];
    $router = new \Illuminate\Routing\Router($app['events'], $app);

    $app['env'] = $env;
    \Illuminate\Support\Facades\Route::swap($router);
    try {
        require base_path('routes/web.php');
    } finally {
        \Illuminate\Support\Facades\Route::swap($realRouter);
        $app['env'] = $realEnv;
    }

    return collect($router->getRoutes()->getRoutes())->contains(fn ($route) => str_contains($route->uri(), $needle));
}

/** Freeze the clock at a campus wall-clock time (2026-11-30 is a Monday). */
function freezeAt(string $time): CarbonImmutable
{
    $at = CarbonImmutable::parse("2026-11-30 {$time}", 'Asia/Kuala_Lumpur');
    test()->travelTo($at);

    return $at;
}

/** An order of `$user` in `$status` with one line of `$food` (a new food when null); `$attrs` override order columns. */
function mkOrder(User $user, OrderStatus $status = OrderStatus::Paid, array $attrs = [], ?Food $food = null): Order
{
    $food ??= mkFood(mkShop());
    $order = Order::factory()->status($status)->create(['user_id' => $user->id, 'merchant_id' => $food->merchant_id] + $attrs);
    OrderItem::factory()->create(['order_id' => $order->id, 'food_id' => $food->id, 'name' => $food->name]);

    return $order;
}

/** A captured order in `$status` (2 x 5.00 of a food with stock 10), its payment holding a capture id. */
function mkRefundable(OrderStatus $status = OrderStatus::Paid, ?Food $food = null): Order
{
    $order = mkOrder(User::factory()->create(['name' => 'Aina Rahman']), $status, ['total_sen' => 1000], $food ?? mkFood(mkShop(['name' => 'Kopi Corner']), ['stock' => 10]));
    Payment::factory()->create([
        'order_id' => $order->id, 'status' => \App\Enums\PaymentStatus::Captured, 'amount_sen' => 1000, 'captured_at' => now(), 'capture_id' => 'FAKE-CAP-1',
    ]);

    return $order;
}

/** An order of a new student at `$shop` (partner tests). */
function mkPartnerOrder(Merchant $shop, OrderStatus $status = OrderStatus::Paid, array $attrs = []): Order
{
    return mkOrder(User::factory()->create(), $status, $attrs, mkFood($shop));
}

/** The first line of an order made by `mkOrder`. */
function lineOf(Order $order): OrderItem
{
    return $order->items()->firstOrFail();
}

/** Raw image bytes (jpeg|png|webp): left half red, right half blue; `$exif` splices a fake EXIF APP1 into a JPEG. */
function imageBytes(string $type, int $w, int $h, bool $exif = false): string
{
    $im = imagecreatetruecolor($w, $h);
    imagefill($im, 0, 0, 0xFF0000);
    imagefilledrectangle($im, intdiv($w, 2), 0, $w, $h, 0x0000FF);
    ob_start();
    match ($type) {
        'jpeg' => imagejpeg($im),
        'png' => imagepng($im),
        'webp' => imagewebp($im),
    };
    $bytes = ob_get_clean();

    if ($exif) {
        $payload = "Exif\0\0SECRET-GPS-DATA";
        $bytes = substr($bytes, 0, 2)."\xFF\xE1".pack('n', strlen($payload) + 2).$payload.substr($bytes, 2);
    }

    return $bytes;
}

const RED = [255, 0, 0];
const GREEN = [0, 255, 0];
const BLUE = [0, 0, 255];
const YELLOW = [255, 255, 0];

/** 300x200 image, quadrants TL red, TR green, BL blue, BR yellow, as JPEG (with a real EXIF Orientation APP1) or PNG. */
function quadrantBytes(string $type = 'jpeg', ?int $orientation = null, int $scale = 1): string
{
    $im = imagecreatetruecolor(300 * $scale, 200 * $scale);
    foreach ([[0, 0, 0xFF0000], [150, 0, 0x00FF00], [0, 100, 0x0000FF], [150, 100, 0xFFFF00]] as [$x, $y, $c]) {
        [$x, $y] = [$x * $scale, $y * $scale];
        imagefilledrectangle($im, $x, $y, $x + 150 * $scale - 1, $y + 100 * $scale - 1, $c);
    }
    ob_start();
    $type === 'png' ? imagepng($im) : imagejpeg($im, null, 100);
    $bytes = ob_get_clean();

    if ($orientation !== null) {
        // big-endian TIFF, IFD0 with one SHORT entry: tag 0x0112 (Orientation)
        $payload = "Exif\0\0MM\0*".pack('N', 8).pack('n', 1).pack('nnN', 0x0112, 3, 1).pack('n', $orientation)."\0\0".pack('N', 0);
        $bytes = substr($bytes, 0, 2)."\xFF\xE1".pack('n', strlen($payload) + 2).$payload.substr($bytes, 2);
    }

    return $bytes;
}

/** Fixed "now" for the PF-P4 sales tests: Thursday 2026-12-03 14:05:00 in the campus zone (06:05 UTC). */
function salesNow(): CarbonImmutable
{
    $at = CarbonImmutable::parse('2026-12-03 14:05:00', 'Asia/Kuala_Lumpur');
    test()->travelTo($at);

    return $at;
}

/**
 * An order of `$shop` paid at the campus-local time `$paidAt` (null = never paid), with `$lines` as [Food, quantity] pairs
 * (default: one 10.00 line). `$attrs` override the order columns.
 *
 * @param  list<array{Food, int}>  $lines
 */
function mkSale(Merchant $shop, ?string $paidAt, array $lines = [], OrderStatus $status = OrderStatus::Collected, array $attrs = [], ?User $user = null): Order
{
    $lines = $lines ?: [[mkFood($shop, ['price_sen' => 1000]), 1]];
    $order = Order::factory()->status($status)->create(array_merge([
        'user_id' => ($user ?? User::factory()->create())->id,
        'merchant_id' => $shop->id,
        'total_sen' => array_sum(array_map(fn ($l) => $l[0]->price_sen * $l[1], $lines)),
        'paid_at' => $paidAt === null ? null : CarbonImmutable::parse($paidAt, 'Asia/Kuala_Lumpur')->utc(), // Eloquent stores the wall clock as given
    ], $attrs));
    foreach ($lines as [$food, $quantity]) {
        OrderItem::factory()->create([
            'order_id' => $order->id, 'food_id' => $food->id, 'name' => $food->name,
            'unit_price_sen' => $food->price_sen, 'quantity' => $quantity, 'line_total_sen' => $food->price_sen * $quantity,
        ]);
    }

    return $order;
}

/** A rating of `$food` (own sale behind it) created and last updated at the campus-local time `$at`. */
function mkRating(Food $food, int $stars, string $at = '2026-12-03 10:00:00', ?string $comment = null, array $attrs = []): FoodRating
{
    $order = mkSale(Merchant::findOrFail($food->merchant_id), '2026-12-02 10:00:00', [[$food, 1]]);
    $time = CarbonImmutable::parse($at, 'Asia/Kuala_Lumpur')->utc();

    return FoodRating::factory()->forItem($order->items()->firstOrFail())
        ->create(array_merge(['stars' => $stars, 'comment' => $comment, 'created_at' => $time, 'updated_at' => $time], $attrs));
}

// ---- AdminFuel (docs/admin/af-p1-accounts.md) ----

/** An active admin; `$super` makes it a super admin. */
function mkAdmin(bool $super = false, array $attrs = []): User
{
    return User::factory()->admin($super)->create($attrs);
}

/** A not-yet-accepted partner (merchant-role user with a shop), or admin when `$role` says so. */
function mkInvited(Role $role = Role::Merchant): User
{
    $user = User::factory()->unverified()->create(['role' => $role]);
    $role === Role::Merchant && Merchant::factory()->create(['user_id' => $user->id]);

    return $user;
}

/** The token of the invite mail sent to `$user` (needs Notification::fake()); the last one if several. */
function inviteToken(User $user): string
{
    $sent = Notification::sent($user, App\Notifications\InviteNotification::class)->last();

    return $sent?->token ?? throw new RuntimeException('No invite was sent.');
}

/** Act as `$admin` inside the Filament panel for Livewire tests. */
function actingAsAdmin(User $admin): void
{
    test()->actingAs($admin);
    Filament\Facades\Filament::setCurrentPanel('admin');
}
