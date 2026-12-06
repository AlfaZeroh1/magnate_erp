<?php $pageScripts = ['fs.js']; require __DIR__ . '/_fs_cfg.php'; ?>
<div class="page-head">
  <div class="title"><div class="ico"><i class="bi bi-search"></i></div>
    <div><h2>Rate Finder</h2><div class="sub">Pick a destination and what is shipped: every airline flying there appears with its current rate, transit time and your price after margin — priced on the chargeable weight (actual or volumetric, whichever is higher).</div></div></div>
  <div class="actions"><?php if (can('freight.create')): ?><button class="btn btn-primary" id="fnQuote" disabled><i class="bi bi-chat-square-quote me-1"></i>Make a quote from this</button><?php endif; ?></div>
</div>
<div class="row g-3">
  <div class="col-lg-5"><div class="card h-100"><div class="card-body">
    <div class="row g-2">
      <div class="col-12"><label class="form-label">Destination <span class="req">*</span></label><select class="form-select" id="fnDest"></select></div>
      <div class="col-12"><label class="form-label">Commodity <span class="req">*</span></label><select class="form-select" id="fnCom"></select></div>
      <div class="col-6"><label class="form-label">Quote in</label><select class="form-select" id="fnCur"></select></div>
      <div class="col-6"><label class="form-label">Margin %</label><input type="number" min="0" max="100" step="0.5" class="form-control" id="fnMargin"></div>
    </div>
    <hr><h6 class="fw-bold">Pieces &amp; dimensions</h6>
    <div id="fnPieces"></div>
  </div></div></div>
  <div class="col-lg-7"><div class="card h-100"><div class="card-body" id="fnResult"><div class="empty"><i class="bi bi-airplane"></i>Choose a destination and a commodity.</div></div></div></div>
</div>
<?php ob_start(); ?>
(function () {
  const { get, select2, setSelect, debounce } = App;
  const C = window.FS_CFG;
  select2('#fnDest', 'fs_destinations', { required: true }); select2('#fnCom', 'fs_commodities', { required: true }); select2('#fnCur', 'currencies', { required: true });
  setSelect('#fnCur', 'currencies', C.currencyId); $('#fnMargin').val(C.margin);
  let pieces = [];
  const run = debounce(async () => {
    const dest = $('#fnDest').val(), com = $('#fnCom').val();
    $('#fnQuote').prop('disabled', !(dest && com));
    if (!dest || !com) return;
    $('#fnResult').html(App.loader('Comparing airlines…'));
    try {
      const r = await get('fs.finder', { destination_id: dest, commodity_id: com, currency_id: $('#fnCur').val(), margin_pct: $('#fnMargin').val(), pieces: JSON.stringify(pieces) }, { quiet: true });
      $('#fnResult').html(`<div class="small text-secondary mb-2">Priced on <strong>${App.fmt.qty(r.chargeable_kg)} kg</strong> chargeable${r.weights ? '' : ' (enter pieces for an exact price)'}.</div>` + App.FS.optionsTable(r));
    } catch (e) { $('#fnResult').html(`<div class="empty"><i class="bi bi-exclamation-triangle"></i>${App.esc(e.message || 'Could not load rates')}</div>`); }
  }, 300);
  App.FS.piecesEditor($('#fnPieces'), [], (w, list) => { pieces = list.filter(p => +p.pieces > 0); run(); });
  $('#fnDest,#fnCom,#fnCur').on('change', run); $('#fnMargin').on('input', run);
  $('#fnQuote').on('click', () => {
    const q = { destination_id: $('#fnDest').val(), destination: $('#fnDest option:selected').text(), commodity_id: $('#fnCom').val(), commodity: $('#fnCom option:selected').text(), currency_id: $('#fnCur').val(), margin_pct: $('#fnMargin').val(), pieces };
    try { sessionStorage.setItem('fsQuoteDraft', JSON.stringify(q)); } catch (e) {}
    location.href = 'index.php?p=fs_quote&from=finder';
  });
})();
<?php $pageInline = ob_get_clean(); ?>
