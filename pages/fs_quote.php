<?php
$pageScripts = ['fs.js'];
require __DIR__ . '/_fs_cfg.php';
$quoteId = (int)($_GET['id'] ?? 0);
?>
<div id="fqApp" data-id="<?= $quoteId ?>">
  <div class="page-head">
    <div class="title"><div class="ico"><i class="bi bi-chat-square-quote"></i></div>
      <div><h2 id="fqTitle"><?= $quoteId ? 'Freight quotation' : 'New freight quotation' ?></h2><div class="sub" id="fqSub">Client, route and pieces → compare every airline → send the quote. The client picks freight only, FOB or CIF.</div></div></div>
    <div class="actions d-flex gap-2 flex-wrap" id="fqActions"></div>
  </div>
  <div class="row g-3">
    <div class="col-xl-5">
      <div class="card mb-3"><div class="card-body">
        <form id="fqForm" class="row g-2" novalidate>
          <div class="col-12"><label class="form-label">Client <span class="req">*</span></label><select class="form-select" name="client_id"></select><div class="invalid-feedback" data-err="client_id"></div></div>
          <div class="col-6"><label class="form-label">Quote date</label><input type="date" class="form-control" name="quote_date"></div>
          <div class="col-6"><label class="form-label">Valid until</label><input type="date" class="form-control" name="valid_until"></div>
          <div class="col-3"><label class="form-label">From</label><input class="form-control text-uppercase" name="origin" maxlength="3"></div>
          <div class="col-9"><label class="form-label">Destination <span class="req">*</span></label><select class="form-select" name="destination_id"></select><div class="invalid-feedback" data-err="destination_id"></div></div>
          <div class="col-12"><label class="form-label">Commodity <span class="req">*</span></label><select class="form-select" name="commodity_id"></select><div class="invalid-feedback" data-err="commodity_id"></div></div>
          <div class="col-12"><label class="form-label">Goods description</label><input class="form-control" name="goods_description" placeholder="e.g. Chilled goat meat in cartons"></div>
          <div class="col-4"><label class="form-label">Quote in</label><select class="form-select" name="currency_id"></select></div>
          <div class="col-4"><label class="form-label">Margin %</label><input type="number" min="0" max="100" step="0.5" class="form-control" name="margin_pct"><div class="form-text">Usually 10–15%</div></div>
          <div class="col-4"><label class="form-label">Client wants</label><select class="form-select" name="basis"><option value="freight">Freight only</option><option value="FOB">FOB</option><option value="CIF">CIF</option></select></div>
          <div class="col-6 fq-cif"><label class="form-label">Goods value (FOB)</label><input type="number" min="0" step="0.01" class="form-control" name="goods_value"><div class="form-text">For a CIF price: goods + freight + insurance</div></div>
          <div class="col-6 fq-cif"><label class="form-label">Insurance</label><input type="number" min="0" step="0.01" class="form-control" name="insurance"></div>
          <div class="col-12"><label class="form-label">Notes on the quote</label><textarea class="form-control" name="notes" rows="2"></textarea></div>
        </form>
      </div></div>
      <div class="card"><div class="card-body">
        <h6 class="fw-bold">Pieces &amp; dimensions <span class="small fw-normal text-secondary">— volumetric weight = L × W × H / <?= (int)$fsCfg['divisor'] ?> per piece</span></h6>
        <div id="fqPieces"></div>
        <div class="invalid-feedback d-block" data-err="pieces"></div>
      </div></div>
    </div>
    <div class="col-xl-7">
      <div class="card mb-3"><div class="card-body">
        <div class="d-flex align-items-center mb-2"><h6 class="fw-bold mb-0 me-auto"><i class="bi bi-airplane me-1"></i>Airline options</h6><span class="small text-secondary" id="fqKg"></span></div>
        <div id="fqOptions"><div class="empty"><i class="bi bi-airplane"></i>Choose the destination and commodity and add the pieces.</div></div>
        <div class="mt-2"><label class="form-label">Recommendation printed on the quote</label><input class="form-control" id="fqRec" maxlength="255" placeholder="Filled in automatically — edit if you want to say it differently"></div>
      </div></div>
      <div class="card"><div class="card-body" id="fqTotals"></div></div>
    </div>
  </div>
