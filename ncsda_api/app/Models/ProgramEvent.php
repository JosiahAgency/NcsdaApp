<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

class ProgramEvent extends Model
{
    protected $fillable = [
        'title',
        'description',
        'start_at',
        'end_at',
        'place',
        'ministry',
        'is_recurring',
        'recurrence_rule',
    ];

    public function scopeBetween(Builder $query, string $from, string $to): Builder
    {
        return $query
            ->where('start_at', '>=', $from)
            ->where('start_at', '<=', $to);
    }

    public function scopeMinistry(Builder $query, ?string $ministry): Builder
    {
        if ($ministry === null || $ministry === '') {
            return $query;
        }

        return $query->where('ministry', $ministry);
    }

    protected function casts(): array
    {
        return [
            'start_at' => 'datetime',
            'end_at' => 'datetime',
            'is_recurring' => 'boolean',
        ];
    }
}
