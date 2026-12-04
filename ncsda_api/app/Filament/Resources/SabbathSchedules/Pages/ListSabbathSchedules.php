<?php

namespace App\Filament\Resources\SabbathSchedules\Pages;

use App\Filament\Resources\SabbathSchedules\SabbathScheduleResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class ListSabbathSchedules extends ListRecords
{
    protected static string $resource = SabbathScheduleResource::class;

    protected function getHeaderActions(): array
    {
        return [
            CreateAction::make(),
        ];
    }
}
