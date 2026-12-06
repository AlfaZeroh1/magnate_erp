<div class="page-head">
  <div class="title"><div class="ico"><i class="bi bi-currency-dollar"></i></div>
    <div><h2>Selling Prices</h2><div class="sub">Each customer has their own price per variety and stem length. A new order line takes the customer's price first, then the general price, and stays editable on the order.</div></div></div>
</div>
<div class="card mb-3"><div class="card-body py-2">
  <div class="row g-2 align-items-end">
    <div class="col-12 col-md-4"><label class="form-label">Price list</label><select class="form-select" id="pmCustomer"></select></div>
    <div class="col-6 col-md-2"><label class="form-label">Currency</label><select class="form-select" id="pmCurrency"></select></div>
    <div class="col-6 col-md-3"><label class="form-label">Find variety</label><input class="form-control" id="pmSearch" placeholder="Name, colour or category"></div>
    <div class="col-12 col-md-3 d-flex gap-2 flex-wrap justify-content-md-end">
      <?php if (can('selling_prices.edit')): ?>
      <button class="btn btn-light d-none" id="pmCopy"><i class="bi bi-copy me-1"></i>Copy from…</button>
      <button class="btn btn-primary" id="pmSave" disabled><i class="bi bi-check2 me-1"></i>Save changes</button>
      <?php endif; ?>
    </div>
  </div>
  <div class="small text-secondary mt-2" id="pmInfo"></div>
</div></div>
<div class="card"><div class="card-body p-0">
  <div class="table-responsive" style="max-height:70vh"><table class="table table-sm align-middle mb-0 price-matrix" id="pmTable"></table></div>
