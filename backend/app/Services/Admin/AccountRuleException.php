<?php

namespace App\Services\Admin;

use RuntimeException;

/** A refused account action (self-deactivation, last super admin, ...). The message is safe to show the admin. */
class AccountRuleException extends RuntimeException {}
