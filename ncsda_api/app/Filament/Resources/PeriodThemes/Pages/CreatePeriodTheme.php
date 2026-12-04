<?php

namespace App\Filament\Resources\PeriodThemes\Pages;

use App\Filament\Resources\PeriodThemes\PeriodThemeResource;
use App\Filament\Resources\PeriodThemes\Schemas\PeriodThemeForm;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\CreateRecord;
use Filament\Schemas\Schema;

class CreatePeriodTheme extends CreateRecord
{
    protected static string $resource = PeriodThemeResource::class;

    public function form(Schema $schema): Schema
    {
        return PeriodThemeForm::configureYear($schema);
    }

    public function getTitle(): string
    {
        return 'Create yearly theme';
    }

    protected function getCreatedNotificationTitle(): ?string
    {
        return Notification::make()
            ->success()
            ->title('Yearly theme created')
            ->body('Its 4 quarters and 12 months are ready to fill in.');
    }

    protected function mutateFormDataBeforeCreate(array $data): array
    {
        return [
            ...$data,
            'period_type' => 'year',
            'period_number' => 0,
            'parent_id' => null,
        ];
    }
}
