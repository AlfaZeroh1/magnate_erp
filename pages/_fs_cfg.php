<?php
/** Settings the Freight Space pages need in the browser (window.FS_CFG). */
use App\Core\DB;
$fsCfg = [
    'divisor' => (float)(setting('volumetric_divisor') ?: 6000),
    'margin' => (float)(setting('fs_margin_pct') ?: 12),
    'origin' => (string)(setting('fs_origin') ?: 'NBO'),
    'currencyId' => (int)(DB::val("SELECT id FROM currencies WHERE code = 'USD' AND is_active = 1") ?: App\Core\Fx::baseId()),
    'boxTypes' => DB::all('SELECT name, length_cm, width_cm, height_cm, gross_kg FROM box_types WHERE is_active = 1 AND length_cm IS NOT NULL ORDER BY name'),
];
?><script>window.FS_CFG = <?= json_encode($fsCfg, JSON_HEX_TAG | JSON_HEX_AMP | JSON_HEX_APOS | JSON_HEX_QUOT) ?>;</script>
