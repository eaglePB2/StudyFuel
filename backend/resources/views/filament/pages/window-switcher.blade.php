@php
    use App\Services\PlatformSales;

    $active = $this->activeWindow();
@endphp

<div role="group" aria-label="Sales window" class="dashboard-window">
    <x-filament::button.group>
        @foreach (PlatformSales::LABELS as $key => $label)
            <x-filament::button
                wire:click="$set('window', '{{ $key }}')"
                :color="$key === $active ? 'primary' : 'gray'"
                :outlined="$key !== $active"
                :aria-pressed="$key === $active ? 'true' : 'false'"
                size="sm"
            >
                {{ $label }}
            </x-filament::button>
        @endforeach
    </x-filament::button.group>
</div>
