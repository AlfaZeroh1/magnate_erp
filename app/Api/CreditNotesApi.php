<?php
declare(strict_types=1);

namespace App\Api;

use App\Core\Auth;
use App\Core\DB;
use App\Core\Fx;
use App\Core\HttpException;
use App\Core\Log;
use App\Core\Seq;

/**
 * Credit notes against an invoice — spoiled, rejected or cancelled flowers, in part or the whole invoice.
 *
 *  - Customer side: the credited amount (invoice currency) reduces what the bill-to customer owes (customer statement).
 *  - Farm side (optional, per line): the stems are charged back to the farm that supplied them at its buying price,
 *    reducing what we owe that farm (farm statement).
 *  - Order profit drops by the customer credit and rises by the farm charge-back.
 */
final class CreditNotesApi extends BaseApi
{
    protected function rules(): array
    {
        return ['list' => 'invoices.view', 'prepare' => 'invoices.credit', 'get' => 'invoices.view', 'save' => 'invoices.credit', 'void' => 'invoices.void'];
    }

    protected function readOnly(): array
    {
        return ['list', 'prepare', 'get'];
    }

    protected function doList(): array
    {
        $w = ['1=1']; $p = [];
        if ($s = $this->req->str('status')) { $w[] = 'cn.status = :s'; $p['s'] = $s; }
        if ($f = $this->req->date('from')) { $w[] = 'cn.credit_date >= :f'; $p['f'] = $f; }
        if ($t = $this->req->date('to')) { $w[] = 'cn.credit_date <= :t'; $p['t'] = $t; }
        if ($c = $this->req->intOrNull('customer_id')) { $w[] = 'cn.customer_id = :c'; $p['c'] = $c; }
        if ($i = $this->req->intOrNull('invoice_id')) { $w[] = 'cn.invoice_id = :i'; $p['i'] = $i; }
        if ($o = $this->req->intOrNull('order_id')) { $w[] = 'cn.order_id = :o'; $p['o'] = $o; }
        return DB::all("SELECT cn.id, cn.credit_note_no, cn.credit_date, cn.reason, cn.total, cn.base_total, cn.farm_base_total, cn.status,
                               cur.code AS currency, c.name AS customer, i.id AS invoice_id, i.invoice_no, o.id AS order_id, o.order_no
                          FROM credit_notes cn
                          JOIN customers c ON c.id = cn.customer_id
                          JOIN currencies cur ON cur.id = cn.currency_id
                          JOIN invoices i ON i.id = cn.invoice_id
                          LEFT JOIN orders o ON o.id = cn.order_id
                         WHERE " . implode(' AND ', $w) . " ORDER BY cn.credit_date DESC, cn.id DESC LIMIT 5000", $p);
    }

    /** Everything needed to fill the credit note form for one invoice. */
    protected function doPrepare(): array
    {
        $inv = $this->invoice($this->req->int('invoice_id'));
        $lines = DB::all("SELECT il.id, il.description, il.length_label, il.farm_id, il.farm_label, il.quantity, il.unit, il.unit_price, il.amount, il.variety_id, il.is_sample,
                                 v.image AS variety_image,
                                 COALESCE((SELECT SUM(cnl.quantity) FROM credit_note_lines cnl JOIN credit_notes cn ON cn.id = cnl.credit_note_id
                                            WHERE cnl.invoice_line_id = il.id AND cn.status = 'open'), 0) AS credited
                            FROM invoice_lines il LEFT JOIN varieties v ON v.id = il.variety_id
                           WHERE il.invoice_id = :id ORDER BY il.sort_order, il.id", ['id' => $inv['id']]);
        foreach ($lines as &$l) {
            $l['available'] = max(0, round((float)$l['quantity'] - (float)$l['credited'], 2));
            $fp = $this->farmPrice($inv, $l);
            $l['farm_price'] = $fp['buying_price'] ?? null;
            $l['farm_currency'] = $fp['code'] ?? null;
        }
        unset($l);
        $inv['credited_total'] = (float)DB::val("SELECT COALESCE(SUM(total),0) FROM credit_notes WHERE invoice_id = :id AND status = 'open'", ['id' => $inv['id']]);
        return ['invoice' => $inv, 'lines' => $lines, 'next_no' => Seq::peek('credit', date('Y-m-d'))];
    }

    protected function doGet(): array
    {
        $cn = DB::one('SELECT cn.*, cur.code AS currency, i.invoice_no, c.name AS customer FROM credit_notes cn JOIN currencies cur ON cur.id = cn.currency_id
                         JOIN invoices i ON i.id = cn.invoice_id JOIN customers c ON c.id = cn.customer_id WHERE cn.id = :id', ['id' => $this->req->int('id')]);
        if (!$cn) throw new HttpException('Credit note not found.', 404);
        $cn['lines'] = DB::all('SELECT cnl.*, f.name AS farm, fc.code AS farm_currency FROM credit_note_lines cnl LEFT JOIN farms f ON f.id = cnl.farm_id
                                  LEFT JOIN currencies fc ON fc.id = cnl.farm_currency_id WHERE cnl.credit_note_id = :id ORDER BY cnl.id', ['id' => $cn['id']]);
        return $cn;
    }

    protected function doSave(): array
    {
        $inv = $this->invoice($this->req->int('invoice_id'));
        $date = $this->req->date('credit_date') ?? date('Y-m-d');
        $reason = $this->req->str('reason');
        $errors = [];
        if ($reason === '') $errors['reason'] = 'Say why the credit is given (e.g. "3 boxes arrived spoiled").';
        if ($date < $inv['invoice_date']) $errors['credit_date'] = 'A credit note cannot be dated before its invoice.';

        $invLines = [];
        foreach (DB::all("SELECT il.*, COALESCE((SELECT SUM(cnl.quantity) FROM credit_note_lines cnl JOIN credit_notes cn ON cn.id = cnl.credit_note_id
                                                  WHERE cnl.invoice_line_id = il.id AND cn.status = 'open'), 0) AS credited
                            FROM invoice_lines il WHERE il.invoice_id = :id", ['id' => $inv['id']]) as $l) $invLines[(int)$l['id']] = $l;

        $rows = [];
        foreach ($this->req->arr('lines') as $r) {
            $lid = (int)($r['invoice_line_id'] ?? 0);
            $qty = round((float)($r['quantity'] ?? 0), 2);
            if (!isset($invLines[$lid]) || $qty <= 0) continue;
            $il = $invLines[$lid];
            $avail = round((float)$il['quantity'] - (float)$il['credited'], 2);
            if ($qty > $avail + 0.001) { $errors["q_$lid"] = "Only $avail can still be credited on {$il['description']}."; continue; }
            $price = ($r['unit_price'] ?? '') === '' ? (float)$il['unit_price'] : max(0, (float)$r['unit_price']);
            $row = [
                'invoice_line_id' => $lid, 'description' => $il['description'], 'length_label' => $il['length_label'],
                'quantity' => $qty, 'unit' => $il['unit'], 'unit_price' => $price, 'amount' => round($qty * $price, 2),
            ];
            // charge the farm back for the same stems (optional)
            if (!empty($r['charge_farm']) && $il['farm_id']) {
                $fq = ($r['farm_quantity'] ?? '') === '' ? $qty : max(0, round((float)$r['farm_quantity'], 2));
                $fp = $this->farmPrice($inv, $il);
                $fprice = ($r['farm_unit_price'] ?? '') === '' ? (float)($fp['buying_price'] ?? 0) : max(0, (float)$r['farm_unit_price']);
                $fcur = (int)($fp['currency_id'] ?? DB::val('SELECT currency_id FROM farms WHERE id = :f', ['f' => $il['farm_id']]));
                if ($fq > 0 && $fprice > 0) {
                    $row += ['farm_id' => (int)$il['farm_id'], 'farm_quantity' => $fq, 'farm_unit_price' => $fprice, 'farm_currency_id' => $fcur,
                             'farm_exchange_rate' => Fx::rateOrFail($fcur, $date), 'farm_amount' => round($fq * $fprice, 2)];
                }
            }
            $rows[] = $row;
        }
        foreach ($this->req->arr('extra') as $x) {
            $desc = trim((string)($x['description'] ?? '')); $amt = round((float)($x['amount'] ?? 0), 2);
            if ($desc === '' && $amt == 0.0) continue;
            if ($desc === '' || $amt <= 0) { $errors['extra'] = 'Other amounts need a description and an amount above zero.'; continue; }
            $rows[] = ['invoice_line_id' => null, 'description' => mb_substr($desc, 0, 255), 'quantity' => 1, 'unit' => 'lot', 'unit_price' => $amt, 'amount' => $amt];
        }
        $total = round(array_sum(array_column($rows, 'amount')), 2);
        if (!$rows && !$errors) $errors['lines'] = 'Enter what is being credited.';
        $already = (float)DB::val("SELECT COALESCE(SUM(total),0) FROM credit_notes WHERE invoice_id = :id AND status = 'open'", ['id' => $inv['id']]);
        $invTotal = (float)$inv['total'] + (float)DB::val('SELECT COALESCE(SUM(selling_price),0) FROM customer_other_costs WHERE invoice_id = :id AND currency_id = :c', ['id' => $inv['id'], 'c' => $inv['currency_id']]);
        if ($total > 0 && $already + $total > $invTotal + 0.01) $errors['lines'] = sprintf('Credits (%s) would exceed the invoice (%s).', number_format($already + $total, 2), number_format($invTotal, 2));
        if ($errors) throw HttpException::validation($errors, reset($errors));

        $rate = (float)$inv['exchange_rate'];   // same rate as the invoice, so the credit cancels exactly what was billed in base currency
        $id = DB::tx(function () use ($inv, $date, $reason, $rows, $total, $rate) {
            $farmBase = 0.0;
            foreach ($rows as $r) if (!empty($r['farm_amount'])) $farmBase += $r['farm_amount'] * $r['farm_exchange_rate'];
            $no = Seq::next('credit', $date);
            $id = DB::insert('credit_notes', [
                'credit_note_no' => $no, 'invoice_id' => $inv['id'], 'order_id' => $inv['order_id'], 'customer_id' => $inv['bill_to_customer_id'],
                'credit_date' => $date, 'reason' => mb_substr($reason, 0, 255), 'currency_id' => $inv['currency_id'], 'exchange_rate' => $rate,
                'total' => $total, 'base_total' => round($total * $rate, 2), 'farm_base_total' => round($farmBase, 2),
                'notes' => $this->req->strOrNull('notes'), 'created_by' => Auth::id(),
            ]);
            foreach ($rows as $r) DB::insert('credit_note_lines', $r + ['credit_note_id' => $id]);
            Log::write('credit_note', $id, 'create', sprintf('Credit note %s on invoice %s: %s %s (%s)', $no, $inv['invoice_no'], $inv['currency'], number_format($total, 2), $reason),
                $inv['order_id'] ? (int)$inv['order_id'] : null);
            return $id;
        });
        return ['id' => $id, '_message' => 'Credit note created.'];
    }

    protected function doVoid(): array
    {
        $cn = DB::one('SELECT * FROM credit_notes WHERE id = :id', ['id' => $this->req->int('id')]);
        if (!$cn) throw new HttpException('Credit note not found.', 404);
        if ($cn['status'] === 'void') throw new HttpException('Already void.', 409);
        $reason = $this->req->str('reason');
        if ($reason === '') throw HttpException::validation(['reason' => 'Give a reason.'], 'A reason is required to void a credit note.');
        DB::update('credit_notes', ['status' => 'void', 'notes' => trim(($cn['notes'] ?? '') . "\nVOID: " . $reason)], 'id = :id', ['id' => $cn['id']]);
        Log::write('credit_note', (int)$cn['id'], 'void', "Credit note {$cn['credit_note_no']} voided: $reason", $cn['order_id'] ? (int)$cn['order_id'] : null);
        return ['_message' => "Credit note {$cn['credit_note_no']} voided."];
    }

    // ------------------------------------------------------------------
    private function invoice(int $id): array
    {
        $inv = DB::one('SELECT i.*, cur.code AS currency, c.name AS bill_to FROM invoices i JOIN currencies cur ON cur.id = i.currency_id
                          JOIN customers c ON c.id = i.bill_to_customer_id WHERE i.id = :id', ['id' => $id]);
        if (!$inv) throw new HttpException('Invoice not found.', 404);
        if ($inv['status'] !== 'open') throw new HttpException('Credit notes can only be raised on open invoices.', 409);
        return $inv;
    }

    /** The buying price the farm charged us for an invoice line (from the order's farm allocations). */
    private function farmPrice(array $inv, array $line): ?array
    {
        if (!$inv['order_id'] || !$line['farm_id'] || !$line['variety_id']) return null;
        return DB::one('SELECT la.buying_price, la.currency_id, cur.code FROM line_allocations la JOIN order_lines ol ON ol.id = la.order_line_id
                          JOIN lengths l ON l.id = ol.length_id JOIN currencies cur ON cur.id = la.currency_id
                         WHERE ol.order_id = :o AND ol.variety_id = :v AND l.name = :len AND la.farm_id = :f
                         ORDER BY COALESCE(la.received_stems,0) DESC LIMIT 1',
            ['o' => $inv['order_id'], 'v' => $line['variety_id'], 'len' => (string)$line['length_label'], 'f' => $line['farm_id']]) ?: null;
    }
}