</div>
<?php ob_start(); ?>
(function () {
  const { get, api, esc, fmt, num, select2, setSelect, debounce, busy, confirm, toast, can, modalForm } = App;
  const C = window.FS_CFG;
  const ID = +$('#fqApp').data('id');
  const $f = $('#fqForm'); const F = (n) => $f.find(`[name="${n}"]`);
  let Q = null, pieces = [], weights = null, last = null, chosen = null, recId = null, recTouched = false;
  const locked = () => Q && Q.shipment_id;

  select2(F('client_id'), 'fs_clients', { required: true }); select2(F('destination_id'), 'fs_destinations', { required: true });
  select2(F('commodity_id'), 'fs_commodities', { required: true }); select2(F('currency_id'), 'currencies', { required: true });
  F('client_id').on('select2:select', (e) => { if (e.params.data.currency_id) setSelect(F('currency_id'), 'currencies', e.params.data.currency_id); });
  const toggleCif = () => $('.fq-cif').toggle(F('basis').val() !== 'freight');
  F('basis').on('change', () => { toggleCif(); totals(); });

  const piecesUi = (list) => App.FS.piecesEditor($('#fqPieces'), list, (w, l) => { weights = w; pieces = l.filter(p => num(p.pieces) > 0); refresh(); });

  const refresh = debounce(async () => {
    const dest = F('destination_id').val(), com = F('commodity_id').val();
    $('#fqKg').text(weights ? `Chargeable ${fmt.qty(weights.chargeable_kg)} kg (${weights.basis})` : '');
    if (!dest || !com || !pieces.length) { totals(); return; }
    $('#fqOptions').html(App.loader('Comparing airlines…'));
    try {
      last = await get('fs.finder', { destination_id: dest, commodity_id: com, currency_id: F('currency_id').val(), margin_pct: F('margin_pct').val(), date: F('quote_date').val(), origin: F('origin').val(), pieces: JSON.stringify(pieces) }, { quiet: true });
      if (chosen === null && Q && Q.options.length) chosen = Q.options.map(o => +o.rate_id).filter(Boolean);
      if (recId === null) { const r = (Q && Q.options.find(o => +o.is_recommended)) || last.options.find(o => o.is_recommended); recId = r ? +r.rate_id : null; }
      if (!recTouched && !(Q && Q.recommendation)) $('#fqRec').val(last.recommendation || '');
      drawOptions();
    } catch (e) { $('#fqOptions').html(`<div class="empty"><i class="bi bi-exclamation-triangle"></i>${esc(e.message || 'Could not load rates')}</div>`); }
    totals();
  }, 300);

  const drawOptions = () => {
    $('#fqOptions').html(App.FS.optionsTable(last, { selectable: !locked(), chosen, recommended: recId }));
    if (locked()) $('#fqOptions input').prop('disabled', true);
  };
  $('#fqOptions').on('change', '[data-opt]', function () { chosen = $('#fqOptions [data-opt]:checked').map(function () { return +$(this).data('opt'); }).get(); totals(); });
  $('#fqOptions').on('change', '[name="fsRec"]', function () { recId = +this.value; drawOptions(); totals(); });
  $('#fqRec').on('input', () => { recTouched = true; });
  F('destination_id').add(F('commodity_id')).add(F('currency_id')).on('change', () => { chosen = null; recId = null; refresh(); });
  F('margin_pct').on('input', refresh); F('quote_date').on('change', refresh);
  $f.find('[name="goods_value"],[name="insurance"]').on('input', totals);

  function totals() {
    const o = last && last.options.find(x => +x.rate_id === +recId) || (last && last.options[0]);
    const code = last && last.options[0] ? last.options[0].currency : '';
    if (!o) { $('#fqTotals').html('<div class="text-secondary small">The price summary appears once an airline option is available.</div>'); return; }
    const gv = num(F('goods_value').val()), ins = num(F('insurance').val());
    const basis = F('basis').val();
    const line = (l, v, cls = '') => `<div class="d-flex justify-content-between ${cls}"><span>${l}</span><span class="tabular">${esc(code)} ${fmt.money(v)}</span></div>`;
    $('#fqTotals').html(`<h6 class="fw-bold"><i class="bi bi-calculator me-1"></i>Price summary — ${esc(o.airline)}</h6>
      ${line('Airline cost', o.cost, 'text-secondary small')}${line(`Margin ${fmt.qty(F('margin_pct').val())}%`, o.sell - o.cost, 'text-secondary small')}
      ${line('Freight to the client', o.sell, 'fw-semibold')}
      ${basis !== 'freight' ? `<hr class="my-2">${line('Goods (FOB)', gv)}${line('Freight', o.sell)}${ins ? line('Insurance', ins) : ''}${line('CIF total', gv + o.sell + ins, 'fw-bold fs-5')}
        <div class="small text-secondary mt-1">FOB: the client pays ${esc(code)} ${fmt.money(gv)} for the goods and the freight separately (${esc(code)} ${fmt.money(o.sell)}). CIF: one price of ${esc(code)} ${fmt.money(gv + o.sell + ins)}.</div>` : ''}
      <div class="small text-secondary mt-2">Profit on this freight: <strong>${esc(code)} ${fmt.money(o.sell - o.cost)}</strong></div>`);
  }

  function actions() {
    const b = [];
    if (ID) b.push(`<a class="btn btn-green" target="_blank" href="print.php?doc=fs_quote&id=${ID}"><i class="bi bi-printer me-1"></i>Print quote</a>`);
    if (!locked() && can(ID ? 'freight.edit' : 'freight.create')) b.push('<button class="btn btn-primary" id="fqSave"><i class="bi bi-check2 me-1"></i>Save quote</button>');
    if (ID && !locked() && can('freight.edit')) {
      b.push(`<div class="dropdown"><button class="btn btn-light dropdown-toggle" data-bs-toggle="dropdown">Status: ${esc(Q.status)}</button><ul class="dropdown-menu dropdown-menu-end">
        ${['draft', 'sent', 'declined', 'expired'].map(s => `<li><a class="dropdown-item" href="#" data-status="${s}">Mark ${s}</a></li>`).join('')}</ul></div>`);
    }
    if (ID && !locked() && can('freight.invoice')) b.push('<button class="btn btn-success" id="fqShip"><i class="bi bi-airplane-engines me-1"></i>Client accepted — book shipment</button>');
    if (locked()) b.push(`<a class="btn btn-success" href="index.php?p=fs_shipments"><i class="bi bi-receipt me-1"></i>Shipment ${esc(Q.shipment_no || '')}</a><a class="btn btn-light" target="_blank" href="print.php?doc=fs_invoice&id=${Q.shipment_id}"><i class="bi bi-printer me-1"></i>Invoice</a>`);
    if (ID && !locked() && can('freight.delete')) b.push('<button class="btn btn-light text-danger btn-icon" id="fqDel" title="Delete"><i class="bi bi-trash"></i></button>');
    $('#fqActions').html(b.join(''));
  }

  $('#fqActions').on('click', '#fqSave', async function () {
    $f.find('.is-invalid').removeClass('is-invalid'); $('[data-err]').text('');
    const d = Object.fromEntries(new FormData($f[0]).entries());
    Object.assign(d, { id: ID, pieces, rate_ids: chosen || (last ? last.options.map(o => o.rate_id) : []), recommended_rate_id: recId || 0, recommendation: $('#fqRec').val() });
    busy(this, true, 'Saving…');
    try { const r = await api('fs.quote_save', d); if (!ID) location.href = 'index.php?p=fs_quote&id=' + r.id; else load(); }
    catch (e) { if (e.errors) Object.entries(e.errors).forEach(([k, v]) => { F(k).addClass('is-invalid'); $(`[data-err="${k}"]`).text(v); }); }
    finally { busy(this, false); }
  });
  $('#fqActions').on('click', '[data-status]', async function (e) { e.preventDefault(); await api('fs.quote_status', { id: ID, status: $(this).data('status') }).catch(() => {}); load(); });
  $('#fqActions').on('click', '#fqDel', async () => { if (await confirm({ title: 'Delete this quote?', icon: 'warning', danger: true, confirmText: 'Delete' })) { await api('fs.quote_delete', { id: ID }); location.href = 'index.php?p=fs_quotes'; } });
  $('#fqActions').on('click', '#fqShip', () => {
    const opts = Q.options.map(o => `<option value="${o.id}" ${+o.is_recommended ? 'selected' : ''}>${esc(o.airline)} — ${esc(Q.currency)} ${fmt.money(o.sell)}${o.routing ? ' · ' + esc(o.routing) : ''}</option>`).join('');
    const html = `<div class="modal fade" tabindex="-1"><div class="modal-dialog"><form class="modal-content">
      <div class="modal-header"><h5 class="modal-title"><i class="bi bi-airplane-engines text-success"></i>Book shipment & invoice</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
      <div class="modal-body row g-2">
        <div class="col-12"><label class="form-label">Airline the client accepted</label><select class="form-select" name="option_id">${opts}</select></div>
        <div class="col-6"><label class="form-label">Invoice date</label><input type="date" class="form-control" name="invoice_date" value="${App.today()}"></div>
        <div class="col-6"><label class="form-label">Departure</label><input type="date" class="form-control" name="departure_date"></div>
        <div class="col-6"><label class="form-label">AWB</label><input class="form-control" name="awb_no"></div>
        <div class="col-6"><label class="form-label">Flight</label><input class="form-control" name="flight_no"></div>
        <div class="col-12 small text-secondary">An invoice for the client is issued from this (Freight Space number series) and the airline cost is recorded against the airline.</div>
      </div>
      <div class="modal-footer"><button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button><button class="btn btn-success" type="submit">Book & invoice</button></div></form></div></div>`;
    const $m = $(html).appendTo('body'); const modal = new bootstrap.Modal($m[0]);
    $m.find('form').on('submit', async function (e) {
      e.preventDefault(); const d = Object.fromEntries(new FormData(this).entries()); d.id = ID;
      const $b = $(this).find('[type=submit]'); busy($b, true, 'Booking…');
      try { const r = await api('fs.quote_ship', d); modal.hide(); window.open('print.php?doc=fs_invoice&id=' + r.id, '_blank'); load(); } catch (err) { busy($b, false); }
    });
    $m.on('hidden.bs.modal', () => $m.remove()); modal.show();
  });

  async function load() {
    if (ID) {
      Q = await get('fs.quote_get', { id: ID }, { quiet: true });
      if (Q.shipment_id) { const s = await get('resource.get', { _resource: 'fs_shipments', id: Q.shipment_id }, { quiet: true, silent: true }).catch(() => null); Q.shipment_no = s ? s.invoice_no : ''; }
      $('#fqTitle').text('Quotation ' + Q.quote_no);
      $('#fqSub').html(`${esc(Q.client)} · ${esc(Q.destination)} · ${esc(Q.commodity)} · <span class="pill pill-secondary">${esc(Q.status)}</span>${locked() ? ' · booked' : ''}`);
      ['quote_date', 'valid_until', 'origin', 'goods_description', 'margin_pct', 'basis', 'goods_value', 'insurance', 'notes'].forEach(k => F(k).val(Q[k] ?? ''));
      await Promise.all([setSelect(F('client_id'), 'fs_clients', Q.client_id, Q.client), setSelect(F('destination_id'), 'fs_destinations', Q.destination_id),
        setSelect(F('commodity_id'), 'fs_commodities', Q.commodity_id, Q.commodity), setSelect(F('currency_id'), 'currencies', Q.currency_id)]);
      $('#fqRec').val(Q.recommendation || '');
      chosen = Q.options.map(o => +o.rate_id).filter(Boolean); recId = (Q.options.find(o => +o.is_recommended) || {}).rate_id || null;
      piecesUi(Q.pieces);
      if (locked()) { $f.find('input,select,textarea').prop('disabled', true); $('#fqPieces input, #fqPieces button, #fqPieces select, #fqRec').prop('disabled', true); }
    } else {
      F('quote_date').val(App.today()); F('origin').val(C.origin); F('margin_pct').val(C.margin);
      const d = new Date(); d.setDate(d.getDate() + 7); F('valid_until').val(d.toISOString().slice(0, 10));
      await setSelect(F('currency_id'), 'currencies', C.currencyId);
      let draft = null;
      if (new URLSearchParams(location.search).get('from') === 'finder') { try { draft = JSON.parse(sessionStorage.getItem('fsQuoteDraft') || 'null'); sessionStorage.removeItem('fsQuoteDraft'); } catch (e) {} }
      if (draft) {
        await Promise.all([setSelect(F('destination_id'), 'fs_destinations', draft.destination_id, draft.destination), setSelect(F('commodity_id'), 'fs_commodities', draft.commodity_id, draft.commodity),
          setSelect(F('currency_id'), 'currencies', draft.currency_id)]);
        F('margin_pct').val(draft.margin_pct);
      }
      piecesUi(draft ? draft.pieces : []);
    }
    toggleCif(); actions();
  }
  load();
})();
<?php $pageInline = ob_get_clean(); ?>
