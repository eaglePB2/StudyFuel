<?php

it('reports ok when the database answers', function () {
    $this->getJson('/api/health')
        ->assertOk()
        ->assertExactJson(['status' => 'ok', 'db' => 'ok']);
});

it('reports 503 and db down when the database is unreachable', function () {
    // Real connection failure, not a mock: a copy of the pgsql connection aimed at a closed port.
    // It is a separate connection so RefreshDatabase's transaction on `pgsql` is untouched; the
    // default is restored before teardown because RefreshDatabase rolls back on the default.
    $default = config('database.default');
    config([
        'database.connections.broken' => [...config('database.connections.pgsql'), 'host' => '127.0.0.1', 'port' => 1],
        'database.default' => 'broken',
    ]);

    try {
        $this->getJson('/api/health')
            ->assertStatus(503)
            ->assertExactJson(['status' => 'error', 'db' => 'down']);
    } finally {
        config(['database.default' => $default]);
    }
});
