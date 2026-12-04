<?php

namespace App\Filament\Resources\ProgramEvents\Schemas;

use Filament\Forms\Components\DateTimePicker;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Schemas\Schema;

class ProgramEventForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                TextInput::make('title')
                    ->required(),
                Textarea::make('description')
                    ->default(null)
                    ->columnSpanFull(),
                DateTimePicker::make('start_at')
                    ->required(),
                DateTimePicker::make('end_at')
                    ->required(),
                TextInput::make('place')
                    ->required(),
                TextInput::make('ministry')
                    ->required(),
                Toggle::make('is_recurring')
                    ->required(),
                TextInput::make('recurrence_rule')
                    ->default(null),
            ]);
    }
}
