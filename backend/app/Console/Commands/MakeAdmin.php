<?php

namespace App\Console\Commands;

use App\Enums\AccountStatus;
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

        $this->line($user->accountStatus() === AccountStatus::Invited ? "Invite sent to {$user->email}" : "{$user->email} is already an active admin; no invite sent");

        return self::SUCCESS;
    }
}
