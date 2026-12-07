<?php

namespace App\Console\Dev;

use App\Models\Food;
use App\Models\Merchant;
use Illuminate\Console\Command;

/**
 * Dev hook for the app's integration test: one food of the demo shop Kopi Corner shown as hidden by an admin.
 * Registered only in local/testing (AppServiceProvider). Idempotent; writes no audit entry (no admin signed in).
 */
class DemoAdminHide extends Command
{
    public const SHOP = 'Kopi Corner (demo)';

    public const REASON = 'Demo: photo breaks the house rules';

    protected $signature = 'studyfuel:demo-admin-hide {--restore : Put the food back on the menu}';

    protected $description = 'Dev only: hide the first food of Kopi Corner (demo) as an admin would; --restore undoes it';

    public function handle(): int
    {
        $shop = Merchant::where('name', self::SHOP)->first();
        $food = $shop?->foods()->where('is_active', true)->orderBy('id')->first(); // hiding keeps is_active, so a rerun finds the same food
        if (! $food) {
            $this->error('Seed the demo shops first: php artisan db:seed');

            return self::FAILURE;
        }

        $hide = ! $this->option('restore');
        $food->forceFill(['admin_hidden_at' => $hide ? ($food->admin_hidden_at ?? now()) : null, 'admin_hidden_reason' => $hide ? self::REASON : null])->save();
        $this->info($food->name.': '.($hide ? 'hidden by admin' : 'restored'));

        return self::SUCCESS;
    }
}
