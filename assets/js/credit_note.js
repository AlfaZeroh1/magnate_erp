/* Credit note form: credit part or all of an invoice, optionally charging the stems back to the farm. */
(function () {
  const { get, api, esc, fmt, num, busy, toast } = App;

  App.creditNoteModal = async function (invoiceId, onDone) {
    const P = await get('credits.prepare', { invoice_id: invoiceId });
    const inv = P.invoice;
    const lines = P.lines;
    const rows = lines.map((l, i) => `<tr data-i="${i}" data-id="${l.id}">
        <td>${App.vimg(l.variety_image, 24)}<strong>${esc(l.description)}</strong> <span class="small text-secondary">${esc([l.length_label ? l.length_label + ' cm' : '', l.farm_label].filter(Boolean).join(' · '))}</span>${+l.is_sample ? ' <span class="pill pill-info">Sample</span>' : ''}</td>
        <td class="num">${fmt.qty(l.quantity)} <span class="small text-secondary">${esc(l.unit)}</span>${+l.credited ? `<div class="small text-secondary">${fmt.qty(l.credited)} credited before</div>` : ''}</td>
        <td class="num"><input type="number" min="0" max="${l.available}" step="any" class="form-control form-control-sm cell-input ms-auto cn-q" ${l.available > 0 ? '' : 'disabled'} placeholder="0"><div class="invalid-feedback" data-err="q_${l.id}"></div></td>
        <td class="num"><input type="number" min="0" step="0.0001" class="form-control form-control-sm cell-input ms-auto cn-p" value="${l.unit_price}"></td>
        <td class="num cn-amt"></td>
        <td>${l.farm_id && l.farm_price !== null
          ? `<div class="form-check small mb-0"><input class="form-check-input cn-farm" type="checkbox" id="cnf${i}"><label class="form-check-label" for="cnf${i}">Charge ${esc(l.farm_label)}</label></div>
             <div class="input-group input-group-sm mt-1 cn-farm-box d-none" style="min-width:170px"><span class="input-group-text">${esc(l.farm_currency || '')}</span><input type="number" min="0" step="0.0001" class="form-control cn-fp" value="${l.farm_price}" title="Farm price per stem"></div>`
          : '<span class="small text-secondary">—</span>'}</td></tr>`).join('');
    const html = `
      <div class="modal fade" tabindex="-1" data-bs-backdrop="static"><div class="modal-dialog modal-xl modal-dialog-scrollable modal-fullscreen-md-down"><form class="modal-content" novalidate>
        <div class="modal-header"><h5 class="modal-title"><i class="bi bi-receipt-cutoff text-primary"></i>Credit note on ${esc(inv.invoice_no)} · ${esc(inv.bill_to)}</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
        <div class="modal-body">
          <div class="row g-3 mb-2">
            <div class="col-md-3"><label class="form-label">Date</label><input type="date" class="form-control" name="credit_date" value="${App.today()}"><div class="invalid-feedback" data-err="credit_date"></div></div>
            <div class="col-md-6"><label class="form-label">Reason <span class="req">*</span></label><input class="form-control" name="reason" list="cnWhy" placeholder="e.g. 3 boxes arrived spoiled"><datalist id="cnWhy"><option value="Flowers arrived spoiled"><option value="Quality rejected by customer"><option value="Short delivered"><option value="Order cancelled"><option value="Price adjustment"></datalist><div class="invalid-feedback" data-err="reason"></div></div>
            <div class="col-md-3"><label class="form-label">Number</label><input class="form-control-plaintext fw-semibold" readonly value="Next: ${esc(P.next_no)}"></div>
          </div>
          <div class="small text-secondary mb-2">Invoice total ${esc(inv.currency)} ${fmt.money(inv.total)}${inv.credited_total ? ` · already credited ${fmt.money(inv.credited_total)}` : ''}. Tick <strong>Charge farm</strong> where the farm is responsible — those stems are deducted from what you owe the farm.</div>
          <div class="d-flex gap-2 mb-2"><button type="button" class="btn btn-sm btn-light" id="cnAll"><i class="bi bi-check2-all me-1"></i>Credit the whole invoice</button><button type="button" class="btn btn-sm btn-light" id="cnNone">Clear</button></div>
          <div class="table-responsive"><table class="table table-sm align-middle" id="cnTable">
            <thead><tr><th>Line</th><th class="num">Invoiced</th><th class="num">Credit qty</th><th class="num">Price</th><th class="num">Amount (${esc(inv.currency)})</th><th>Farm</th></tr></thead>
            <tbody>${rows}</tbody>
          </table></div>
          <h6 class="fw-bold mt-2">Other amount <span class="small fw-normal text-secondary">(e.g. an agreed discount not tied to a line)</span></h6>
          <div class="row g-2"><div class="col-md-8"><input class="form-control form-control-sm" id="cnXd" placeholder="Description"></div><div class="col-md-4"><input type="number" min="0" step="0.01" class="form-control form-control-sm" id="cnXa" placeholder="Amount"></div></div>
          <div class="mt-2"><label class="form-label">Notes</label><textarea class="form-control" name="notes" rows="2"></textarea></div>
          <div class="invalid-feedback d-block" data-err="lines"></div>
          <div class="mt-3 p-2 rounded fw-semibold" style="background:var(--mg-muted-bg)" id="cnTotal"></div>
        </div>
        <div class="modal-footer"><button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancel</button><button class="btn btn-primary px-4" type="submit"><i class="bi bi-check2 me-1"></i>Create credit note</button></div>
      </form></div></div>`;
    const $m = $(html).appendTo('body'); const modal = new bootstrap.Modal($m[0]); const $f = $m.find('form');
    const recalc = () => {
      let t = 0, farm = {};
      $m.find('#cnTable tbody tr').each(function () {
        const l = lines[+$(this).data('i')]; const q = num($(this).find('.cn-q').val()); const a = q * num($(this).find('.cn-p').val());
        t += a; $(this).find('.cn-amt').text(q ? fmt.money(a) : '');
        if (q && $(this).find('.cn-farm').is(':checked')) farm[l.farm_currency] = (farm[l.farm_currency] || 0) + q * num($(this).find('.cn-fp').val());
      });
      t += num($m.find('#cnXa').val());
      const fb = Object.entries(farm).map(([c, v]) => `${esc(c)} ${fmt.money(v)}`).join(', ');
      $m.find('#cnTotal').html(`Credit to customer: ${esc(inv.currency)} ${fmt.money(t)}${fb ? ` · charged back to farms: ${fb}` : ''}`);
    };
    $m.on('input change', 'input', recalc);
    $m.on('change', '.cn-farm', function () { $(this).closest('td').find('.cn-farm-box').toggleClass('d-none', !this.checked); });
    $m.find('#cnAll').on('click', () => { $m.find('#cnTable tbody tr').each(function () { const l = lines[+$(this).data('i')]; if (l.available > 0) $(this).find('.cn-q').val(l.available); }); recalc(); });
    $m.find('#cnNone').on('click', () => { $m.find('.cn-q').val(''); recalc(); });
    recalc();
    $f.on('submit', async (e) => {
      e.preventDefault(); $f.find('.is-invalid').removeClass('is-invalid'); $f.find('[data-err]').text('');
      const payload = {
        invoice_id: inv.id, credit_date: $f.find('[name=credit_date]').val(), reason: $f.find('[name=reason]').val(), notes: $f.find('[name=notes]').val(),
        lines: $m.find('#cnTable tbody tr').map(function () {
          const $r = $(this); return { invoice_line_id: $r.data('id'), quantity: $r.find('.cn-q').val(), unit_price: $r.find('.cn-p').val(), charge_farm: $r.find('.cn-farm').is(':checked') ? 1 : 0, farm_unit_price: $r.find('.cn-fp').val() };
        }).get().filter(r => num(r.quantity) > 0),
        extra: [{ description: $m.find('#cnXd').val(), amount: $m.find('#cnXa').val() }]
      };
      const $btn = $f.find('[type=submit]'); busy($btn, true, 'Saving…');
      try { const r = await api('credits.save', payload); modal.hide(); window.open('print.php?doc=credit_note&id=' + r.id, '_blank'); if (onDone) onDone(r); }
      catch (err) { if (err.errors) Object.entries(err.errors).forEach(([k, v]) => { $f.find(`[name="${k}"]`).addClass('is-invalid'); $f.find(`[data-err="${k}"]`).text(v).prev('input').addClass('is-invalid'); }); }
      finally { busy($btn, false); }
    });
    $m.on('hidden.bs.modal', () => $m.remove());
    modal.show();
  };
})();
