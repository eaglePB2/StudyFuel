<?php

use App\Filament\Resources\Admins\Pages\ListAdmins;
use App\Filament\Resources\Partners\Pages\ListPartners;
use App\Filament\Resources\Students\Pages\ListStudents;
use App\Models\AdminAuditLog;
use App\Models\User;
use App\Support\Csv;
use Filament\Actions\Testing\TestAction;
use Livewire\Livewire;

it('prefixes formula-looking cells with a quote', function (string $cell, string $expected) {
    expect(Csv::cell($cell))->toBe($expected);
})->with([
    ['=SUM(A1)', "'=SUM(A1)"], ['+SUM(1)', "'+SUM(1)"], ['+1+1', "'+1+1"], ['+6012-345 6789', '+6012-345 6789'], ['+60 (12) 345', '+60 (12) 345'], ['0123456789', '0123456789'], ['+', "'+"], ['-1', "'-1"], ['@cmd', "'@cmd"],
    ["\tTab", "'\tTab"], ["\rCR", "'\rCR"],
    ['plain', 'plain'], ['a=b', 'a=b'], ['', ''],
]);

it('writes UTF-8 with a BOM and the escaped cells', function () {
    ob_start();
    Csv::download('x.csv', ['Name', 'Note'], [['=evil()', 'Ünï, "quoted"']])->sendContent();
    $csv = ob_get_clean();

    expect($csv)->toStartWith("\xEF\xBB\xBFName,Note\n")->toContain("'=evil()")->toContain('"Ünï, ""quoted"""');
});

it('exports the current filtered students, escaped, with one audit entry carrying the row count', function () {
    actingAsAdmin(mkAdmin());
    User::factory()->create(['name' => '=HYPERLINK("x")']);
    User::factory()->deactivated()->create(['name' => 'Gone']);

    Livewire::test(ListStudents::class)
        ->filterTable('status', 'Deactivated')
        ->callAction(TestAction::make('export')->table())
        ->assertFileDownloaded('students.csv');

    $entry = AdminAuditLog::where('action', 'export.students')->firstOrFail();
    expect($entry->changes)->toBe(['rows' => [null, 1]])->and($entry->subject_id)->toBeNull();
});

it('exports partners, and admins for a super admin only', function () {
    $super = mkAdmin(true);
    actingAsAdmin($super);
    mkShop();

    Livewire::test(ListPartners::class)->callAction(TestAction::make('export')->table())->assertFileDownloaded('partners.csv');
    Livewire::test(ListAdmins::class)->callAction(TestAction::make('export')->table())->assertFileDownloaded('admins.csv');

    expect(AdminAuditLog::orderBy('id')->get()->map(fn ($e) => [$e->action, $e->changes['rows'][1]])->all())
        ->toBe([['export.partners', 1], ['export.admins', 1]]);

    actingAsAdmin(mkAdmin());
    Livewire::test(ListAdmins::class)->assertForbidden();
});
