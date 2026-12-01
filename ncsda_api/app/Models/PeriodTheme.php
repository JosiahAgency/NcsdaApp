<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

class PeriodTheme extends Model
{
    protected $fillable = [
        'period_type',
        'year',
        'period_number',
        'title',
        'scripture',
        'blurb',
    ];

    public function scopeForPeriod(Builder $query, string $type, int $year, int $number): Builder
    {
        return $query
            ->where('period_type', $type)
            ->where('year', $year)
            ->where('period_number', $number);
    }

    protected function casts(): array
    {
        return [
            'year' => 'integer',
            'period_number' => 'integer',
        ];
    }
}
