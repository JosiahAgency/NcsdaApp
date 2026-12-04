<?php

namespace App\Filament\Resources\PeriodThemes\Pages;

use App\Filament\Resources\PeriodThemes\PeriodThemeResource;
use Filament\Actions\ViewAction;
use Filament\Resources\Pages\EditRecord;

class EditPeriodTheme extends EditRecord
{
    protected static string $resource = PeriodThemeResource::class;

    public function getTitle(): string
    {
        $record = $this->getRecord();

        return 'Edit '.($record->period_type === 'year' ? $record->year : $record->periodLabel()).' theme';
    }

    protected function getHeaderActions(): array
    {
        return [
            ViewAction::make(),
        ];
    }

    protected function getAllRelationManagers(): array
    {
        return [];
    }

    protected function getRedirectUrl(): string
    {
        return PeriodThemeResource::getUrl('view', ['record' => $this->getRecord()]);
    }

    protected function getSavedNotificationTitle(): ?string
    {
        return 'Theme saved';
    }
}
