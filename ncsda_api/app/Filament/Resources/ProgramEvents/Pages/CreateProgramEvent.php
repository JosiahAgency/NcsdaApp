<?php

namespace App\Filament\Resources\ProgramEvents\Pages;

use App\Filament\Resources\ProgramEvents\ProgramEventResource;
use Filament\Resources\Pages\CreateRecord;

class CreateProgramEvent extends CreateRecord
{
    protected static string $resource = ProgramEventResource::class;
}
