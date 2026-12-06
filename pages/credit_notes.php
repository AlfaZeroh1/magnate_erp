<?php $pageScripts = ['credit_note.js']; ?>
<div class="page-head">
  <div class="title"><div class="ico"><i class="bi bi-receipt-cutoff"></i></div>
    <div><h2>Credit Notes</h2><div class="sub">Credits against invoices — spoiled, rejected or cancelled flowers, in part or in full. They reduce what the customer owes and, where the farm is charged back, what you owe the farm.</div></div></div>
  <div class="actions"><?php if (can('invoices.credit')): ?><button class="btn btn-primary" id="cnNew"><i class="bi bi-plus-lg me-1"></i>New credit note</button><?php endif; ?></div>
</div>
<div class="card mb-3"><div class="card-body py-2">
  <div class="row g-2 align-items-end">
    <div class="col-6 col-md-2"><label class="form-label">Status</label><select class="form-select form-select-sm" id="fStatus"><option value="open">Open</option><option value="void">Void</option><option value="">All</option></select></div>
    <div class="col-6 col-md-2"><label class="form-label">From</label><input type="date" class="form-control form-control-sm" id="fFrom"></div>
    <div class="col-6 col-md-2"><label class="form-label">To</label><input type="date" class="form-control form-control-sm" id="fTo"></div>
    <div class="col-12 col-md-4"><label class="form-label">Customer</label><select class="form-select form-select-sm" id="fCust"></select></div>
  </div>
</div></div>
<div class="card"><div class="card-body">
  <table class="table table-hover w-100" id="cnTableList"><thead><tr>
    <th>Credit note</th><th>Date</th><th>Customer</th><th>Invoice</th><th>Reason</th><th class="num">Amount</th><th class="num">Base (<?= e(App\Core\Fx::baseCode()) ?>)</th><th class="num">Farm charge-back (<?= e(App\Core\Fx::baseCode()) ?>)</th><th>Status</th><th></th>
  </tr></thead>
  <tfoot><tr><th colspan="6">Total (open)</th><th class="num" id="tBase"></th><th class="num" id="tFarm"></th><th colspan="2"></th></tr></tfoot></table>
</div></div>
<?php ob_start(); ?>
(function () {
  const { get, api, esc, fmt, table, select2, confirm, can, modalForm } = App;
  select2('#fCust', 'customers', { placeholder: 'All customers' });
  const dt = table('#cnTableList', {
    ajax: (d, cb) => get('credits.list', { status: $('#fStatus').val(), from: $('#fFrom').val(), to: $('#fTo').val(), customer_id: $('#fCust').val() }, { quiet: true }).then(r => cb({ data: r })).catch(() => cb({ data: [] })),
    columns: [
      { data: 'credit_note_no', render: (v, t, r) => t === 'display' ? `<a class="fw-semibold" target="_blank" href="print.php?doc=credit_note&id=${r.id}">${esc(v)}</a>` : v },
      { data: 'credit_date', render: (v, t) => t === 'display' ? fmt.date(v) : v },
      { data: 'customer' },
      { data: 'invoice_no', render: (v, t, r) => t === 'display' ? `<a target="_blank" href="print.php?doc=invoice&id=${r.invoice_id}">${esc(v)}</a>${r.order_no ? ` <a class="small" href="index.php?p=order&id=${r.order_id}#money">${esc(r.order_no)}</a>` : ''}` : v },
      { data: 'reason', render: (v) => esc(v) },
      { data: 'total', className: 'num', render: (v, t, r) => t === 'display' ? `<span class="small text-secondary">${esc(r.currency)}</span> ${fmt.money(v)}` : v },
      { data: 'base_total', className: 'num', render: (v, t) => t === 'display' ? fmt.money(v) : v },
      { data: 'farm_base_total', className: 'num', render: (v, t) => t === 'display' ? (+v ? fmt.money(v) : '') : v },
      { data: 'status', render: (v) => v === 'open' ? '<span class="pill pill-success">Open</span>' : '<span class="pill pill-danger">Void</span>' },
      { data: null, orderable: false, className: 'actions', render: (r) => `<a class="btn btn-sm btn-light" target="_blank" href="print.php?doc=credit_note&id=${r.id}" title="Print"><i class="bi bi-printer"></i></a>
          ${r.status === 'open' && can('invoices.void') ? `<button class="btn btn-sm btn-light text-danger" data-void="${r.id}" data-no="${esc(r.credit_note_no)}" title="Void"><i class="bi bi-x-circle"></i></button>` : ''}` }
    ],
    order: [[1, 'desc']],
    footerCallback: function () {
      const rows = this.api().rows({ search: 'applied' }).data().toArray().filter(r => r.status === 'open');
      $('#tBase').text(fmt.money(rows.reduce((s, r) => s + (+r.base_total || 0), 0)));
      $('#tFarm').text(fmt.money(rows.reduce((s, r) => s + (+r.farm_base_total || 0), 0)));
    }
  });
  $('#fStatus,#fFrom,#fTo,#fCust').on('change', () => dt.ajax.reload());
  $('#cnNew').on('click', () => modalForm({ title: 'Credit note — choose the invoice', icon: 'bi-receipt-cutoff', size: 'md', submitText: 'Next',
    fields: [{ name: 'invoice_id', label: 'Invoice', type: 'select', source: 'invoices', required: true, col: 12 }],
    onSubmit: async (d) => { setTimeout(() => App.creditNoteModal(d.invoice_id, () => dt.ajax.reload()), 300); } }));
  $('#cnTableList').on('click', '[data-void]', async function () {
    const reason = await confirm({ title: 'Void credit note ' + $(this).data('no') + '?', text: 'The customer and farm balances go back to what they were before it.', input: 'text', inputLabel: 'Reason', icon: 'warning', confirmText: 'Void', danger: true });
    if (reason) { await api('credits.void', { id: $(this).data('void'), reason }).catch(() => {}); dt.ajax.reload(); }
  });
})();
<?php $pageInline = ob_get_clean(); ?>
