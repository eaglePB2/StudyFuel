<?php

namespace App\Console\Commands;

use App\Services\Admin\AccountRuleException;
use App\Services\Admin\Accounts;
use Illuminate\Console\Command;

/** The first super admin (docs/admin/af-p1-accounts.md). Prints no token and no password. */
class MakeAdmin extends Command
{
    protected $signature = 'studyfuel:make-admin {email} {name}';

    protected $description = 'Create a super admin (or promote an admin) and send the invite link';

    public function handle(Accounts $accounts): int
    {
        try {
            $user = $accounts->makeSuperAdmin($this->argument('email'), $this->argument('name'));
        } catch (AccountRuleException $e) {
            $this->error($e->getMessage());

            return self::FAILURE;
        }

        $this->line("Invite sent to {$user->email}");

        return self::SUCCESS;
    }
}
