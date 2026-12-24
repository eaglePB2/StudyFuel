<?php

namespace App\Filament\Resources\Orders\Pages;

use App\Filament\Resources\Orders\OrderResource;
use App\Filament\Support\AccountActions;
use App\Models\Order;
use App\Services\Admin\Refunds;
use Filament\Actions\Action;
use Filament\Forms\Components\Textarea;
use Filament\Resources\Pages\ViewRecord;

class ViewOrder extends ViewRecord
{
    protected static string $resource = OrderResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Action::make('refund')->label('Refund…')->icon('heroicon-o-arrow-uturn-left')->color('danger')
                ->authorize('manage')
                ->visible(fn (Order $record) => Refunds::refundable($record))
                ->modalHeading('Refund this order')
                ->modalDescription(fn (Order $record) => 'Refund RM '.OrderResource::rm($record->payment->amount_sen)." to {$record->user->name} ({$record->user->email}). "
                    .(Refunds::restocks($record)
                        ? "Stock will be put back: the stall hasn't started this order."
                        : 'Stock stays as is: the stall has already prepared this order.')
                    .' The student is emailed the reason. This cannot be undone.')
                ->modalSubmitActionLabel(fn (Order $record) => 'Refund RM '.OrderResource::rm($record->payment->amount_sen))
                ->schema([Textarea::make('reason')->label('Reason')->required()->minLength(5)->maxLength(300)])
                ->action(function (Order $record, array $data, Action $action) {
                    AccountActions::guard(fn () => app(Refunds::class)->refund($record, $data['reason']));
                    $record->refresh()->load('user', 'merchant', 'payment', 'items'); // the page shows the refunded order now
                    // No refund id: the provider had already returned the money (refunded by hand), so we only recorded it.
                    $action->successNotificationTitle($record->payment->refund_id === null
                        ? 'Order marked refunded: the payment provider had already refunded this payment'
                        : 'Order refunded')->success();
                }),
        ];
    }
}