</div></div>
<style>
  .price-matrix thead th { position: sticky; top: 0; background: var(--bs-body-bg, #fff); z-index: 2; white-space: nowrap; }
  .price-matrix td:first-child, .price-matrix th:first-child { position: sticky; left: 0; background: var(--bs-body-bg, #fff); z-index: 1; min-width: 220px; }
  .price-matrix .pm-in { width: 84px; text-align: right; margin-left: auto; }
  .price-matrix .pm-in.changed { background: #fef9c3; border-color: #eab308; }
  .price-matrix .pm-gen { font-size: .72rem; color: #64748b; text-align: right; white-space: nowrap; }
  .price-matrix tr.cat td { background: #f8fafc; font-weight: 700; font-size: .8rem; text-transform: uppercase; letter-spacing: .04em; }
</style>
<?php ob_start(); ?>
(function () {
  const { get, api, esc, fmt, select2, setSelect, confirm, can, busy, toast, MG, modalForm } = App;
  const editable = can('selling_prices.edit');
  let M = null; const changed = new Map();
  const $c = $('#pmCustomer'), $cur = $('#pmCurrency');
  // "General price list" is customer 0
  $c.select2({ theme: 'bootstrap-5', width: '100%', data: [{ id: '0', text: 'General price list (all customers)' }],
    ajax: { url: 'api.php', delay: 200, data: (p) => ({ r: 'resource.options', source: 'customers', q: p.term || '' }),
      processResults: (res) => ({ results: [{ id: '0', text: 'General price list (all customers)' }].concat(((res && res.data) || []).map(x => ({ id: String(x.id), text: x.text }))) }) } });
  select2($cur, 'currencies', { required: true });
  const key = (v, l) => v + '_' + l;
  const P = (n) => +n ? (+n).toFixed(4).replace(/0+$/, '').replace(/\.$/, '') : '';

  async function load() {
    if (changed.size && !(await confirm({ title: 'Discard unsaved changes?', icon: 'warning', confirmText: 'Discard' }))) return false;
    changed.clear(); $('#pmSave').prop('disabled', true);
    $('#pmTable').html(`<tbody><tr><td class="p-4">${App.loader('Loading prices…')}</td></tr></tbody>`);
    M = await get('pricing.matrix', { customer_id: $c.val() || 0 }, { quiet: true });
    await setSelect($cur, 'currencies', M.default_currency_id);
    $('#pmCopy').toggleClass('d-none', !M.customer);
    const n = Object.keys(M.prices).length;
    $('#pmInfo').html(M.customer
      ? `<i class="bi bi-person me-1"></i><strong>${esc(M.customer.name)}</strong> pays in ${esc(M.customer.currency)} · ${n} price(s) on this list. Grey figures are the general price, used when this customer has none.`
      : `<i class="bi bi-globe2 me-1"></i>General list · ${n} price(s). Used for any customer without their own price for a variety/length.`);
    draw();
    return true;
  }

  function draw() {
    const q = $('#pmSearch').val().trim().toLowerCase();
    const head = `<thead><tr><th>Variety</th>${M.lengths.map(l => `<th class="text-end">${esc(l.name)} cm</th>`).join('')}</tr></thead>`;
    let body = '', cat = null;
    M.varieties.filter(v => !q || [v.name, v.colour, v.category].join(' ').toLowerCase().includes(q)).forEach(v => {
      if ((v.category || '') !== cat) { cat = v.category || ''; body += `<tr class="cat"><td colspan="${M.lengths.length + 1}">${esc(cat || 'Other')}</td></tr>`; }
      body += `<tr><td><div class="d-flex align-items-center">${App.vimg(v.image, 28)}<div><strong>${esc(v.name)}</strong>${v.colour ? `<div class="small text-secondary">${esc(v.colour)}</div>` : ''}</div></div></td>`;
      M.lengths.forEach(l => {
        const k = key(v.id, l.id), p = M.prices[k], g = M.general[k], buy = (M.buy[k] || []).join(', ');
        const val = changed.has(k) ? changed.get(k) : (p ? P(p.price) : '');
        const otherCur = p && +p.currency_id !== +$cur.val() ? `<span class="badge text-bg-light">${esc(p.currency)}</span>` : '';
        const hint = M.customer && g ? `general ${esc(g.currency)} ${P(g.price)}` : '';
        const title = [buy ? 'Farm buying: ' + buy : '', M.customer && g ? 'General: ' + g.currency + ' ' + P(g.price) : ''].filter(Boolean).join(' · ');
        body += `<td title="${esc(title)}">${editable
          ? `<input type="number" min="0" step="0.0001" class="form-control form-control-sm pm-in tabular ${changed.has(k) ? 'changed' : ''}" data-k="${k}" data-v="${v.id}" data-l="${l.id}" value="${esc(val)}" placeholder="${M.customer && g ? esc(P(g.price)) : ''}">`
          : `<div class="text-end tabular">${esc(val)}</div>`}<div class="pm-gen">${otherCur}${hint}</div></td>`;
      });
      body += '</tr>';
    });
    $('#pmTable').html(head + `<tbody>${body || `<tr><td colspan="${M.lengths.length + 1}" class="text-center text-secondary p-4">No varieties match.</td></tr>`}</tbody>`);
  }

  $('#pmTable').on('input', '.pm-in', function () {
    const k = $(this).data('k'); const p = M.prices[k]; const orig = p ? P(p.price) : '';
    if (this.value === orig) changed.delete(k); else changed.set(k, this.value);
    $(this).toggleClass('changed', changed.has(k));
    $('#pmSave').prop('disabled', !changed.size).html(`<i class="bi bi-check2 me-1"></i>Save ${changed.size ? changed.size + ' change(s)' : 'changes'}`);
  });
  $('#pmSearch').on('input', App.debounce(draw, 200));
  let reverting = false;
  $c.on('change', async () => {
    if (reverting) return;
    const prev = M ? (M.customer ? M.customer : null) : undefined;
    if (!(await load()) && prev !== undefined) {
      // kept the unsaved changes: put the previous list back in the picker without reloading
      reverting = true;
      if (prev) await setSelect($c, 'customers', prev.id, prev.name); else $c.val('0').trigger('change');
      reverting = false;
    }
  });
  $cur.on('change', () => M && draw());
  $('#pmSave').on('click', async function () {
    const cells = [...changed.entries()].map(([k, price]) => { const [v, l] = k.split('_'); return { variety_id: v, length_id: l, price }; });
    busy(this, true, 'Saving…');
    try { await api('pricing.matrix_save', { customer_id: $c.val() || 0, currency_id: $cur.val(), cells }); changed.clear(); await load(); }
    catch (e) { } finally { busy(this, false); $('#pmSave').prop('disabled', !changed.size); }
  });
  $('#pmCopy').on('click', () => {
    modalForm({ title: 'Copy prices into ' + M.customer.name, icon: 'bi-copy', size: 'md', submitText: 'Copy prices',
      fields: [{ name: 'from_customer_id', label: 'Copy from customer (leave empty for the general list)', type: 'select', source: 'customers', col: 12 },
               { name: 'overwrite', label: 'Overwrite prices this customer already has', type: 'switch', default: 0, col: 12 }],
      onSubmit: async (d) => { await api('pricing.matrix_copy', { customer_id: M.customer.id, from_customer_id: d.from_customer_id || 0, overwrite: d.overwrite ? 1 : 0 }); changed.clear(); await load(); } });
  });
  window.addEventListener('beforeunload', (e) => { if (changed.size) { e.preventDefault(); e.returnValue = ''; } });
  // ?customer=<id> opens that customer's list
  const qs = new URLSearchParams(location.search).get('customer');
  if (qs) setSelect($c, 'customers', qs).then(() => {}); else { $c.append(new Option('General price list (all customers)', '0', true, true)).trigger('change'); }
})();
<?php $pageInline = ob_get_clean(); ?>
