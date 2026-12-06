<?php
/** Freight quotation: pieces and chargeable weight, every airline option compared, the recommendation and (FOB / CIF) the full price. */
use App\Core\DB;

$q = DB::one('SELECT q.*, cl.name AS client, cl.address, cl.country AS client_country, cl.contact_person, cl.email, d.name AS destination, d.airport_code, d.country AS dest_country,
                     m.name AS commodity, m.handling_notes, cur.code AS currency
                FROM fs_quotes q JOIN fs_clients cl ON cl.id = q.client_id JOIN fs_destinations d ON d.id = q.destination_id
                JOIN fs_commodities m ON m.id = q.commodity_id JOIN currencies cur ON cur.id = q.currency_id WHERE q.id = :id', ['id' => $id]);
if (!$q) throw new App\Core\HttpException('Quote not found.', 404);
$pieces = DB::all('SELECT * FROM fs_quote_pieces WHERE quote_id = :id ORDER BY id', ['id' => $id]);
$opts = DB::all('SELECT o.*, a.name AS airline, a.code AS airline_code FROM fs_quote_options o JOIN fs_airlines a ON a.id = o.airline_id WHERE o.quote_id = :id ORDER BY o.is_recommended DESC, o.sell', ['id' => $id]);
$rec = null; foreach ($opts as $o) if ($o['is_recommended']) { $rec = $o; break; }
$rec = $rec ?: ($opts[0] ?? null);
$div = App\Services\FreightSpace::divisor();
$docTitle = 'Freight Quotation'; $docNo = $q['quote_no'];
doc_open($company, 'Freight Quotation', $q['quote_no'], fdate($q['quote_date']), ['Valid until' => fdate($q['valid_until']), 'Route' => $q['origin'] . ' → ' . ($q['airport_code'] ?: $q['destination'])]);
$h = fn($v) => $v === null ? '—' : rtrim(rtrim(number_format((float)$v, 1), '0'), '.') . ' h';
?>
<div class="grid">
  <div class="box"><h4>For</h4><div class="big"><?= e($q['client']) ?></div><div class="muted"><?= e($q['contact_person']) ?><?= $q['email'] ? ' · ' . e($q['email']) : '' ?><?= $q['address'] ? '<br>' . nl2br(e($q['address'])) : '' ?><?= $q['client_country'] ? '<br>' . e($q['client_country']) : '' ?></div></div>
  <div class="box"><h4>Shipment</h4><div class="kv">
    <span>Commodity</span><span><?= e($q['commodity']) ?><?= $q['goods_description'] ? ' — ' . e($q['goods_description']) : '' ?></span>
    <span>Route</span><span><?= e($q['origin']) ?> → <?= e($q['destination']) ?><?= $q['airport_code'] ? ' (' . e($q['airport_code']) . ')' : '' ?><?= $q['dest_country'] ? ', ' . e($q['dest_country']) : '' ?></span>
    <span>Pieces</span><span><?= qty($q['pieces']) ?></span>
    <span>Actual weight</span><span><?= qty($q['actual_kg']) ?> kg</span>
    <span>Volumetric weight</span><span><?= qty($q['volumetric_kg']) ?> kg</span>
    <span>Chargeable weight</span><span><strong><?= qty($q['chargeable_kg']) ?> kg</strong> (<?= (float)$q['volumetric_kg'] > (float)$q['actual_kg'] ? 'volumetric' : 'actual' ?>, the higher of the two)</span>
  </div></div>
</div>
<table class="t dense">
  <thead><tr><th>Pieces</th><th>Description</th><th class="r">Dimensions (cm)</th><th class="r">Weight / piece</th><th class="r">Actual kg</th><th class="r">Volumetric kg</th></tr></thead>
  <tbody><?php foreach ($pieces as $p): ?>
    <tr><td><?= qty($p['pieces']) ?></td><td><?= e($p['description']) ?></td><td class="r"><?= qty($p['length_cm']) ?> × <?= qty($p['width_cm']) ?> × <?= qty($p['height_cm']) ?></td><td class="r"><?= qty($p['weight_kg']) ?> kg</td>
      <td class="r"><?= qty($p['pieces'] * $p['weight_kg']) ?></td><td class="r"><?= qty(round($p['pieces'] * $p['length_cm'] * $p['width_cm'] * $p['height_cm'] / $div, 2)) ?></td></tr>
  <?php endforeach; ?></tbody>
  <tfoot><tr><td colspan="4">Total · volumetric weight = L × W × H / <?= (int)$div ?></td><td class="r"><?= qty($q['actual_kg']) ?></td><td class="r"><?= qty($q['volumetric_kg']) ?></td></tr></tfoot>
</table>
<div class="table-wrap"><table class="t">
  <thead><tr><th>Airline</th><th>Routing</th><th class="r">Transit</th><th>Frequency</th><th class="r">Price / kg</th><th class="r">Freight (<?= e($q['currency']) ?>)</th></tr></thead>
  <tbody><?php foreach ($opts as $o): ?>
    <tr<?= $o['is_recommended'] ? ' style="background:#ecfdf5"' : '' ?>><td><strong><?= e($o['airline']) ?></strong><?= $o['is_recommended'] ? ' <span class="badge">Recommended</span>' : '' ?></td>
      <td><?= e($o['routing'] ?: '—') ?></td><td class="r"><?= $h($o['transit_hours']) ?><?= (float)$o['layover_hours'] ? '<br><span class="muted">' . $h($o['layover_hours']) . ' layover</span>' : '' ?></td>
      <td><?= e($o['frequency']) ?></td><td class="r"><?= (float)$q['chargeable_kg'] > 0 ? money((float)$o['sell'] / (float)$q['chargeable_kg']) : '' ?></td><td class="r"><strong><?= money($o['sell']) ?></strong></td></tr>
  <?php endforeach; ?></tbody>
</table></div>
<?php if ($q['recommendation']): ?><div class="note"><strong>Our recommendation:</strong> <?= e($q['recommendation']) ?></div><?php endif; ?>
<?php if ($rec && ($q['basis'] !== 'freight' || $q['goods_value'])): $gv = (float)$q['goods_value']; $ins = (float)$q['insurance']; ?>
<div class="totals">
  <div><span>Goods value (FOB)</span><strong><?= money($gv) ?></strong></div>
  <div><span>Freight — <?= e($rec['airline']) ?></span><strong><?= money($rec['sell']) ?></strong></div>
  <?php if ($ins): ?><div><span>Insurance</span><strong><?= money($ins) ?></strong></div><?php endif; ?>
  <div class="grand"><span>CIF <?= e($q['airport_code'] ?: $q['destination']) ?></span><span><?= e($q['currency']) ?> <?= money($gv + (float)$rec['sell'] + $ins) ?></span></div>
</div>
<div class="words">FOB: goods <?= e($q['currency']) ?> <?= money($gv) ?>, with freight invoiced separately. CIF: one price covering goods, freight<?= $ins ? ' and insurance' : '' ?> to <?= e($q['destination']) ?>.</div>
<?php endif; ?>
<div class="note">Rates are subject to space availability and the airline's acceptance at the time of booking. Chargeable weight is the higher of actual and volumetric weight; the final invoice follows the weights on the air waybill.<?= $q['handling_notes'] ? ' Handling: ' . e($q['handling_notes']) . '.' : '' ?></div>
<?php if ($q['notes']): ?><div class="note"><?= nl2br(e($q['notes'])) ?></div><?php endif; ?>
<?php doc_close($company, ['Prepared by', 'Client acceptance']); ?>
