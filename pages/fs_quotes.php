<div class="page-head">
  <div class="title"><div class="ico"><i class="bi bi-chat-square-quote"></i></div>
    <div><h2>Freight Quotations</h2><div class="sub">Freight Space is its own business: airline rates per destination and commodity → a quote on the chargeable weight with your margin (freight only, FOB or CIF) → the accepted option becomes a shipment and invoice.</div></div></div>
  <div class="actions"><?php if (can('freight.create')): ?><a class="btn btn-primary" href="index.php?p=fs_quote"><i class="bi bi-plus-lg me-1"></i>New quote</a><?php endif; ?></div>
</div>
<div class="row g-2 mb-3" id="fsKpi"></div>
<div class="card mb-3"><div class="card-body py-2"><div class="row g-2 align-items-end">
  <div class="col-6 col-md-2"><label class="form-label">Status</label><select class="form-select form-select-sm" id="fStatus"><option value="">All</option><option value="draft">Draft</option><option value="sent">Sent</option><option value="accepted">Accepted</option><option value="declined">Declined</option><option value="expired">Expired</option></select></div>
  <div class="col-12 col-md-4"><label class="form-label">Client</label><select class="form-select form-select-sm" id="fClient"></select></div>
</div></div></div>
<div class="card"><div class="card-body">
  <table class="table table-hover w-100" id="fqTable"><thead><tr><th>Quote</th><th>Date</th><th>Client</th><th>Destination</th><th>Commodity</th><th>Basis</th><th class="num">Chargeable kg</th><th>Recommended</th><th class="num">Price</th><th>Status</th><th></th></tr></thead></table>
</div></div>
<?php ob_start(); ?>
(function () {
  const { get, esc, fmt, table, select2, MG } = App;
  const pill = { draft: 'secondary', sent: 'info', accepted: 'success', declined: 'danger', expired: 'warning' };
  select2('#fClient', 'fs_clients', { placeholder: 'All clients' });
  get('fs.summary', {}, { quiet: true }).then(k => {
    const box = (l, v, s = '') => `<div class="col-6 col-md-3"><div class="card h-100"><div class="card-body py-2"><div class="small text-secondary">${l}</div><div class="fs-5 fw-bold tabular">${v}</div>${s ? `<div class="small text-secondary">${s}</div>` : ''}</div></div></div>`;
    $('#fsKpi').html(box('Open quotes', fmt.int(k.quotes_open)) + box('Live airline rates', fmt.int(k.rates), k.rates_expiring ? `<span class="text-warning">${k.rates_expiring} expire this week</span>` : '')
      + box('Shipments this month', fmt.int(k.shipments_month)) + box('Margin this month', MG.base.code + ' ' + fmt.money(k.margin_month, 0)));
  }).catch(() => {});
  const dt = table('#fqTable', {
    ajax: (d, cb) => get('fs.quote_list', { status: $('#fStatus').val(), client_id: $('#fClient').val() }, { quiet: true }).then(r => cb({ data: r })).catch(() => cb({ data: [] })),
    columns: [
      { data: 'quote_no', render: (v, t, r) => t === 'display' ? `<a class="fw-semibold" href="index.php?p=fs_quote&id=${r.id}">${esc(v)}</a>` : v },
      { data: 'quote_date', render: (v, t) => t === 'display' ? fmt.date(v) : v },
      { data: 'client' },
      { data: 'destination', render: (v, t, r) => esc(v) + (r.airport_code ? ` <span class="text-secondary small">${esc(r.airport_code)}</span>` : '') },
      { data: 'commodity' },
      { data: 'basis', render: (v) => v === 'freight' ? 'Freight only' : esc(v) },
      { data: 'chargeable_kg', className: 'num', render: (v, t) => t === 'display' ? fmt.qty(v) : v },
      { data: 'airline', render: (v) => esc(v || '') },
      { data: 'price', className: 'num', render: (v, t, r) => t === 'display' ? (v !== null ? `<span class="small text-secondary">${esc(r.currency)}</span> ${fmt.money(v)}` : '') : +v },
      { data: 'status', render: (v, t, r) => `<span class="pill pill-${pill[v]}">${esc(v)}</span>${r.invoice_no ? ` <span class="small">→ ${esc(r.invoice_no)}</span>` : ''}` },
      { data: null, orderable: false, className: 'actions', render: (r) => `<a class="btn btn-sm btn-light" target="_blank" href="print.php?doc=fs_quote&id=${r.id}" title="Print"><i class="bi bi-printer"></i></a><a class="btn btn-sm btn-light" href="index.php?p=fs_quote&id=${r.id}" title="Open"><i class="bi bi-box-arrow-up-right"></i></a>` }
    ], order: [[1, 'desc']]
  });
  $('#fStatus,#fClient').on('change', () => dt.ajax.reload());
})();
<?php $pageInline = ob_get_clean(); ?>
