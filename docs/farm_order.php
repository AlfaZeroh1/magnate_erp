<?php
/** Farm order(s) — one page per sourcing farm, with blank columns for the farm to confirm. */
use App\Core\DB;
use App\Services\OrderService as OS;

$o = OS::find($id);
$farmFilter = (int)($_GET['farm'] ?? 0);
$farmOrders = array_values(array_filter(OS::farmOrders($id), fn($f) => !$farmFilter || (int)$f['farm_id'] === $farmFilter));
$docTitle = 'Farm Order'; $docNo = $o['order_no'];
if (!$farmOrders) throw new App\Core\HttpException('No farm orders yet. Send the order to farms first.', 409);

foreach ($farmOrders as $n => $fo):
    $rows = DB::all("SELECT v.name AS variety, v.image AS variety_image, v.colour, l.name AS length, ob.name AS order_by, ol.unit, la.allocated_stems, la.allocated_boxes,
                            la.confirmed_stems, la.pack_rate, la.confirmed_boxes, ol.remarks, sb.label AS sample_label, sb.boxes AS sample_boxes, ol.sample_box_id
                       FROM line_allocations la JOIN order_lines ol ON ol.id = la.order_line_id JOIN varieties v ON v.id = ol.variety_id
                       JOIN lengths l ON l.id = ol.length_id LEFT JOIN order_by ob ON ob.id = ol.order_by_id LEFT JOIN sample_boxes sb ON sb.id = ol.sample_box_id
                      WHERE ol.order_id = :o AND la.farm_id = :f ORDER BY ol.sample_box_id IS NOT NULL, ol.sample_box_id, v.name, l.sort_order", ['o' => $id, 'f' => $fo['farm_id']]);
    doc_open($company, 'Farm Order', $fo['farm_order_no'], fdate($fo['sent_at'] ?: date('Y-m-d')), ['Departure' => fdate($o['departure_date']), 'Customer order' => $o['order_no']], '', $fo['status'] === 'cancelled');
    $tStems = 0; $tBoxes = 0; $sample = null;
?>
<div class="grid">
  <div class="box"><h4>To farm</h4><div class="big"><?= e($fo['farm']) ?></div><div class="muted"><?= e($fo['contact_person']) ?><?= $fo['phone'] ? ' · ' . e($fo['phone']) : '' ?><?= $fo['email'] ? '<br>' . e($fo['email']) : '' ?></div></div>
  <div class="box"><h4>Ship for</h4><div class="kv">
    <span>Consignee</span><span><?= e($o['customer_name']) ?></span>
    <span>Destination</span><span><?= e($o['country'] ?: '—') ?></span>
    <span>Box type</span><span><?= e($o['box_type'] ?: '—') ?></span>
    <span>Shipping agent</span><span><?= e($o['shipping_agent'] ?: '—') ?></span>
    <span>Deliver by</span><span><?= fdate($o['departure_date'], 'D d M Y') ?></span>
  </div></div>
</div>
<div class="table-wrap"><table class="t">
  <thead><tr><th>Variety</th><th>Length</th><th>Mark</th><th class="r">Ordered</th><th class="c">Your price / stem (<?= e($fo['currency_code']) ?>)</th><th class="c">Stems confirmed</th><th class="c">Pack rate</th><th class="c">Boxes</th></tr></thead>
  <tbody>
  <?php foreach ($rows as $r):
      $isBox = $r['unit'] === 'boxes';
      if ($isBox) $tBoxes += (float)$r['allocated_boxes']; else $tStems += (int)$r['allocated_stems'];
      if ($r['sample_box_id'] && $r['sample_box_id'] !== $sample): $sample = $r['sample_box_id']; ?>
    <tr class="group"><td colspan="8">Sample box: <?= e($r['sample_label']) ?> (<?= qty($r['sample_boxes']) ?> box) — pack these together in one labelled sample box</td></tr>
  <?php endif; ?>
    <tr><td><?= variety_img($r['variety_image']) ?><strong><?= e($r['variety']) ?></strong><?= $r['colour'] ? ' <span class="muted">' . e($r['colour']) . '</span>' : '' ?></td><td><?= e($r['length']) ?> cm</td><td><?= e($r['order_by']) ?></td>
      <td class="r"><strong><?= $isBox ? qty($r['allocated_boxes']) . ' box' . ((float)$r['allocated_boxes'] == 1.0 ? '' : 'es') : qty($r['allocated_stems']) . ' stems' ?></strong></td>
      <td class="c"><span class="fill"></span></td>
      <td class="c"><?= $r['confirmed_stems'] !== null ? qty($r['confirmed_stems']) : '<span class="fill"></span>' ?></td>
      <td class="c"><?= $r['pack_rate'] !== null ? qty($r['pack_rate']) : '<span class="fill"></span>' ?></td>
      <td class="c"><?= $r['confirmed_boxes'] !== null ? qty($r['confirmed_boxes']) : '<span class="fill"></span>' ?></td></tr>
  <?php endforeach; ?>
  </tbody>
  <tfoot><tr><td colspan="3">Total</td><td class="r"><?= trim(($tStems ? qty($tStems) . ' stems' : '') . ($tStems && $tBoxes ? ' + ' : '') . ($tBoxes ? qty($tBoxes) . ' boxes' : '')) ?></td><td colspan="4"></td></tr></tfoot>
</table></div>
<div class="note">Please confirm the stems you can supply, <strong>your price per stem</strong> (including any offer), your pack rate (stems per box) and number of boxes, and return this order. Label every box with the mark shown and our order number <strong><?= e($fo['farm_order_no']) ?></strong>. Invoice us on what is delivered and accepted.</div>
<?php doc_close($company, ['Issued by ' . $company['name'], 'Confirmed by farm (name & signature)', 'Date']); ?>
<?php if ($n < count($farmOrders) - 1): ?><div class="pagebreak"></div><?php endif; ?>
<?php endforeach; ?>
