<?php
declare(strict_types=1);

namespace App\Services;

use App\Core\DB;
use App\Core\Fx;
use App\Core\HttpException;

/**
 * Freight Space module rules (a business of its own: any commodity, any airline).
 *
 *  Chargeable weight = the higher of actual weight and volumetric weight (L x W x H cm / 6000 per piece),
 *  rounded up to the next 0.5 kg as airlines do.
 *  Airline cost = max(minimum charge, chargeable kg x (rate + surcharges)) + fixed charges, in the rate currency.
 *  Our price = cost + margin % (10–15% usually), in the quote currency.
 */
final class FreightSpace
{
    public static function divisor(): float
    {
        return (float)(setting('volumetric_divisor') ?: 6000) ?: 6000;
    }

    /** pieces: [{pieces, length_cm, width_cm, height_cm, weight_kg (per piece)}] */
    public static function weights(array $pieces): array
    {
        $div = self::divisor();
        $n = 0; $actual = 0.0; $vol = 0.0;
        foreach ($pieces as $p) {
            $q = max(0, (int)($p['pieces'] ?? 0));
            $n += $q;
            $actual += $q * max(0, (float)($p['weight_kg'] ?? 0));
            $vol += $q * max(0, (float)($p['length_cm'] ?? 0)) * max(0, (float)($p['width_cm'] ?? 0)) * max(0, (float)($p['height_cm'] ?? 0)) / $div;
        }
        $actual = round($actual, 2); $vol = round($vol, 2);
        return ['pieces' => $n, 'actual_kg' => $actual, 'volumetric_kg' => $vol, 'chargeable_kg' => self::chargeable($actual, $vol), 'divisor' => $div,
                'basis' => $vol > $actual ? 'volumetric' : 'actual'];
    }

    public static function chargeable(float $actual, float $volumetric): float
    {
        return ceil(max($actual, $volumetric) * 2) / 2;
    }

    /** Airline cost in the rate's own currency for a chargeable weight. */
    public static function airlineCost(array $rate, float $kg): float
    {
        $byKg = $kg * ((float)$rate['rate_per_kg'] + (float)$rate['surcharge_per_kg']);
        return round(max((float)$rate['min_charge'], $byKg) + (float)$rate['fixed_charges'], 2);
    }

    /** Current rates for a destination + commodity (valid on $date), priced for $kg with $margin, in currency $cur. */
    public static function options(int $destination, int $commodity, float $kg, float $margin, int $cur, string $date, string $origin = 'NBO', ?array $onlyRateIds = null): array
    {
        $sql = "SELECT r.*, a.name AS airline, a.code AS airline_code, c.code AS rate_currency
                  FROM fs_rates r JOIN fs_airlines a ON a.id = r.airline_id JOIN currencies c ON c.id = r.currency_id
                 WHERE r.destination_id = :d AND r.commodity_id = :c AND r.is_active = 1 AND a.is_active = 1 AND r.origin = :o
                   AND (r.valid_from IS NULL OR r.valid_from <= :dt) AND (r.valid_to IS NULL OR r.valid_to >= :dt2)";
        $p = ['d' => $destination, 'c' => $commodity, 'o' => $origin ?: 'NBO', 'dt' => $date, 'dt2' => $date];
        if ($onlyRateIds !== null) {
            $ids = array_values(array_filter(array_map('intval', $onlyRateIds)));
            if (!$ids) return ['options' => [], 'recommendation' => null, 'problems' => []];
            $sql = "SELECT r.*, a.name AS airline, a.code AS airline_code, c.code AS rate_currency
                      FROM fs_rates r JOIN fs_airlines a ON a.id = r.airline_id JOIN currencies c ON c.id = r.currency_id
                     WHERE r.id IN (" . implode(',', $ids) . ")";
            $p = [];
        }
        $code = (string)DB::val('SELECT code FROM currencies WHERE id = :id', ['id' => $cur]);
        $out = []; $problems = [];
        foreach (DB::all($sql . ' ORDER BY a.name', $p) as $r) {
            $costRate = self::airlineCost($r, $kg);
            try {
                $cost = round(Fx::convert($costRate, (int)$r['currency_id'], $cur, $date), 2);
            } catch (HttpException $e) {
                $problems[] = $r['airline'] . ': ' . $e->getMessage();
                continue;
            }
            $sell = round($cost * (1 + $margin / 100), 2);
            $out[] = [
                'rate_id' => (int)$r['id'], 'airline_id' => (int)$r['airline_id'], 'airline' => $r['airline'], 'airline_code' => $r['airline_code'],
                'routing' => $r['routing'], 'transit_hours' => $r['transit_hours'] !== null ? (float)$r['transit_hours'] : null, 'layover_hours' => (float)$r['layover_hours'],
                'frequency' => $r['frequency'], 'valid_to' => $r['valid_to'], 'notes' => $r['notes'],
                'rate_currency_id' => (int)$r['currency_id'], 'rate_currency' => $r['rate_currency'],
                'rate_per_kg' => (float)$r['rate_per_kg'], 'surcharge_per_kg' => (float)$r['surcharge_per_kg'], 'fixed_charges' => (float)$r['fixed_charges'], 'min_charge' => (float)$r['min_charge'],
                'cost_rate_ccy' => $costRate, 'cost' => $cost, 'sell' => $sell, 'sell_per_kg' => $kg > 0 ? round($sell / $kg, 4) : null, 'currency' => $code,
                'min_applied' => (float)$r['min_charge'] > $kg * ((float)$r['rate_per_kg'] + (float)$r['surcharge_per_kg']),
            ];
        }
        return self::rank($out) + ['problems' => $problems];
    }

