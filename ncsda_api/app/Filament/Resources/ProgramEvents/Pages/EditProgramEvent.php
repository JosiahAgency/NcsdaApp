<?php

namespace App\Filament\Resources\ProgramEvents\Pages;

use App\Filament\Resources\ProgramEvents\ProgramEventResource;
use Filament\Actions\DeleteAction;
use Filament\Actions\ViewAction;
use Filament\Resources\Pages\EditRecord;

class EditProgramEvent extends EditRecord
{
    protected static string $resource = ProgramEventResource::class;

    protected function getHeaderActions(): array
    {
        return [
            ViewAction::make(),
            DeleteAction::make(),
        ];
    }
}
