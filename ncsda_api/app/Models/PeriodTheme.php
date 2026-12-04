<?php

namespace App\Models;

use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Arr;
use Illuminate\Support\HtmlString;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class PeriodTheme extends Model
{
    public const REQUIRED_FIELDS = [
        'title' => 'title',
        'scripture' => 'scripture',
        'ellen_white_quotation' => 'Ellen White quotation',
    ];
    protected $fillable = [
        'parent_id',
        'period_type',
        'year',
        'period_number',
        'title',
        'scripture',
        'ellen_white_quotation',
        'description',
    ];
    protected ?array $incompleteCache = null;

    protected static function booted(): void
    {
        static::saving(function (PeriodTheme $theme): void {
            if ($theme->period_type === 'year') {
                $theme->parent_id = null;
                $theme->period_number = 0;

                return;
            }

            $expectedParentType = match ($theme->period_type) {
                'quarter' => 'year',
                'month' => 'quarter',
                default => null,
            };
            $validPeriodNumber = match ($theme->period_type) {
                'quarter' => $theme->period_number >= 1 && $theme->period_number <= 4,
                'month' => $theme->period_number >= 1 && $theme->period_number <= 12,
                default => false,
            };

            $parent = $theme->parent_id === null
                ? null
                : static::query()->find($theme->parent_id);

            if (!$validPeriodNumber) {
                throw ValidationException::withMessages([
                    'period_number' => 'Choose a valid quarter or month.',
                ]);
            }

            if ($expectedParentType === null || $parent?->period_type !== $expectedParentType) {
                throw ValidationException::withMessages([
                    'parent_id' => 'Choose a parent theme at the previous level.',
                ]);
            }

            $theme->year = $parent->year;
        });

        static::created(function (PeriodTheme $theme): void {
            if ($theme->period_type !== 'year') {
                return;
            }

            for ($quarterNumber = 1; $quarterNumber <= 4; $quarterNumber++) {
                $quarter = $theme->children()->create([
                    'period_type' => 'quarter',
                    'period_number' => $quarterNumber,
                    'title' => '',
                    'scripture' => '',
                ]);

                for ($monthNumber = (($quarterNumber - 1) * 3) + 1; $monthNumber <= ($quarterNumber * 3); $monthNumber++) {
                    $quarter->children()->create([
                        'period_type' => 'month',
                        'period_number' => $monthNumber,
                        'title' => '',
                        'scripture' => '',
                    ]);
                }
            }
        });
    }

    public function children(): HasMany
    {
        return $this->hasMany(self::class, 'parent_id');
    }

    public function parent(): BelongsTo
    {
        return $this->belongsTo(self::class, 'parent_id');
    }

    public function getPeriodLabelAttribute(): string
    {
        return $this->periodLabel();
    }

    public function periodLabel(): string
    {
        return match ($this->period_type) {
            'year' => 'Year',
            'quarter' => 'Q' . $this->period_number,
            'month' => CarbonImmutable::create(2000, $this->period_number, 1)->format('F'),
            default => ucfirst($this->period_type),
        };
    }

    public function parentOptionLabel(): string
    {
        return $this->period_type === 'year'
            ? (string)$this->year
            : 'Q' . $this->period_number . ' - ' . $this->year;
    }

    public function scopeForPeriod(Builder $query, string $type, int $year, int $number): Builder
    {
        return $query
            ->where('period_type', $type)
            ->where('year', $year)
            ->where('period_number', $number);
    }

    public function scopeFilled(Builder $query): Builder
    {
        return $query
            ->where('title', '!=', '')
            ->where('scripture', '!=', '')
            ->where('ellen_white_quotation', '!=', '');
    }

    public function scopeUnfilled(Builder $query): Builder
    {
        return $query->whereNotIn('id', static::query()->filled()->select('id'));
    }

    public function isComplete(): bool
    {
        return $this->isFilled() && array_sum($this->incompleteCounts()) === 0;
    }

    public function isFilled(): bool
    {
        return $this->missingFields() === [];
    }

    /** @return array<int, string> e.g. ['scripture', 'Ellen White quotation'] */
    public function missingFields(): array
    {
        return collect(self::REQUIRED_FIELDS)
            ->filter(fn(string $label, string $field): bool => blank($this->{$field}))
            ->values()
            ->all();
    }

    /** @return array{quarter: int, month: int} Incomplete records beneath this one. */
    public function incompleteCounts(): array
    {
        if ($this->incompleteCache !== null) {
            return $this->incompleteCache;
        }

        if ($this->period_type === 'month') {
            return $this->incompleteCache = ['quarter' => 0, 'month' => 0];
        }

        // Reuse withCount() results from the list query when present (no N+1).
        $quarters = $this->attributes['incomplete_quarters_count'] ?? null;
        $months = $this->attributes['incomplete_months_count'] ?? null;

        if ($this->period_type === 'quarter' && $months !== null) {
            return $this->incompleteCache = ['quarter' => 0, 'month' => (int)$months];
        }

        if ($this->period_type === 'year' && $quarters !== null && $months !== null) {
            return $this->incompleteCache = ['quarter' => (int)$quarters, 'month' => (int)$months];
        }

        $relation = $this->period_type === 'year' ? $this->descendants() : $this->children();
        $rows = $relation->unfilled()
            ->selectRaw('period_type, count(*) as total')
            ->groupBy('period_type')
            ->pluck('total', 'period_type');

        return $this->incompleteCache = [
            'quarter' => (int)($rows['quarter'] ?? 0),
            'month' => (int)($rows['month'] ?? 0),
        ];
    }

    public function descendants(): HasMany
    {
        return $this->hasMany(self::class, 'year', 'year')->where('period_type', '!=', 'year');
    }

    /** @return array<int, string> Short badges, e.g. ['Needs scripture', '2 quarters incomplete', '5 months incomplete'] */
    public function completionBadges(): array
    {
        $badges = [];

        if ($missing = $this->missingFields()) {
            $badges[] = 'Needs ' . Arr::join($missing, ', ', ' and ');
        }

        $counts = $this->incompleteCounts();

        foreach (['quarter', 'month'] as $type) {
            if ($counts[$type] > 0) {
                $badges[] = $counts[$type] . ' ' . Str::plural($type, $counts[$type]) . ' incomplete';
            }
        }

        return $badges ?: ['Complete'];
    }

    /** Callout title, e.g. "Still to complete: the year itself, 2 quarters and 5 months" */
    public function incompleteSummary(): string
    {
        $counts = $this->incompleteCounts();
        $parts = [];

        if (!$this->isFilled()) {
            $parts[] = $this->period_type === 'year' ? 'the year itself' : 'this ' . $this->period_type;
        }

        foreach (['quarter', 'month'] as $type) {
            if ($counts[$type] > 0) {
                $parts[] = $counts[$type] . ' ' . Str::plural($type, $counts[$type]);
            }
        }

        return 'Still to complete: ' . Arr::join($parts, ', ', ' and ');
    }

    /** One line per gap: "Q2 needs scripture and Ellen White quotation". */
    public function gapDetails(int $limit = 6): HtmlString
    {
        $related = match ($this->period_type) {
            'year' => $this->descendants(),
            'quarter' => $this->children(),
            default => null,
        };

        $gaps = collect($this->isFilled() ? [] : [$this])
            ->concat($related?->unfilled()->orderByDesc('period_type')->orderBy('period_number')->get() ?? []);

        $lines = $gaps->take($limit)->map(fn(self $gap): string => ($gap->is($this) ? 'This ' . $this->period_type : $gap->periodLabel())
            . ' needs ' . Arr::join($gap->missingFields(), ', ', ' and '));

        if ($gaps->count() > $limit) {
            $lines->push('…and ' . ($gaps->count() - $limit) . ' more');
        }

        return new HtmlString($lines->map(fn(string $line): string => e($line))->implode('<br>'));
    }

    public function timelineColor(): string
    {
        return match ($this->timelineStatus()) {
            'Current' => 'success',
            'Upcoming' => 'info',
            default => 'gray',
        };
    }

    public function timelineStatus(): string
    {
        [$startMonth, $span] = match ($this->period_type) {
            'quarter' => [(((int)$this->period_number - 1) * 3) + 1, 3],
            'month' => [(int)$this->period_number, 1],
            default => [1, 12],
        };

        $start = CarbonImmutable::create((int)$this->year, $startMonth, 1)->startOfMonth();
        $end = $start->addMonths($span)->subSecond();

        return match (true) {
            now()->between($start, $end) => 'Current',
            now()->lt($start) => 'Upcoming',
            default => 'Past',
        };
    }

    public function fullLabel(): string
    {
        return $this->period_type === 'year'
            ? (string)$this->year
            : $this->periodLabel() . ' ' . $this->year;
    }

    /** First record still needing content: quarters first ('quarter' > 'month' alphabetically), then by period. */
    public function nextUnfilled(): ?self
    {
        $scope = match ($this->period_type) {
            'year' => $this->descendants(),
            'quarter' => $this->children(),
            default => null,
        };

        return $scope?->unfilled()->orderByDesc('period_type')->orderBy('period_number')->first();
    }

    protected function casts(): array
    {
        return [
            'parent_id' => 'integer',
            'year' => 'integer',
            'period_number' => 'integer',
        ];
    }
}