    /**
     * Flags cheapest / fastest and picks a recommendation: the cheapest option that arrives within 6 hours of the fastest,
     * so a very cheap option with a long layover does not win over a much quicker one for a little more money.
     */
    public static function rank(array $opts): array
    {
        if (!$opts) return ['options' => [], 'recommendation' => null];
        usort($opts, fn($a, $b) => $a['sell'] <=> $b['sell']);
        $cheap = $opts[0];
        $timed = array_values(array_filter($opts, fn($o) => $o['transit_hours'] !== null));
        $fast = $timed ? array_reduce($timed, fn($c, $o) => $c === null || $o['transit_hours'] < $c['transit_hours'] ? $o : $c) : null;
        $pick = $cheap;
        if ($fast) {
            $within = array_values(array_filter($timed, fn($o) => $o['transit_hours'] <= $fast['transit_hours'] + 6));
            usort($within, fn($a, $b) => $a['sell'] <=> $b['sell']);
            $pick = $within[0];
        }
        foreach ($opts as &$o) {
            $o['is_cheapest'] = $o['rate_id'] === $cheap['rate_id'];
            $o['is_fastest'] = $fast && $o['rate_id'] === $fast['rate_id'];
            $o['is_recommended'] = $o['rate_id'] === $pick['rate_id'];
        }
        unset($o);
        $h = fn($o) => $o['transit_hours'] !== null ? rtrim(rtrim(number_format($o['transit_hours'], 1), '0'), '.') . ' h' : 'transit time not set';
        $why = $pick['airline'] . ' — ' . ($pick['routing'] ?: 'routing not set') . ', ' . $h($pick);
        if ($pick['rate_id'] === $cheap['rate_id'] && (!$fast || $pick['rate_id'] === $fast['rate_id'])) $why .= ': the cheapest and the quickest.';
        elseif ($pick['rate_id'] === $cheap['rate_id']) $why .= ': the cheapest, and within 6 hours of the quickest (' . $fast['airline'] . ', ' . $h($fast) . ').';
        else {
            $why .= sprintf(': only %s %s more than the cheapest (%s, %s%s), and much quicker.', $pick['currency'], number_format($pick['sell'] - $cheap['sell'], 2),
                $cheap['airline'], $h($cheap), $cheap['layover_hours'] > 0 ? ' incl. ' . rtrim(rtrim(number_format($cheap['layover_hours'], 1), '0'), '.') . ' h layover' : '');
        }
        return ['options' => $opts, 'recommendation' => $why];
    }
}
