<?php

use App\Enums\Role;
use App\Models\Order;
use Illuminate\Support\Facades\Gate;

it('lets every admin open the list and a view page, and nobody else', function () {
    $order = mkRefundable();
    $urls = ['/admin/orders', "/admin/orders/{$order->id}"];
    foreach ($urls as $url) {
        $this->get($url)->assertRedirect('/admin/login');
    }
    foreach ($urls as $url) {
        foreach ([Role::Student, Role::Merchant] as $role) {
            $this->actingAs(userWithRole($role))->get($url)->assertForbidden();
        }
        $this->actingAs(mkAdmin(attrs: ['deactivated_at' => now()]))->get($url)->assertForbidden();
        $this->actingAs(mkAdmin())->get($url)->assertOk();
    }
});

it('puts Orders in the Sales navigation group and offers no create, edit or delete', function () {
    $admin = mkAdmin();
    $order = mkRefundable();

    $this->actingAs($admin)->get('/admin/orders')->assertSee('Sales')->assertDontSee('/admin/orders/create');
    $this->get("/admin/orders/{$order->id}/edit")->assertNotFound();
    $this->get('/admin/orders/create')->assertNotFound();
    foreach (['create', 'update', 'delete'] as $ability) {
        expect(Gate::forUser($admin)->allows($ability, Order::class))->toBeFalse();
    }
});
