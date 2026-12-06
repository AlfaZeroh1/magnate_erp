<?php
/** Freight Space invoice (one per shipment, own number series). */
use App\Core\DB;

$s = DB::one("SELECT s.*, cl.name AS client, cl.address, cl.country AS client_country, a.name AS airline, a.code AS airline_code, d.name AS destination, d.airport_code,
                     m.name AS commodity, cur.code AS currency, q.quote_no
                FROM fs_shipments s JOIN fs_clients cl ON cl.id = s.client_id JOIN fs_airlines a ON a.id = s.airline_id JOIN fs_destinations d ON d.id = s.destination_id
                JOIN fs_commodities m ON m.id = s.commodity_id JOIN currencies cur ON cur.id = s.currency_id LEFT JOIN fs_quotes q ON q.id = s.quote_id WHERE s.id = :id", ['id' => $id]);
if (!$s) throw new App\Core\HttpException('Shipment not found.', 404);
$void = $s['status'] === 'cancelled';
$paid = (float)DB::val('SELECT COALESCE(SUM(amount),0) FROM fs_receipts WHERE shipment_id = :id AND currency_id = :c', ['id' => $id, 'c' => $s['currency_id']]);
$docTitle = 'Freight Invoice'; $docNo = $s['invoice_no'];
doc_open($company, 'Freight Invoice', $s['invoice_no'], fdate($s['invoice_date']), ['Due' => fdate($s['due_date']), 'AWB' => $s['awb_no'], 'Quote' => $s['quote_no']], $void ? 'Cancelled' : '', $void);
$kg = (float)$s['chargeable_kg'];
?>
<div class="grid">
  <div class="box"><h4>Bill to</h4><div class="big"><?= e($s['client']) ?></div><div class="muted"><?= nl2br(e($s['address'] ?? '')) ?><?= $s['client_country'] ? '<br>' . e($s['client_country']) : '' ?></div></div>
  <div class="box"><h4>Shipment</h4><div class="kv">
    <span>Route</span><span><?= e($s['origin']) ?> → <?= e($s['destination']) ?><?= $s['airport_code'] ? ' (' . e($s['airport_code']) . ')' : '' ?></span>
    <span>Airline / flight</span><span><?= e($s['airline']) ?><?= $s['flight_no'] ? ' · ' . e($s['flight_no']) : '' ?><?= $s['departure_date'] ? ' · ' . fdate($s['departure_date']) : '' ?></span>
    <span>AWB</span><span><?= e($s['awb_no'] ?: '—') ?></span>
    <span>Commodity</span><span><?= e($s['commodity']) ?><?= $s['goods_description'] ? ' — ' . e($s['goods_description']) : '' ?></span>
    <span>Pieces</span><span><?= qty($s['pieces']) ?></span>
    <span>Weights</span><span>actual <?= qty($s['actual_kg']) ?> kg · volumetric <?= qty($s['volumetric_kg']) ?> kg · <strong>chargeable <?= qty($kg) ?> kg</strong></span>
  </div></div>
</div>
<div class="table-wrap"><table class="t">
  <thead><tr><th>Description</th><th class="r">Chargeable kg</th><th class="r">Rate / kg</th><th class="r">Amount (<?= e($s['currency']) ?>)</th></tr></thead>
  <tbody><tr><td>Air freight <?= e($s['origin']) ?> → <?= e($s['airport_code'] ?: $s['destination']) ?> (<?= e($s['commodity']) ?>), all charges included</td><td class="r"><?= qty($kg) ?></td><td class="r"><?= $kg > 0 ? money((float)$s['sell_amount'] / $kg) : '' ?></td><td class="r"><?= money($s['sell_amount']) ?></td></tr></tbody>
</table></div>
<div class="totals">
  <div class="grand"><span>Total due</span><span><?= e($s['currency']) ?> <?= money($s['sell_amount']) ?></span></div>
  <?php if ($paid > 0): ?><div><span>Received against this invoice</span><strong><?= money($paid) ?></strong></div><div><span>Balance</span><strong><?= money((float)$s['sell_amount'] - $paid) ?></strong></div><?php endif; ?>
</div>
<?php if ($s['notes']): ?><div class="note"><?= nl2br(e($s['notes'])) ?></div><?php endif; ?>
<?php doc_close($company, ['Authorised signature', 'Company stamp'], $banks, (string)setting('invoice_terms')); ?>
