<?php

namespace App\Filament\Resources\PeriodThemes\Pages;

use App\Filament\Resources\PeriodThemes\PeriodThemeResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;
use Filament\Support\Icons\Heroicon;

class ListPeriodThemes extends ListRecords
{
    protected static string $resource = PeriodThemeResource::class;

    public function getTitle(): string
    {
        return 'Yearly themes';
    }

    public function getSubheading(): ?string
    {
        return 'Choose a year to open its quarters, then continue into each month.';
    }

    protected function getHeaderActions(): array
    {
        return [
            CreateAction::make()
                ->label('Create yearly theme')
                ->icon(Heroicon::OutlinedPlus),
        ];
    }
}
