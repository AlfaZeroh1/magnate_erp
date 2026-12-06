<?php
declare(strict_types=1);

namespace App\Api;

use App\Core\DB;
use App\Core\HttpException;
use App\Core\Log;

final class PackingApi extends BaseApi
{
    protected function rules(): array
    {
        return ['list' => 'packing.view', 'update' => 'packing.edit', 'recalc' => 'packing.edit'];
    }

    protected function readOnly(): array
    {
        return ['list'];
    }

    protected function doList(): array
    {
        $where = '1=1';
        $p = [];
        if ($s = $this->req->str('status')) { $where .= ' AND pl.status = :s'; $p['s'] = $s; }
        return DB::all("SELECT pl.*, o.order_no, o.departure_date, o.stage, c.name AS customer, dp.name AS drop_point,
                               (SELECT COALESCE(SUM(la.received_stems),0) FROM line_allocations la JOIN order_lines ol ON ol.id = la.order_line_id WHERE ol.order_id = o.id) AS stems,
                               (SELECT COALESCE(SUM(la.received_boxes),0) FROM line_allocations la JOIN order_lines ol ON ol.id = la.order_line_id WHERE ol.order_id = o.id) AS boxes,
                               i.id AS invoice_id, i.invoice_no
                          FROM packing_lists pl
                          JOIN orders o ON o.id = pl.order_id
                          JOIN customers c ON c.id = o.customer_id
                          LEFT JOIN drop_points dp ON dp.id = pl.drop_point_id
                          LEFT JOIN invoices i ON i.packing_list_id = pl.id AND i.status = 'open'
                         WHERE $where ORDER BY o.departure_date DESC, pl.id DESC LIMIT 5000", $p);
    }

    protected function doUpdate(): array
    {
        $pl = DB::one('SELECT * FROM packing_lists WHERE id = :id', ['id' => $this->req->int('id')]);
        if (!$pl) throw new HttpException('Packing list not found.', 404);
        $data = [];
        foreach (['drop_point_id' => 'intOrNull', 'awb_no' => 'strOrNull', 'flight_no' => 'strOrNull', 'gross_weight_kg' => 'numOrNull', 'volume_weight_kg' => 'numOrNull', 'net_weight_kg' => 'numOrNull',
                  'airline' => 'strOrNull', 'arrival_date' => 'date', 'arrival_note' => 'strOrNull', 'notes' => 'strOrNull'] as $k => $fn) {
            if ($this->req->has($k)) $data[$k] = $this->req->$fn($k);
        }
        if ($pl['status'] === 'invoiced') {
            // after invoicing only logistics references can change, never quantities
            $data = array_intersect_key($data, array_flip(['awb_no', 'flight_no', 'airline', 'arrival_date', 'arrival_note', 'notes', 'drop_point_id']));
        }
        foreach (['gross_weight_kg', 'volume_weight_kg', 'net_weight_kg'] as $k) {
            if (isset($data[$k]) && $data[$k] < 0) throw HttpException::validation([$k => 'Weight cannot be negative.']);
        }
        DB::update('packing_lists', $data, 'id = :id', ['id' => $pl['id']]);
        Log::write('packing_list', (int)$pl['id'], 'update', "Packing list {$pl['packing_list_no']} details updated", (int)$pl['order_id']);
        return ['_message' => 'Packing details saved.'];
    }

    /** Gross, volumetric and net weight worked out again from the boxes received and the order's box type. */
    protected function doRecalc(): array
    {
        $pl = DB::one('SELECT * FROM packing_lists WHERE id = :id', ['id' => $this->req->int('id')]);
        if (!$pl) throw new HttpException('Packing list not found.', 404);
        if ($pl['status'] === 'invoiced') throw new HttpException('This packing list is invoiced; weights can no longer change.', 409);
        $order = \App\Services\OrderService::find((int)$pl['order_id']);
        $w = \App\Services\OrderService::weights($order);
        if ($w['boxes'] <= 0) throw new HttpException('No boxes were recorded on the delivery check, so there is nothing to work the weights out from.', 422);
        $data = ['net_weight_kg' => $w['net_kg']];
        if ($w['gross_kg'] !== null) $data['gross_weight_kg'] = $w['gross_kg'];
        if ($w['volume_kg'] !== null) $data['volume_weight_kg'] = $w['volume_kg'];
        DB::update('packing_lists', $data, 'id = :id', ['id' => $pl['id']]);
        Log::write('packing_list', (int)$pl['id'], 'update', sprintf('Weights worked out from %s boxes (%s)', qty($w['boxes']), $w['box_type'] ?: 'no box type'), (int)$pl['order_id']);
        $miss = [];
        if ($w['volume_kg'] === null) $miss[] = 'the box type has no dimensions';
        if ($w['gross_kg'] === null) $miss[] = 'the box type has no gross weight per box';
        return ['_message' => 'Weights updated' . ($miss ? ' (' . implode('; ', $miss) . ' — set them under Setup Lists → Box Types)' : '') . '.'];
    }
}
