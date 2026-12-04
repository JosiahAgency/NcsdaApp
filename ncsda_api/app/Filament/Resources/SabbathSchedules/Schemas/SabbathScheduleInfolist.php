<?php

namespace App\Filament\Resources\SabbathSchedules\Schemas;

use Filament\Infolists\Components\TextEntry;
use Filament\Schemas\Schema;

class SabbathScheduleInfolist
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                TextEntry::make('sabbath_date')
                    ->date(),
                TextEntry::make('occasion')
                    ->placeholder('-'),
                TextEntry::make('theme'),
                TextEntry::make('scripture'),
                TextEntry::make('speaker'),
                TextEntry::make('bulletin_url')
                    ->placeholder('-'),
                TextEntry::make('order_of_service')
                    ->placeholder('-')
                    ->columnSpanFull(),
                TextEntry::make('created_at')
                    ->dateTime()
                    ->placeholder('-'),
                TextEntry::make('updated_at')
                    ->dateTime()
                    ->placeholder('-'),
            ]);
    }
}
