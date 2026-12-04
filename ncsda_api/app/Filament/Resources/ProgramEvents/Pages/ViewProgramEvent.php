<?php

namespace App\Filament\Resources\ProgramEvents\Pages;

use App\Filament\Resources\ProgramEvents\ProgramEventResource;
use Filament\Actions\EditAction;
use Filament\Resources\Pages\ViewRecord;

class ViewProgramEvent extends ViewRecord
{
    protected static string $resource = ProgramEventResource::class;

    protected function getHeaderActions(): array
    {
        return [
            EditAction::make(),
        ];
    }
}
