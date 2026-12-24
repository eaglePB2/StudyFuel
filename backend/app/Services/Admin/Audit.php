<?php

namespace App\Services\Admin;

use App\Models\AdminAuditLog;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Arr;

/**
 * The one writer of admin_audit_logs. Call it inside the DB transaction of the change it records.
 * record() is a no-op without a signed-in admin (the make-admin command has none to attribute).
 * recordSystem() is for automatic actions with no human behind them (admin_id null, shown as "System").
 */
class Audit
{
    /** Never stored, even if a caller passes them. */
    private const SECRETS = ['password', 'password_confirmation', 'remember_token', 'token', 'code'];

    /** @param array<string, array{mixed, mixed}> $changes {field: [old, new]} */
    public function record(string $action, ?Model $subject = null, array $changes = []): void
    {
        $adminId = auth()->id();
        if ($adminId === null) {
            return;
        }

        $this->write($adminId, $action, $subject, $changes);
    }

    /** @param array<string, array{mixed, mixed}> $changes {field: [old, new]} */
    public function recordSystem(string $action, ?Model $subject = null, array $changes = []): void
    {
        $this->write(null, $action, $subject, $changes);
    }

    /** @param array<string, array{mixed, mixed}> $changes */
    private function write(?int $adminId, string $action, ?Model $subject, array $changes): void
    {
        $changes = Arr::except($changes, self::SECRETS);

        AdminAuditLog::create([
            'admin_id' => $adminId,
            'action' => $action,
            'subject_type' => $subject?->getMorphClass(),
            'subject_id' => $subject?->getKey(),
            'changes' => $changes ?: null,
            'ip' => request()->ip(),
        ]);
    }

    /**
     * {field: [old, new]} for the attributes that differ. Datetimes become ISO strings.
     *
     * @param  array<string, mixed>  $old
     * @param  array<string, mixed>  $new
     * @return array<string, array{mixed, mixed}>
     */
    public static function diff(array $old, array $new): array
    {
        $out = [];
        foreach ($new as $field => $value) {
            if (($old[$field] ?? null) != $value) {
                $out[$field] = [$old[$field] ?? null, $value];
            }
        }

        return $out;
    }
}
