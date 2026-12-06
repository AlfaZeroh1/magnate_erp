<?php $pageScripts = ['resource.js']; $tabs = ['fs_airlines', 'fs_destinations', 'fs_commodities']; ?>
<div class="page-head">
  <div class="title"><div class="ico"><i class="bi bi-sliders"></i></div>
    <div><h2>Airlines &amp; Routes</h2><div class="sub">Freight Space set-up: the airlines you book with, the destinations they fly to and the commodities you ship (flowers, meat, fruit &amp; veg, dry cargo, human remains …).</div></div></div>
</div>
<ul class="nav nav-tabs-modern mb-3" id="fsTabs">
  <?php foreach ($tabs as $i => $t): $d = App\Core\Resources::get($t); ?>
    <li class="nav-item"><a class="nav-link <?= $i === 0 ? 'active' : '' ?>" href="#" data-res="<?= e($t) ?>"><i class="bi <?= e($d['icon']) ?> me-1"></i><?= e($d['title']) ?></a></li>
  <?php endforeach; ?>
</ul>
<div id="fsBody"></div>
<?php ob_start(); ?>
(function () {
  const $b = $('#fsBody');
  const show = (name) => { $b.off(); App.mountResource($b, name, { compact: true }); };
  $('#fsTabs').on('click', '[data-res]', function (e) { e.preventDefault(); $('#fsTabs .nav-link').removeClass('active'); $(this).addClass('active'); show($(this).data('res')); });
  show('fs_airlines');
})();
<?php $pageInline = ob_get_clean(); ?>
