<?php

namespace App\Filament\Resources\SabbathSchedules\Schemas;

use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Schemas\Schema;

class SabbathScheduleForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                DatePicker::make('sabbath_date')
                    ->required(),
                TextInput::make('occasion')
                    ->default(null),
                TextInput::make('theme')
                    ->required(),
                TextInput::make('scripture')
                    ->required(),
                TextInput::make('speaker')
                    ->required(),
                TextInput::make('bulletin_url')
                    ->url()
                    ->default(null),
                Textarea::make('order_of_service')
                    ->default(null)
                    ->columnSpanFull(),
            ]);
    }
}
