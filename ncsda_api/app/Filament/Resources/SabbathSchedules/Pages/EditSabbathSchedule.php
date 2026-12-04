<?php

namespace App\Filament\Resources\SabbathSchedules\Pages;

use App\Filament\Resources\SabbathSchedules\SabbathScheduleResource;
use Filament\Actions\DeleteAction;
use Filament\Actions\ViewAction;
use Filament\Resources\Pages\EditRecord;

class EditSabbathSchedule extends EditRecord
{
    protected static string $resource = SabbathScheduleResource::class;

    protected function getHeaderActions(): array
    {
        return [
            ViewAction::make(),
            DeleteAction::make(),
        ];
    }
}
