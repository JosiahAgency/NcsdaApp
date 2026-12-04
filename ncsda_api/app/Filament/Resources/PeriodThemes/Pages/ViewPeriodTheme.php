<?php

namespace App\Filament\Resources\PeriodThemes\Pages;

use App\Filament\Resources\PeriodThemes\PeriodThemeResource;
use App\Filament\Resources\PeriodThemes\RelationManagers\ChildrenRelationManager;
use App\Models\PeriodTheme;
use Filament\Actions\Action;
use Filament\Actions\EditAction;
use Filament\Resources\Pages\ViewRecord;
use Filament\Support\Icons\Heroicon;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Arr;

class ViewPeriodTheme extends ViewRecord
{
    protected static string $resource = PeriodThemeResource::class;

    public function getTitle(): string
    {
        $record = $this->getRecord();

        return match ($record->period_type) {
            'year' => "{$record->year} Yearly Theme",
            'quarter' => "Q{$record->period_number} Theme · {$record->year}",
            'month' => "{$record->periodLabel()} Theme · {$record->year}",
            default => $record->title ?: 'Period Theme',
        };
    }

    public function getSubheading(): ?string
    {
        $record = $this->getRecord();

        return match ($record->period_type) {
            'year' => 'Annual overview — open a quarter to continue into its months.',
            'quarter' => 'Quarterly overview — open a month to view its theme.',
            'month' => "Monthly theme · {$record->parent?->periodLabel()} · {$record->year}",
            default => 'Theme details and hierarchy.',
        };
    }

    public function getBreadcrumbs(): array
    {
        $record = $this->getRecord()->loadMissing('parent.parent');
        $crumbs = [PeriodThemeResource::getUrl() => 'Yearly themes'];

        $trail = collect([$record->parent?->parent, $record->parent])->filter();

        foreach ($trail as $ancestor) {
            $crumbs[PeriodThemeResource::getUrl('view', ['record' => $ancestor])] = $ancestor->period_type === 'year'
                ? (string)$ancestor->year
                : $ancestor->periodLabel();
        }

        $crumbs[] = $record->period_type === 'year' ? (string)$record->year : $record->periodLabel();

        return $crumbs;
    }

    protected function getHeaderActions(): array
    {
        $record = $this->getRecord();
        $previous = $this->sibling('previous');
        $next = $this->sibling('next');
        $gap = $record->nextUnfilled();

        return [
            Action::make('previous')
                ->hiddenLabel()
                ->icon(Heroicon::OutlinedChevronLeft)
                ->iconButton()
                ->color('gray')
                ->tooltip('Previous ' . $this->getRecord()->period_type)
                ->url($previous ? PeriodThemeResource::getUrl('view', ['record' => $previous]) : null)
                ->visible($previous !== null),
            Action::make('next')
                ->hiddenLabel()
                ->icon(Heroicon::OutlinedChevronRight)
                ->iconButton()
                ->color('gray')
                ->tooltip('Next ' . $this->getRecord()->period_type)
                ->url($next ? PeriodThemeResource::getUrl('view', ['record' => $next]) : null)
                ->visible($next !== null),
            Action::make('fillNext')
                ->label($gap ? 'Fill in ' . $gap->periodLabel() : 'Fill in next')
                ->tooltip($gap ? 'Needs ' . Arr::join($gap->missingFields(), ', ', ' and ') : null)
                ->icon(Heroicon::OutlinedArrowRight)
                ->color('warning')
                ->url($gap ? PeriodThemeResource::getUrl('edit', ['record' => $gap]) : null)
                ->visible($gap !== null),
            EditAction::make()
                ->label($record->isFilled() ? 'Edit' : 'Add theme')
                ->icon(Heroicon::PencilSquare),
        ];
    }

    private function sibling(string $direction): ?PeriodTheme
    {
        $record = $this->getRecord();
        $isNext = $direction === 'next';
        $op = $isNext ? '>' : '<';
        $order = $isNext ? 'asc' : 'desc';

        return PeriodTheme::query()
            ->where('period_type', $record->period_type)
            ->where(fn(Builder $query): Builder => $query
                ->where('year', $op, $record->year)
                ->orWhere(fn(Builder $query): Builder => $query
                    ->where('year', $record->year)
                    ->where('period_number', $op, $record->period_number)))
            ->orderBy('year', $order)
            ->orderBy('period_number', $order)
            ->first();
    }

    protected function getAllRelationManagers(): array
    {
        $record = $this->getRecord();

        return in_array($record->period_type, ['year', 'quarter'], true)
            ? [ChildrenRelationManager::class]
            : [];
    }
}
