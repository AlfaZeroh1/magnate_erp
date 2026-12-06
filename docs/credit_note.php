<?php
/** Credit note — what is credited against an invoice. The farm charge-back is internal and not printed for the customer unless ?internal=1. */
use App\Core\DB;

$cn = DB::one("SELECT cn.*, cur.code AS currency, i.invoice_no, i.invoice_date, c.name AS customer, c.address, co.name AS country, o.order_no
                 FROM credit_notes cn JOIN currencies cur ON cur.id = cn.currency_id JOIN invoices i ON i.id = cn.invoice_id
                 JOIN customers c ON c.id = cn.customer_id LEFT JOIN countries co ON co.id = c.country_id LEFT JOIN orders o ON o.id = cn.order_id
                WHERE cn.id = :id", ['id' => $id]);
if (!$cn) throw new App\Core\HttpException('Credit note not found.', 404);
$lines = DB::all('SELECT cnl.*, f.name AS farm, fc.code AS farm_currency FROM credit_note_lines cnl LEFT JOIN farms f ON f.id = cnl.farm_id
                    LEFT JOIN currencies fc ON fc.id = cnl.farm_currency_id WHERE cnl.credit_note_id = :id ORDER BY cnl.id', ['id' => $id]);
$internal = !empty($_GET['internal']);
$void = $cn['status'] === 'void';
$docTitle = 'Credit Note'; $docNo = $cn['credit_note_no'];
doc_open($company, 'Credit Note', $cn['credit_note_no'], fdate($cn['credit_date']), ['Invoice' => $cn['invoice_no'], 'Invoice date' => fdate($cn['invoice_date']), 'Order' => $cn['order_no']], $void ? 'Void' : '', $void);
?>
<div class="grid">
  <div class="box"><h4>Credit to</h4><div class="big"><?= e($cn['customer']) ?></div><div class="muted"><?= nl2br(e($cn['address'] ?? '')) ?><?= $cn['country'] ? '<br>' . e($cn['country']) : '' ?></div></div>
  <div class="box"><h4>Reason</h4><div><?= e($cn['reason']) ?></div></div>
</div>
<div class="table-wrap"><table class="t">
  <thead><tr><th>Description</th><th class="r">Stems cm</th><th class="r">Quantity</th><th class="r">Price</th><th class="r">Amount (<?= e($cn['currency']) ?>)</th><?php if ($internal): ?><th>Charged back to farm</th><?php endif; ?></tr></thead>
  <tbody><?php foreach ($lines as $l): ?>
    <tr><td><strong><?= e($l['description']) ?></strong></td><td class="r"><?= e($l['length_label']) ?></td><td class="r"><?= qty($l['quantity']) ?> <?= e($l['unit'] === 'lot' ? '' : $l['unit']) ?></td>
      <td class="r"><?= price_fmt($l['unit_price']) ?></td><td class="r"><?= money($l['amount']) ?></td>
      <?php if ($internal): ?><td class="muted"><?= $l['farm_id'] ? e($l['farm']) . ': ' . qty($l['farm_quantity']) . ' × ' . price_fmt($l['farm_unit_price']) . ' = ' . e($l['farm_currency']) . ' ' . money($l['farm_amount']) : '—' ?></td><?php endif; ?></tr>
  <?php endforeach; ?></tbody>
</table></div>
<div class="totals"><div class="grand"><span>Total credited</span><span><?= e($cn['currency']) ?> <?= money($cn['total']) ?></span></div></div>
<div class="note">This amount has been credited to your account against invoice <?= e($cn['invoice_no']) ?>.</div>
<?php if ($cn['notes']): ?><div class="note"><?= nl2br(e($cn['notes'])) ?></div><?php endif; ?>
<?php doc_close($company, ['Authorised signature', 'Company stamp']); ?>
