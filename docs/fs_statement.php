<?php
/** Freight Space statement for a client (invoices vs receipts) or an airline (shipment costs vs payments), in the party's currency. */
use App\Core\DB;
use App\Core\Fx;

$src = ($_GET['src'] ?? '') === 'fs_airlines' ? 'airline' : 'client';
$party = DB::one($src === 'client' ? 'SELECT t.*, c.code AS currency FROM fs_clients t JOIN currencies c ON c.id = t.currency_id WHERE t.id = :id'
                                   : 'SELECT t.*, c.code AS currency FROM fs_airlines t LEFT JOIN currencies c ON c.id = t.currency_id WHERE t.id = :id', ['id' => $id]);
if (!$party) throw new App\Core\HttpException('Account not found.', 404);
$curId = (int)($party['currency_id'] ?: Fx::baseId());
$cur = $party['currency'] ?: Fx::baseCode();
$rows = $src === 'client'
    ? DB::all("SELECT s.invoice_date AS d, s.invoice_no AS ref, CONCAT('Freight ', s.origin, ' → ', COALESCE(dd.airport_code, dd.name), COALESCE(CONCAT(' · AWB ', s.awb_no), '')) AS descr, 'charge' AS kind, s.sell_amount AS amount, s.currency_id, s.exchange_rate AS rate
                 FROM fs_shipments s JOIN fs_destinations dd ON dd.id = s.destination_id WHERE s.client_id = :id AND s.status <> 'cancelled'
               UNION ALL
               SELECT r.payment_date, COALESCE(r.reference, CONCAT('RCT-', r.id)), CONCAT('Payment received', COALESCE(CONCAT(' · ', r.details), '')), 'payment', r.amount, r.currency_id, r.exchange_rate
                 FROM fs_receipts r WHERE r.client_id = :id2 ORDER BY d, kind", ['id' => $id, 'id2' => $id])
    : DB::all("SELECT COALESCE(s.departure_date, s.invoice_date) AS d, COALESCE(s.awb_no, s.invoice_no) AS ref, CONCAT('Freight ', s.origin, ' → ', COALESCE(dd.airport_code, dd.name), ' · ', s.invoice_no) AS descr, 'charge' AS kind, s.cost_amount AS amount, s.cost_currency_id AS currency_id, s.cost_exchange_rate AS rate
                 FROM fs_shipments s JOIN fs_destinations dd ON dd.id = s.destination_id WHERE s.airline_id = :id AND s.status <> 'cancelled'
               UNION ALL
               SELECT p.payment_date, COALESCE(p.reference, CONCAT('PMT-', p.id)), CONCAT('Payment', COALESCE(CONCAT(' · ', p.details), '')), 'payment', p.amount, p.currency_id, p.exchange_rate
                 FROM fs_airline_payments p WHERE p.airline_id = :id2 ORDER BY d, kind", ['id' => $id, 'id2' => $id]);
$conv = function (array $r) use ($curId): float {
    if ((int)$r['currency_id'] === $curId) return (float)$r['amount'];
    $target = Fx::rate($curId, $r['d']) ?? Fx::rate($curId) ?? 0;
    return $target > 0 ? (float)$r['amount'] * (float)$r['rate'] / $target : 0.0;
};
$docTitle = 'Freight Statement'; $docNo = '';
doc_open($company, $src === 'client' ? 'Freight Client Statement' : 'Airline Statement', '', fdate(date('Y-m-d')), ['Currency' => $cur]);
$bal = 0.0; $tc = 0.0; $tp = 0.0;
?>
<div class="grid"><div class="box"><h4><?= $src === 'client' ? 'Client' : 'Airline' ?></h4><div class="big"><?= e($party['name']) ?></div><div class="muted"><?= e($party['contact_person'] ?? '') ?><?= !empty($party['email']) ? ' · ' . e($party['email']) : '' ?></div></div>
  <div class="box"><h4>Balance</h4><div class="muted"><?= $src === 'client' ? 'Positive = the client owes us' : 'Positive = we owe the airline' ?></div></div></div>
<div class="table-wrap"><table class="t">
  <thead><tr><th>Date</th><th>Reference</th><th>Description</th><th class="r"><?= $src === 'client' ? 'Invoiced' : 'Billed' ?></th><th class="r">Paid</th><th class="r">Balance (<?= e($cur) ?>)</th></tr></thead>
  <tbody><?php foreach ($rows as $r): $a = $conv($r); if ($r['kind'] === 'charge') { $bal += $a; $tc += $a; } else { $bal -= $a; $tp += $a; } ?>
    <tr><td><?= fdate($r['d']) ?></td><td><?= e($r['ref']) ?></td><td><?= e($r['descr']) ?></td><td class="r"><?= $r['kind'] === 'charge' ? money($a) : '' ?></td><td class="r"><?= $r['kind'] !== 'charge' ? money($a) : '' ?></td><td class="r"><?= money($bal) ?></td></tr>
  <?php endforeach; ?>
  <?php if (!$rows): ?><tr><td colspan="6" class="c muted">No transactions.</td></tr><?php endif; ?></tbody>
  <tfoot><tr><td colspan="3">Total</td><td class="r"><?= money($tc) ?></td><td class="r"><?= money($tp) ?></td><td class="r"><?= e($cur) ?> <?= money($bal) ?></td></tr></tfoot>
</table></div>
<?php doc_close($company, []); ?>
