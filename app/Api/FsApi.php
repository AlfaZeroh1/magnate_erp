<?php
declare(strict_types=1);

namespace App\Api;

use App\Core\Auth;
use App\Core\DB;
use App\Core\Fx;
use App\Core\HttpException;
use App\Core\Log;
use App\Core\Seq;
use App\Services\FreightSpace as FS;

/** Freight Space module: rate finder, quotations and turning an accepted quote into a shipment / invoice. */
final class FsApi extends BaseApi
{
    protected function rules(): array
    {
        return [
            'finder' => 'freight.view', 'quote_list' => 'freight.view', 'quote_get' => 'freight.view',
            'quote_save' => fn($r) => Auth::require($r->int('id') ? 'freight.edit' : 'freight.create'),
            'quote_status' => 'freight.edit', 'quote_delete' => 'freight.delete', 'quote_ship' => 'freight.invoice',
            'summary' => 'freight.view',
        ];
    }

    protected function readOnly(): array
    {
        return ['finder', 'quote_list', 'quote_get', 'summary'];
    }

    /** Every airline flying a commodity to a destination, priced for a weight (or for pieces with dimensions). */
    protected function doFinder(): array
    {
        $dest = $this->req->int('destination_id');
        $com = $this->req->int('commodity_id');
        if (!$dest || !$com) throw HttpException::validation(['destination_id' => 'Choose a destination and a commodity.']);
        $pieces = $this->req->arr('pieces');
        $w = $pieces ? FS::weights($pieces) : null;
        $kg = $w ? $w['chargeable_kg'] : FS::chargeable($this->req->num('actual_kg'), $this->req->num('volumetric_kg'));
        if ($kg <= 0) $kg = 100;   // a sensible weight so the comparison still shows
        $cur = $this->req->int('currency_id') ?: (int)(DB::val("SELECT id FROM currencies WHERE code = 'USD'") ?: Fx::baseId());
        $margin = $this->req->has('margin_pct') ? $this->req->num('margin_pct') : (float)(setting('fs_margin_pct') ?: 12);
        $date = $this->req->date('date') ?? date('Y-m-d');
        $r = FS::options($dest, $com, $kg, $margin, $cur, $date, $this->req->str('origin') ?: (string)(setting('fs_origin') ?: 'NBO'));
        return $r + ['chargeable_kg' => $kg, 'weights' => $w, 'margin_pct' => $margin];
    }

    protected function doSummary(): array
    {
        return [
            'quotes_open' => (int)DB::val("SELECT COUNT(*) FROM fs_quotes WHERE status IN ('draft','sent')"),
            'rates' => (int)DB::val('SELECT COUNT(*) FROM fs_rates WHERE is_active = 1 AND (valid_to IS NULL OR valid_to >= CURDATE())'),
            'rates_expiring' => (int)DB::val('SELECT COUNT(*) FROM fs_rates WHERE is_active = 1 AND valid_to BETWEEN CURDATE() AND CURDATE() + INTERVAL 7 DAY'),
            'shipments_month' => (int)DB::val("SELECT COUNT(*) FROM fs_shipments WHERE status <> 'cancelled' AND invoice_date >= DATE_FORMAT(CURDATE(), '%Y-%m-01')"),
            'margin_month' => (float)DB::val("SELECT COALESCE(SUM(base_sell - base_cost),0) FROM fs_shipments WHERE status <> 'cancelled' AND invoice_date >= DATE_FORMAT(CURDATE(), '%Y-%m-01')"),
        ];
    }

