<?php

namespace App\Filament\Resources\SabbathSchedules\Pages;

use App\Filament\Resources\SabbathSchedules\SabbathScheduleResource;
use Filament\Actions\EditAction;
use Filament\Resources\Pages\ViewRecord;

class ViewSabbathSchedule extends ViewRecord
{
    protected static string $resource = SabbathScheduleResource::class;

    protected function getHeaderActions(): array
    {
        return [
            EditAction::make(),
        ];
    }
}
