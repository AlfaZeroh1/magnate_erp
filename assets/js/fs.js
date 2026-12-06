/* Freight Space helpers shared by the rate finder and the quotation page. */
(function () {
  const { esc, fmt, num } = App;
  // set by the page: window.FS_CFG = { divisor, boxTypes, margin, currencyId }
  const CFG = () => window.FS_CFG || {};
  const divisor = () => +CFG().divisor || 6000;
  const FS = {};

  /** Same rule as the server: max(actual, volumetric) rounded up to the next 0.5 kg. */
  FS.weights = (pieces) => {
    let n = 0, actual = 0, vol = 0;
    pieces.forEach(p => { const q = Math.max(0, Math.round(num(p.pieces))); n += q; actual += q * num(p.weight_kg); vol += q * num(p.length_cm) * num(p.width_cm) * num(p.height_cm) / divisor(); });
    actual = Math.round(actual * 100) / 100; vol = Math.round(vol * 100) / 100;
    return { pieces: n, actual_kg: actual, volumetric_kg: vol, chargeable_kg: Math.ceil(Math.max(actual, vol) * 2) / 2, basis: vol > actual ? 'volumetric' : 'actual' };
  };

  /** Editable pieces grid: description, pieces, L, W, H (cm), weight per piece (kg). */
  FS.piecesEditor = function ($root, pieces, onChange) {
    const presets = CFG().boxTypes || [];
    $root.off();
    $root.html(`
      <div class="table-responsive"><table class="table table-sm align-middle mb-2">
        <thead><tr><th>Description</th><th class="num">Pieces</th><th class="num">L cm</th><th class="num">W cm</th><th class="num">H cm</th><th class="num">kg / piece</th><th class="num">Vol. kg</th><th></th></tr></thead>
        <tbody></tbody></table></div>
      <div class="d-flex flex-wrap gap-2 align-items-center">
        <button type="button" class="btn btn-sm btn-light" data-fs-add><i class="bi bi-plus-lg me-1"></i>Add pieces</button>
        ${presets.length ? `<select class="form-select form-select-sm w-auto" data-fs-preset><option value="">+ Add a standard box…</option>${presets.map((b, i) => `<option value="${i}">${esc(b.name)} (${fmt.qty(b.length_cm)}×${fmt.qty(b.width_cm)}×${fmt.qty(b.height_cm)})</option>`).join('')}</select>` : ''}
        <div class="small ms-auto" data-fs-sum></div>
      </div>`);
    const $tb = $root.find('tbody');
    const row = (p = {}) => `<tr>
      <td><input class="form-control form-control-sm" data-k="description" value="${esc(p.description || '')}" placeholder="e.g. Cartons"></td>
      ${['pieces', 'length_cm', 'width_cm', 'height_cm', 'weight_kg'].map(k => `<td><input type="number" min="0" step="${k === 'pieces' ? 1 : 'any'}" class="form-control form-control-sm cell-input ms-auto" data-k="${k}" value="${p[k] ?? (k === 'pieces' ? 1 : '')}"></td>`).join('')}
      <td class="num small" data-vol></td><td class="text-end"><button type="button" class="btn btn-sm btn-light btn-icon" data-fs-rm><i class="bi bi-x"></i></button></td></tr>`;
    const read = () => $tb.find('tr').map(function () { const o = {}; $(this).find('[data-k]').each(function () { o[$(this).data('k')] = this.value; }); return o; }).get();
    const refresh = () => {
      const list = read();
      $tb.find('tr').each(function (i) { const p = list[i]; $(this).find('[data-vol]').text(fmt.qty(Math.round(num(p.pieces) * num(p.length_cm) * num(p.width_cm) * num(p.height_cm) / divisor() * 100) / 100)); });
      const w = FS.weights(list);
      $root.find('[data-fs-sum]').html(`${fmt.int(w.pieces)} pcs · actual <strong>${fmt.qty(w.actual_kg)} kg</strong> · volumetric <strong>${fmt.qty(w.volumetric_kg)} kg</strong> · chargeable <strong class="text-primary">${fmt.qty(w.chargeable_kg)} kg</strong> <span class="text-secondary">(${w.basis})</span>`);
      if (onChange) onChange(w, list);
    };
    (pieces && pieces.length ? pieces : [{}]).forEach(p => $tb.append(row(p)));
    $root.on('input', '[data-k]', App.debounce(refresh, 150));
    $root.on('click', '[data-fs-add]', () => { $tb.append(row()); refresh(); });
    $root.on('click', '[data-fs-rm]', function () { $(this).closest('tr').remove(); if (!$tb.find('tr').length) $tb.append(row()); refresh(); });
    $root.on('change', '[data-fs-preset]', function () {
      const b = presets[+this.value]; if (!b) return;
      $tb.append(row({ description: b.name, pieces: 1, length_cm: b.length_cm, width_cm: b.width_cm, height_cm: b.height_cm, weight_kg: b.gross_kg || '' })); this.value = ''; refresh();
    });
    refresh();
    return { read, refresh };
  };

  /** Comparison table of airline options; selectable = checkboxes + recommended radio (quote page). */
  FS.optionsTable = function (r, { selectable = false, chosen = null, recommended = null } = {}) {
    if (!r.options.length) return `<div class="empty"><i class="bi bi-airplane"></i>No airline rates for this destination and commodity yet.${App.can('freight.create') ? ' <a href="index.php?p=fs_rates">Add airline rates</a>.' : ''}</div>`
      + (r.problems && r.problems.length ? `<div class="alert alert-warning small mt-2">${r.problems.map(esc).join('<br>')}</div>` : '');
    const h = (v) => v === null || v === undefined ? '—' : fmt.qty(v) + ' h';
    const rows = r.options.map(o => {
      const rec = recommended ? +o.rate_id === +recommended : o.is_recommended;
      return `<tr class="${rec ? 'table-success' : ''}">
        ${selectable ? `<td><input class="form-check-input" type="checkbox" data-opt="${o.rate_id}" ${chosen === null || chosen.includes(+o.rate_id) ? 'checked' : ''}></td><td><input class="form-check-input" type="radio" name="fsRec" value="${o.rate_id}" ${rec ? 'checked' : ''} title="Recommend this one"></td>` : ''}
        <td><strong>${esc(o.airline)}</strong>${o.airline_code ? ` <span class="text-secondary small">${esc(o.airline_code)}</span>` : ''}
          <div>${rec ? '<span class="pill pill-success">Recommended</span> ' : ''}${o.is_cheapest ? '<span class="pill pill-primary">Cheapest</span> ' : ''}${o.is_fastest ? '<span class="pill pill-info">Fastest</span>' : ''}</div></td>
        <td>${esc(o.routing || '—')}${o.frequency ? `<div class="small text-secondary">${esc(o.frequency)}</div>` : ''}</td>
        <td class="num">${h(o.transit_hours)}${+o.layover_hours ? `<div class="small text-secondary">${fmt.qty(o.layover_hours)} h layover</div>` : ''}</td>
        <td class="num small">${esc(o.rate_currency)} ${fmt.money(o.rate_per_kg, 2)}${+o.surcharge_per_kg ? ` + ${fmt.money(o.surcharge_per_kg, 2)}` : ''} /kg${+o.fixed_charges ? `<br>+ ${fmt.money(o.fixed_charges)} fixed` : ''}${o.min_applied ? '<br><span class="text-warning">minimum charge applies</span>' : ''}</td>
        <td class="num">${esc(o.currency)} ${fmt.money(o.cost)}</td>
        <td class="num"><strong>${esc(o.currency)} ${fmt.money(o.sell)}</strong><div class="small text-secondary">${fmt.money(o.sell_per_kg, 2)} /kg</div></td>
        <td class="small text-secondary">${o.valid_to ? 'until ' + fmt.date(o.valid_to) : ''}</td></tr>`;
    }).join('');
    return `<div class="table-responsive"><table class="table table-sm align-middle">
      <thead><tr>${selectable ? '<th title="Include on the quote">Quote</th><th title="Recommended">Rec.</th>' : ''}<th>Airline</th><th>Routing</th><th class="num">Transit</th><th class="num">Airline rate</th><th class="num">Our cost</th><th class="num">Price to client (+${fmt.qty(r.margin_pct)}%)</th><th>Valid</th></tr></thead>
      <tbody>${rows}</tbody></table></div>
      ${r.recommendation ? `<div class="alert alert-success small mb-0"><i class="bi bi-lightbulb me-1"></i><strong>Recommendation:</strong> ${esc(r.recommendation)}</div>` : ''}
      ${r.problems && r.problems.length ? `<div class="alert alert-warning small mt-2">${r.problems.map(esc).join('<br>')}</div>` : ''}`;
  };

  App.FS = FS;
})();