    // ------------------------------------------------------------------ quotes
    protected function doQuoteList(): array
    {
        $w = ['1=1']; $p = [];
        if ($s = $this->req->str('status')) { $w[] = 'q.status = :s'; $p['s'] = $s; }
        if ($c = $this->req->intOrNull('client_id')) { $w[] = 'q.client_id = :c'; $p['c'] = $c; }
        return DB::all("SELECT q.id, q.quote_no, q.quote_date, q.valid_until, q.status, q.basis, q.chargeable_kg, q.margin_pct, cl.name AS client, d.name AS destination, d.airport_code,
                               m.name AS commodity, cur.code AS currency, s.invoice_no,
                               (SELECT o.sell FROM fs_quote_options o WHERE o.quote_id = q.id ORDER BY o.is_recommended DESC, o.sell LIMIT 1) AS price,
                               (SELECT a.name FROM fs_quote_options o JOIN fs_airlines a ON a.id = o.airline_id WHERE o.quote_id = q.id ORDER BY o.is_recommended DESC, o.sell LIMIT 1) AS airline
                          FROM fs_quotes q JOIN fs_clients cl ON cl.id = q.client_id JOIN fs_destinations d ON d.id = q.destination_id
                          JOIN fs_commodities m ON m.id = q.commodity_id JOIN currencies cur ON cur.id = q.currency_id LEFT JOIN fs_shipments s ON s.id = q.shipment_id
                         WHERE " . implode(' AND ', $w) . " ORDER BY q.quote_date DESC, q.id DESC LIMIT 5000", $p);
    }

    protected function doQuoteGet(): array
    {
        $q = DB::one('SELECT q.*, cl.name AS client, d.name AS destination, m.name AS commodity, cur.code AS currency FROM fs_quotes q
                        JOIN fs_clients cl ON cl.id = q.client_id JOIN fs_destinations d ON d.id = q.destination_id JOIN fs_commodities m ON m.id = q.commodity_id
                        JOIN currencies cur ON cur.id = q.currency_id WHERE q.id = :id', ['id' => $this->req->int('id')]);
        if (!$q) throw new HttpException('Quote not found.', 404);
        $q['pieces'] = DB::all('SELECT * FROM fs_quote_pieces WHERE quote_id = :id ORDER BY id', ['id' => $q['id']]);
        $q['options'] = DB::all('SELECT o.*, a.name AS airline, c.code AS rate_currency FROM fs_quote_options o JOIN fs_airlines a ON a.id = o.airline_id
                                   JOIN currencies c ON c.id = o.rate_currency_id WHERE o.quote_id = :id ORDER BY o.sort_order, o.id', ['id' => $q['id']]);
        return $q;
    }

    /** Saves the header, the pieces and the airline options chosen (prices are always recomputed here from the rates). */
    protected function doQuoteSave(): array
    {
        $id = $this->req->int('id');
        $existing = $id ? DB::one('SELECT * FROM fs_quotes WHERE id = :id', ['id' => $id]) : null;
        if ($id && !$existing) throw new HttpException('Quote not found.', 404);
        if ($existing && $existing['shipment_id']) throw new HttpException('This quote was already turned into a shipment and can no longer change.', 409);
        $basis = in_array($this->req->str('basis'), ['freight', 'FOB', 'CIF'], true) ? $this->req->str('basis') : 'freight';
        $d = [
            'client_id' => $this->req->int('client_id'), 'quote_date' => $this->req->date('quote_date') ?? date('Y-m-d'), 'valid_until' => $this->req->date('valid_until'),
            'origin' => strtoupper(substr($this->req->str('origin') ?: (string)(setting('fs_origin') ?: 'NBO'), 0, 3)),
            'destination_id' => $this->req->int('destination_id'), 'commodity_id' => $this->req->int('commodity_id'), 'basis' => $basis,
            'goods_description' => $this->req->strOrNull('goods_description'), 'goods_value' => $this->req->numOrNull('goods_value'), 'insurance' => $this->req->numOrNull('insurance'),
            'margin_pct' => $this->req->has('margin_pct') && $this->req->str('margin_pct') !== '' ? $this->req->num('margin_pct') : (float)(setting('fs_margin_pct') ?: 12),
            'currency_id' => $this->req->int('currency_id'), 'notes' => $this->req->strOrNull('notes'),
        ];
        $err = [];
        foreach (['client_id' => 'Choose the client.', 'destination_id' => 'Choose the destination.', 'commodity_id' => 'Choose what is shipped.', 'currency_id' => 'Choose the currency.'] as $k => $m) if (!$d[$k]) $err[$k] = $m;
        if ($d['margin_pct'] < 0 || $d['margin_pct'] > 100) $err['margin_pct'] = 'Margin must be between 0 and 100%.';
        $pieces = [];
        foreach ($this->req->arr('pieces') as $p) {
            $row = ['description' => mb_substr(trim((string)($p['description'] ?? '')), 0, 150) ?: null, 'pieces' => max(0, (int)($p['pieces'] ?? 0)),
                    'length_cm' => max(0, (float)($p['length_cm'] ?? 0)), 'width_cm' => max(0, (float)($p['width_cm'] ?? 0)), 'height_cm' => max(0, (float)($p['height_cm'] ?? 0)),
                    'weight_kg' => max(0, (float)($p['weight_kg'] ?? 0))];
            if ($row['pieces'] > 0) $pieces[] = $row;
        }
        if (!$pieces) $err['pieces'] = 'Add the pieces with their dimensions and weight — the chargeable weight depends on them.';
        if ($err) throw HttpException::validation($err, reset($err));

        $w = FS::weights($pieces);
        $d += ['pieces' => $w['pieces'], 'actual_kg' => $w['actual_kg'], 'volumetric_kg' => $w['volumetric_kg'], 'chargeable_kg' => $w['chargeable_kg'],
               'exchange_rate' => Fx::rateOrFail($d['currency_id'], $d['quote_date'])];
        $chosen = array_values(array_filter(array_map('intval', $this->req->arr('rate_ids'))));
        $r = FS::options($d['destination_id'], $d['commodity_id'], $w['chargeable_kg'], $d['margin_pct'], $d['currency_id'], $d['quote_date'], $d['origin'], $chosen ?: null);
        if ($r['problems']) throw new HttpException(implode(' · ', $r['problems']), 422);
        if (!$r['options']) throw new HttpException('No airline rates found for this destination and commodity. Add them under Freight Space → Airline rates.', 422);
        $recommended = $this->req->int('recommended_rate_id');
        $recIds = array_column($r['options'], 'rate_id');
        if (!in_array($recommended, $recIds, true)) $recommended = 0;
        $d['recommendation'] = mb_substr($this->req->str('recommendation') ?: (string)$r['recommendation'], 0, 255);

        $id = DB::tx(function () use ($id, $d, $pieces, $r, $recommended) {
            if ($id) {
                DB::update('fs_quotes', $d, 'id = :id', ['id' => $id]);
                DB::delete('fs_quote_pieces', 'quote_id = :id', ['id' => $id]);
                DB::delete('fs_quote_options', 'quote_id = :id', ['id' => $id]);
            } else {
                $d['quote_no'] = Seq::next('fs_quote', $d['quote_date']);
                $d['created_by'] = Auth::id();
                $id = DB::insert('fs_quotes', $d);
            }
            foreach ($pieces as $p) DB::insert('fs_quote_pieces', $p + ['quote_id' => $id]);
            foreach ($r['options'] as $i => $o) {
                DB::insert('fs_quote_options', [
                    'quote_id' => $id, 'rate_id' => $o['rate_id'], 'airline_id' => $o['airline_id'], 'routing' => $o['routing'], 'transit_hours' => $o['transit_hours'],
                    'layover_hours' => $o['layover_hours'], 'frequency' => $o['frequency'], 'rate_currency_id' => $o['rate_currency_id'], 'rate_per_kg' => $o['rate_per_kg'],
                    'surcharge_per_kg' => $o['surcharge_per_kg'], 'fixed_charges' => $o['fixed_charges'], 'min_charge' => $o['min_charge'],
                    'cost' => $o['cost'], 'sell' => $o['sell'], 'is_recommended' => ($recommended ? $o['rate_id'] === $recommended : $o['is_recommended']) ? 1 : 0, 'sort_order' => $i,
                ]);
            }
            $no = DB::val('SELECT quote_no FROM fs_quotes WHERE id = :id', ['id' => $id]);
            Log::write('fs_quote', $id, 'save', sprintf('Freight quote %s: %s kg chargeable, %d airline option(s), margin %s%%', $no, $d['chargeable_kg'], count($r['options']), $d['margin_pct']));
            return $id;
        });
        return ['id' => $id, '_message' => 'Quote saved.'];
    }

    protected function doQuoteStatus(): array
    {
        $q = DB::one('SELECT * FROM fs_quotes WHERE id = :id', ['id' => $this->req->int('id')]);
        if (!$q) throw new HttpException('Quote not found.', 404);
        $s = $this->req->str('status');
        if (!in_array($s, ['draft', 'sent', 'accepted', 'declined', 'expired'], true)) throw new HttpException('Unknown status.', 422);
        if ($q['shipment_id'] && $s !== 'accepted') throw new HttpException('This quote already has a shipment.', 409);
        DB::update('fs_quotes', ['status' => $s], 'id = :id', ['id' => $q['id']]);
        Log::write('fs_quote', (int)$q['id'], 'status', "Freight quote {$q['quote_no']} marked $s");
        return ['_message' => 'Quote marked ' . $s . '.'];
    }

    protected function doQuoteDelete(): array
    {
        $q = DB::one('SELECT * FROM fs_quotes WHERE id = :id', ['id' => $this->req->int('id')]);
        if (!$q) throw new HttpException('Quote not found.', 404);
        if ($q['shipment_id']) throw new HttpException('This quote has a shipment and cannot be deleted.', 409);
        DB::delete('fs_quotes', 'id = :id', ['id' => $q['id']]);
        Log::write('fs_quote', (int)$q['id'], 'delete', "Deleted freight quote {$q['quote_no']}");
        return ['_message' => 'Quote deleted.'];
    }

    /** The client accepted: book the chosen airline option as a shipment, which is also the client's freight invoice. */
    protected function doQuoteShip(): array
    {
        $q = DB::one('SELECT q.*, cl.credit_days FROM fs_quotes q JOIN fs_clients cl ON cl.id = q.client_id WHERE q.id = :id', ['id' => $this->req->int('id')]);
        if (!$q) throw new HttpException('Quote not found.', 404);
        if ($q['shipment_id']) throw new HttpException('This quote already has a shipment.', 409);
        $o = DB::one('SELECT * FROM fs_quote_options WHERE id = :o AND quote_id = :q', ['o' => $this->req->int('option_id'), 'q' => $q['id']]);
        if (!$o) throw HttpException::validation(['option_id' => 'Choose the airline the client accepted.']);
        $date = $this->req->date('invoice_date') ?? date('Y-m-d');
        $dep = $this->req->date('departure_date');
        $costRate = FS::airlineCost($o, (float)$q['chargeable_kg']);
        $rate = Fx::rateOrFail((int)$q['currency_id'], $date);
        $costRateFx = Fx::rateOrFail((int)$o['rate_currency_id'], $dep ?? $date);
        $id = DB::tx(function () use ($q, $o, $date, $dep, $costRate, $rate, $costRateFx) {
            $no = Seq::next('fs_invoice', $date);
            $id = DB::insert('fs_shipments', [
                'invoice_no' => $no, 'invoice_date' => $date, 'due_date' => date('Y-m-d', strtotime($date . ' +' . (int)$q['credit_days'] . ' days')),
                'quote_id' => $q['id'], 'client_id' => $q['client_id'], 'airline_id' => $o['airline_id'], 'destination_id' => $q['destination_id'], 'commodity_id' => $q['commodity_id'],
                'origin' => $q['origin'], 'goods_description' => $q['goods_description'], 'awb_no' => $this->req->strOrNull('awb_no'), 'flight_no' => $this->req->strOrNull('flight_no'),
                'departure_date' => $dep, 'pieces' => $q['pieces'], 'actual_kg' => $q['actual_kg'], 'volumetric_kg' => $q['volumetric_kg'], 'chargeable_kg' => $q['chargeable_kg'],
                'currency_id' => $q['currency_id'], 'exchange_rate' => $rate, 'sell_amount' => $o['sell'], 'base_sell' => round((float)$o['sell'] * $rate, 2),
                'cost_currency_id' => $o['rate_currency_id'], 'cost_exchange_rate' => $costRateFx, 'cost_amount' => $costRate, 'base_cost' => round($costRate * $costRateFx, 2),
                'status' => 'booked', 'created_by' => Auth::id(),
            ]);
            DB::update('fs_quotes', ['status' => 'accepted', 'shipment_id' => $id], 'id = :id', ['id' => $q['id']]);
            Log::write('fs_shipment', $id, 'create', "Freight shipment / invoice $no booked from quote {$q['quote_no']}");
            return $id;
        });
        return ['id' => $id, '_message' => 'Shipment booked and invoice issued.'];
    }
}
