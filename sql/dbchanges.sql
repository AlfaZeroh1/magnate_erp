-- ============================================================================
--  Magnate ERP — database changes
--  Safe to run on the live database whether or not the 2026-11-10 changes were applied before:
--  every step checks first, so running it twice does no harm.
--
--      mysqldump -u <user> -p magnate > magnate-before-dbchanges.sql      (back up first)
--      mysql -u <user> -p magnate < sql/dbchanges.sql                     (or: SOURCE sql/dbchanges.sql;)
--
--  PART A (2026-11-10)  variety photos, bank/branch codes, packing list arrival + net weight,
--                       Commercial Invoice columns, company details, Equity bank account
--  PART B (2026-12-06)  meeting changes:
--      B1 customer price lists (each customer's own selling price per variety + length)
--      B2 order lines by stems OR boxes (mixed in one order)
--      B3 sample boxes (contents at zero price)
--      B4 box types: gross weight + volumetric weight (L x W x H / 6000)
--      B5 credit notes against invoices (customer + farm side)
--      B6 Freight Space module (fs_* tables: airlines, destinations, commodities, rates,
--         clients, quotations, shipments/invoices, receipts, airline payments)
-- ============================================================================
SET NAMES utf8mb4;

DROP PROCEDURE IF EXISTS mg_add_col;
DROP PROCEDURE IF EXISTS mg_add_fk;
DELIMITER //
CREATE PROCEDURE mg_add_col(IN t VARCHAR(64), IN c VARCHAR(64), IN def TEXT)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = t AND COLUMN_NAME = c) THEN
    SET @mg_sql = CONCAT('ALTER TABLE `', t, '` ADD COLUMN `', c, '` ', def);
    PREPARE mg_st FROM @mg_sql; EXECUTE mg_st; DEALLOCATE PREPARE mg_st;
  END IF;
END //
CREATE PROCEDURE mg_add_fk(IN t VARCHAR(64), IN k VARCHAR(64), IN def TEXT)
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.TABLE_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = t AND CONSTRAINT_NAME = k) THEN
    SET @mg_sql = CONCAT('ALTER TABLE `', t, '` ADD CONSTRAINT `', k, '` ', def);
    PREPARE mg_st FROM @mg_sql; EXECUTE mg_st; DEALLOCATE PREPARE mg_st;
  END IF;
END //
DELIMITER ;

-- ============================================================================
--  PART A  (2026-11-10)
-- ============================================================================
CALL mg_add_col('varieties', 'image', 'VARCHAR(190) NULL AFTER colour');
CALL mg_add_col('bank_accounts', 'bank_code', 'VARCHAR(20) NULL AFTER swift_code');
CALL mg_add_col('bank_accounts', 'branch_code', 'VARCHAR(20) NULL AFTER bank_code');
CALL mg_add_col('packing_lists', 'airline', 'VARCHAR(60) NULL AFTER awb_no');
CALL mg_add_col('packing_lists', 'net_weight_kg', 'DECIMAL(10,2) NULL AFTER volume_weight_kg');
CALL mg_add_col('packing_lists', 'arrival_date', 'DATE NULL AFTER net_weight_kg');
CALL mg_add_col('packing_lists', 'arrival_note', 'VARCHAR(150) NULL AFTER arrival_date');
CALL mg_add_col('invoices', 'net_weight_kg', 'DECIMAL(10,2) NULL AFTER boxes');
CALL mg_add_col('invoice_lines', 'colour', 'VARCHAR(60) NULL AFTER order_by_label');
CALL mg_add_col('invoice_lines', 'category_label', 'VARCHAR(150) NULL AFTER colour');
CALL mg_add_col('invoice_lines', 'farm_id', 'INT UNSIGNED NULL AFTER category_label');
CALL mg_add_col('invoice_lines', 'farm_label', 'VARCHAR(150) NULL AFTER farm_id');

UPDATE invoice_lines il
  JOIN varieties v ON v.id = il.variety_id
  LEFT JOIN product_categories pc ON pc.id = v.category_id
   SET il.colour = COALESCE(il.colour, v.colour),
       il.category_label = COALESCE(il.category_label, pc.name);

-- company details as printed on the company's own documents (only replaces the installer's sample values)
INSERT IGNORE INTO settings (`key`, `value`) VALUES ('kg_per_box', '15'), ('company_email2', 'sales@magnateflowers.com');
UPDATE settings SET `value` = 'P.O. Box 190-00515, Nairobi, Kenya' WHERE `key` = 'company_address' AND `value` = 'P.O. Box 27742-00506, Nairobi, Kenya';
UPDATE settings SET `value` = 'magnateflowers@gmail.com'           WHERE `key` = 'company_email'   AND `value` = 'info@magnateflowers.co.ke';
UPDATE settings SET `value` = '+254 722 777 051'                   WHERE `key` = 'company_phone'   AND `value` IN ('', '+254 712 345 678');
UPDATE settings SET `value` = 'www.magnateflowers.com'             WHERE `key` = 'company_website' AND `value` IN ('', 'www.magnateflowers.co.ke');
UPDATE settings SET `value` = ''                                   WHERE `key` = 'company_pin'     AND `value` = 'P051234567V';

INSERT INTO bank_accounts (bank_name, branch, account_name, account_number, swift_code, bank_code, branch_code, show_on_invoice, is_active, sort_order)
SELECT 'Equity Bank Ltd', 'JKIA', 'Magnate Flowers Ltd', '0550296514728', 'EQBLKENA', '068', '148', 1, 1, 0
  FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM bank_accounts WHERE account_number = '0550296514728');
UPDATE bank_accounts SET show_on_invoice = 0, is_active = 0 WHERE account_number IN ('1234567890', '2345678901', '3456789012');

-- ============================================================================
--  PART B  (2026-12-06)
-- ============================================================================
-- ---------------------------------------------------------------------
--  CUSTOMER PRICE LISTS  (each customer has its own selling price per variety + length)
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS customer_prices (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  customer_id INT UNSIGNED NOT NULL,
  variety_id  INT UNSIGNED NOT NULL,
  length_id   INT UNSIGNED NOT NULL,
  price       DECIMAL(12,4) NOT NULL,
  currency_id INT UNSIGNED NOT NULL,
  updated_by  INT UNSIGNED NULL,
  updated_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_cprice (customer_id, variety_id, length_id),
  KEY idx_cprice_vl (variety_id, length_id),
  CONSTRAINT fk_cprice_cust FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE,
  CONSTRAINT fk_cprice_var  FOREIGN KEY (variety_id) REFERENCES varieties(id) ON DELETE CASCADE,
  CONSTRAINT fk_cprice_len  FOREIGN KEY (length_id) REFERENCES lengths(id),
  CONSTRAINT fk_cprice_cur  FOREIGN KEY (currency_id) REFERENCES currencies(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- A sample box sourced from one farm; its contents are order lines (sample_box_id) at zero price.
CREATE TABLE IF NOT EXISTS sample_boxes (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  order_id    INT UNSIGNED NOT NULL,
  farm_id     INT UNSIGNED NOT NULL,
  label       VARCHAR(120) NOT NULL,
  boxes       DECIMAL(10,2) NOT NULL DEFAULT 1,
  order_by_id INT UNSIGNED NULL,
  remarks     VARCHAR(255) NULL,
  created_by  INT UNSIGNED NULL,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_sb_order (order_id),
  CONSTRAINT fk_sb_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_sb_farm  FOREIGN KEY (farm_id) REFERENCES farms(id),
  CONSTRAINT fk_sb_by    FOREIGN KEY (order_by_id) REFERENCES order_by(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
--  CREDIT NOTES  (raised against an invoice: spoiled / rejected / cancelled flowers, in part or in full)
--  The customer side reduces what the customer owes; the farm side (optional per line) reduces what we owe the farm.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS credit_notes (
  id             INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  credit_note_no VARCHAR(20)  NOT NULL UNIQUE,
  invoice_id     INT UNSIGNED NOT NULL,
  order_id       INT UNSIGNED NULL,
  customer_id    INT UNSIGNED NOT NULL,             -- the invoice's bill-to customer (statement owner)
  credit_date    DATE         NOT NULL,
  reason         VARCHAR(255) NOT NULL,
  currency_id    INT UNSIGNED NOT NULL,             -- always the invoice currency
  exchange_rate  DECIMAL(16,6) NOT NULL DEFAULT 1,
  total          DECIMAL(14,2) NOT NULL DEFAULT 0,
  base_total     DECIMAL(14,2) NOT NULL DEFAULT 0,
  farm_base_total DECIMAL(14,2) NOT NULL DEFAULT 0,  -- farm charge-backs, base currency
  status         ENUM('open','void') NOT NULL DEFAULT 'open',
  notes          TEXT NULL,
  created_by     INT UNSIGNED NULL,
  created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_cn_cust (customer_id, credit_date),
  KEY idx_cn_inv (invoice_id),
  CONSTRAINT fk_cn_inv   FOREIGN KEY (invoice_id) REFERENCES invoices(id),
  CONSTRAINT fk_cn_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE SET NULL,
  CONSTRAINT fk_cn_cust  FOREIGN KEY (customer_id) REFERENCES customers(id),
  CONSTRAINT fk_cn_cur   FOREIGN KEY (currency_id) REFERENCES currencies(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS credit_note_lines (
  id               INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  credit_note_id   INT UNSIGNED NOT NULL,
  invoice_line_id  INT UNSIGNED NULL,               -- NULL = a free amount (e.g. agreed discount)
  description      VARCHAR(255) NOT NULL,
  length_label     VARCHAR(30)  NULL,
  quantity         DECIMAL(12,2) NOT NULL DEFAULT 0, -- stems credited
  unit             VARCHAR(20)  NOT NULL DEFAULT 'stems',
  unit_price       DECIMAL(12,4) NOT NULL DEFAULT 0,
  amount           DECIMAL(14,2) NOT NULL DEFAULT 0,
  farm_id          INT UNSIGNED NULL,               -- farm charged back for these stems (optional)
  farm_quantity    DECIMAL(12,2) NULL,
  farm_unit_price  DECIMAL(12,4) NULL,
  farm_currency_id INT UNSIGNED NULL,
  farm_exchange_rate DECIMAL(16,6) NULL,
  farm_amount      DECIMAL(14,2) NULL,
  KEY idx_cnl_cn (credit_note_id),
  KEY idx_cnl_farm (farm_id),
  CONSTRAINT fk_cnl_cn   FOREIGN KEY (credit_note_id) REFERENCES credit_notes(id) ON DELETE CASCADE,
  CONSTRAINT fk_cnl_il   FOREIGN KEY (invoice_line_id) REFERENCES invoice_lines(id) ON DELETE SET NULL,
  CONSTRAINT fk_cnl_farm FOREIGN KEY (farm_id) REFERENCES farms(id),
  CONSTRAINT fk_cnl_fcur FOREIGN KEY (farm_currency_id) REFERENCES currencies(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
--  FREIGHT SPACE MODULE  (fs_*)  — a business of its own: any commodity, any airline, its own clients and books.
--  airline rates per destination & commodity -> quotation (chargeable weight + margin, FOB / CIF) -> shipment & invoice
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS fs_airlines (
  id             INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name           VARCHAR(120) NOT NULL UNIQUE,
  code           VARCHAR(3)   NULL,                -- IATA code, e.g. KQ, EK, QR
  contact_person VARCHAR(120) NULL,
  email          VARCHAR(190) NULL,
  phone          VARCHAR(40)  NULL,
  currency_id    INT UNSIGNED NULL,
  notes          TEXT NULL,
  is_active      TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT fk_fsa_cur FOREIGN KEY (currency_id) REFERENCES currencies(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS fs_destinations (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name         VARCHAR(120) NOT NULL UNIQUE,       -- city, e.g. Riyadh
  airport_code VARCHAR(3)   NULL,                  -- e.g. RUH
  country      VARCHAR(120) NULL,
  is_active    TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS fs_commodities (
  id             INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name           VARCHAR(120) NOT NULL UNIQUE,     -- Flowers, Meat, Fruits & vegetables, Dry cargo, Human remains ...
  handling_notes VARCHAR(255) NULL,
  is_active      TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS fs_clients (
  id             INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name           VARCHAR(150) NOT NULL UNIQUE,
  contact_person VARCHAR(120) NULL,
  email          VARCHAR(190) NULL,
  phone          VARCHAR(40)  NULL,
  country        VARCHAR(120) NULL,
  address        VARCHAR(255) NULL,
  currency_id    INT UNSIGNED NOT NULL,
  credit_days    INT NOT NULL DEFAULT 0,
  notes          TEXT NULL,
  is_active      TINYINT(1) NOT NULL DEFAULT 1,
  CONSTRAINT fk_fsc_cur FOREIGN KEY (currency_id) REFERENCES currencies(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- What each airline charges per kg to a destination for a commodity, with how long it takes.
CREATE TABLE IF NOT EXISTS fs_rates (
  id               INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  airline_id       INT UNSIGNED NOT NULL,
  destination_id   INT UNSIGNED NOT NULL,
  commodity_id     INT UNSIGNED NOT NULL,
  origin           VARCHAR(3)   NOT NULL DEFAULT 'NBO',
  currency_id      INT UNSIGNED NOT NULL,
  rate_per_kg      DECIMAL(12,4) NOT NULL,
  surcharge_per_kg DECIMAL(12,4) NOT NULL DEFAULT 0,   -- fuel, security ...
  fixed_charges    DECIMAL(12,2) NOT NULL DEFAULT 0,   -- AWB fee, handling, per shipment
  min_charge       DECIMAL(12,2) NOT NULL DEFAULT 0,
  routing          VARCHAR(120) NULL,                  -- "Direct" or "via DXB"
  transit_hours    DECIMAL(6,1) NULL,                  -- door-to-door flying + connection time
  layover_hours    DECIMAL(6,1) NOT NULL DEFAULT 0,
  frequency        VARCHAR(80)  NULL,                  -- "Daily", "Mon / Wed / Fri"
  valid_from       DATE NULL,
  valid_to         DATE NULL,
  notes            VARCHAR(255) NULL,
  is_active        TINYINT(1) NOT NULL DEFAULT 1,
  updated_by       INT UNSIGNED NULL,
  updated_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  KEY idx_fsr_lookup (destination_id, commodity_id, is_active),
  CONSTRAINT fk_fsr_air  FOREIGN KEY (airline_id) REFERENCES fs_airlines(id) ON DELETE CASCADE,
  CONSTRAINT fk_fsr_dest FOREIGN KEY (destination_id) REFERENCES fs_destinations(id) ON DELETE CASCADE,
  CONSTRAINT fk_fsr_com  FOREIGN KEY (commodity_id) REFERENCES fs_commodities(id) ON DELETE CASCADE,
  CONSTRAINT fk_fsr_cur  FOREIGN KEY (currency_id) REFERENCES currencies(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS fs_quotes (
  id              INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  quote_no        VARCHAR(20)  NOT NULL UNIQUE,
  client_id       INT UNSIGNED NOT NULL,
  quote_date      DATE         NOT NULL,
  valid_until     DATE         NULL,
  origin          VARCHAR(3)   NOT NULL DEFAULT 'NBO',
  destination_id  INT UNSIGNED NOT NULL,
  commodity_id    INT UNSIGNED NOT NULL,
  basis           ENUM('freight','FOB','CIF') NOT NULL DEFAULT 'freight',
  goods_description VARCHAR(255) NULL,
  goods_value     DECIMAL(14,2) NULL,               -- FOB value of the goods (for a CIF price)
  insurance       DECIMAL(14,2) NULL,
  pieces          INT UNSIGNED NOT NULL DEFAULT 0,
  actual_kg       DECIMAL(10,2) NOT NULL DEFAULT 0,
  volumetric_kg   DECIMAL(10,2) NOT NULL DEFAULT 0,
  chargeable_kg   DECIMAL(10,2) NOT NULL DEFAULT 0, -- max(actual, volumetric)
  margin_pct      DECIMAL(5,2)  NOT NULL DEFAULT 12,
  currency_id     INT UNSIGNED NOT NULL,
  exchange_rate   DECIMAL(16,6) NOT NULL DEFAULT 1,
  recommendation  VARCHAR(255) NULL,
  status          ENUM('draft','sent','accepted','declined','expired') NOT NULL DEFAULT 'draft',
  notes           TEXT NULL,
  shipment_id     INT UNSIGNED NULL,
  created_by      INT UNSIGNED NULL,
  created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_fsq_client (client_id, quote_date),
  CONSTRAINT fk_fsq_client FOREIGN KEY (client_id) REFERENCES fs_clients(id),
  CONSTRAINT fk_fsq_dest   FOREIGN KEY (destination_id) REFERENCES fs_destinations(id),
  CONSTRAINT fk_fsq_com    FOREIGN KEY (commodity_id) REFERENCES fs_commodities(id),
  CONSTRAINT fk_fsq_cur    FOREIGN KEY (currency_id) REFERENCES currencies(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- The pieces being shipped: dimensions drive the volumetric weight (L x W x H / 6000 per piece).
CREATE TABLE IF NOT EXISTS fs_quote_pieces (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  quote_id    INT UNSIGNED NOT NULL,
  description VARCHAR(150) NULL,
  pieces      INT UNSIGNED NOT NULL DEFAULT 1,
  length_cm   DECIMAL(7,1) NOT NULL DEFAULT 0,
  width_cm    DECIMAL(7,1) NOT NULL DEFAULT 0,
  height_cm   DECIMAL(7,1) NOT NULL DEFAULT 0,
  weight_kg   DECIMAL(10,2) NOT NULL DEFAULT 0,      -- actual weight of ONE piece
  KEY idx_fsqp_q (quote_id),
  CONSTRAINT fk_fsqp_q FOREIGN KEY (quote_id) REFERENCES fs_quotes(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- The airline options compared on a quote (rates are copied so the quote never changes when rates do).
CREATE TABLE IF NOT EXISTS fs_quote_options (
  id               INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  quote_id         INT UNSIGNED NOT NULL,
  rate_id          INT UNSIGNED NULL,
  airline_id       INT UNSIGNED NOT NULL,
  routing          VARCHAR(120) NULL,
  transit_hours    DECIMAL(6,1) NULL,
  layover_hours    DECIMAL(6,1) NOT NULL DEFAULT 0,
  frequency        VARCHAR(80)  NULL,
  rate_currency_id INT UNSIGNED NOT NULL,
  rate_per_kg      DECIMAL(12,4) NOT NULL,
  surcharge_per_kg DECIMAL(12,4) NOT NULL DEFAULT 0,
  fixed_charges    DECIMAL(12,2) NOT NULL DEFAULT 0,
  min_charge       DECIMAL(12,2) NOT NULL DEFAULT 0,
  cost             DECIMAL(14,2) NOT NULL DEFAULT 0,   -- in the quote currency
  sell             DECIMAL(14,2) NOT NULL DEFAULT 0,   -- cost + margin, quote currency
  is_recommended   TINYINT(1) NOT NULL DEFAULT 0,
  sort_order       INT NOT NULL DEFAULT 0,
  KEY idx_fsqo_q (quote_id),
  CONSTRAINT fk_fsqo_q    FOREIGN KEY (quote_id) REFERENCES fs_quotes(id) ON DELETE CASCADE,
  CONSTRAINT fk_fsqo_rate FOREIGN KEY (rate_id) REFERENCES fs_rates(id) ON DELETE SET NULL,
  CONSTRAINT fk_fsqo_air  FOREIGN KEY (airline_id) REFERENCES fs_airlines(id),
  CONSTRAINT fk_fsqo_cur  FOREIGN KEY (rate_currency_id) REFERENCES currencies(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- A booked shipment is also the client's freight invoice (own number series FI..).
CREATE TABLE IF NOT EXISTS fs_shipments (
  id                 INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  invoice_no         VARCHAR(20)  NOT NULL UNIQUE,
  invoice_date       DATE         NOT NULL,
  due_date           DATE         NULL,
  quote_id           INT UNSIGNED NULL,
  client_id          INT UNSIGNED NOT NULL,
  airline_id         INT UNSIGNED NOT NULL,
  destination_id     INT UNSIGNED NOT NULL,
  commodity_id       INT UNSIGNED NOT NULL,
  origin             VARCHAR(3)   NOT NULL DEFAULT 'NBO',
  goods_description  VARCHAR(255) NULL,
  awb_no             VARCHAR(60)  NULL,
  flight_no          VARCHAR(30)  NULL,
  departure_date     DATE         NULL,
  pieces             INT UNSIGNED NOT NULL DEFAULT 0,
  actual_kg          DECIMAL(10,2) NOT NULL DEFAULT 0,
  volumetric_kg      DECIMAL(10,2) NOT NULL DEFAULT 0,
  chargeable_kg      DECIMAL(10,2) NOT NULL DEFAULT 0,
  currency_id        INT UNSIGNED NOT NULL,          -- what the client pays in
  exchange_rate      DECIMAL(16,6) NOT NULL DEFAULT 1,
  sell_amount        DECIMAL(14,2) NOT NULL DEFAULT 0,
  base_sell          DECIMAL(14,2) NOT NULL DEFAULT 0,
  cost_currency_id   INT UNSIGNED NOT NULL,          -- what the airline bills in
  cost_exchange_rate DECIMAL(16,6) NOT NULL DEFAULT 1,
  cost_amount        DECIMAL(14,2) NOT NULL DEFAULT 0,
  base_cost          DECIMAL(14,2) NOT NULL DEFAULT 0,
  status             ENUM('booked','departed','arrived','cancelled') NOT NULL DEFAULT 'booked',
  notes              TEXT NULL,
  created_by         INT UNSIGNED NULL,
  created_at         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_fss_client (client_id, invoice_date),
  KEY idx_fss_air (airline_id),
  CONSTRAINT fk_fss_quote  FOREIGN KEY (quote_id) REFERENCES fs_quotes(id) ON DELETE SET NULL,
  CONSTRAINT fk_fss_client FOREIGN KEY (client_id) REFERENCES fs_clients(id),
  CONSTRAINT fk_fss_air    FOREIGN KEY (airline_id) REFERENCES fs_airlines(id),
  CONSTRAINT fk_fss_dest   FOREIGN KEY (destination_id) REFERENCES fs_destinations(id),
  CONSTRAINT fk_fss_com    FOREIGN KEY (commodity_id) REFERENCES fs_commodities(id),
  CONSTRAINT fk_fss_cur    FOREIGN KEY (currency_id) REFERENCES currencies(id),
  CONSTRAINT fk_fss_ccur   FOREIGN KEY (cost_currency_id) REFERENCES currencies(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS fs_receipts (
  id            INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  payment_date  DATE NOT NULL,
  client_id     INT UNSIGNED NOT NULL,
  shipment_id   INT UNSIGNED NULL,
  details       VARCHAR(255) NULL,
  method        VARCHAR(40)  NULL,
  reference     VARCHAR(80)  NULL,
  amount        DECIMAL(14,2) NOT NULL,
  currency_id   INT UNSIGNED NOT NULL,
  exchange_rate DECIMAL(16,6) NOT NULL,
  base_amount   DECIMAL(14,2) NOT NULL,
  created_by    INT UNSIGNED NULL,
  created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_fsrc_client (client_id, payment_date),
  CONSTRAINT fk_fsrc_client FOREIGN KEY (client_id) REFERENCES fs_clients(id),
  CONSTRAINT fk_fsrc_ship   FOREIGN KEY (shipment_id) REFERENCES fs_shipments(id) ON DELETE SET NULL,
  CONSTRAINT fk_fsrc_cur    FOREIGN KEY (currency_id) REFERENCES currencies(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS fs_airline_payments (
  id            INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  payment_date  DATE NOT NULL,
  airline_id    INT UNSIGNED NOT NULL,
  shipment_id   INT UNSIGNED NULL,
  details       VARCHAR(255) NULL,
  method        VARCHAR(40)  NULL,
  reference     VARCHAR(80)  NULL,
  amount        DECIMAL(14,2) NOT NULL,
  currency_id   INT UNSIGNED NOT NULL,
  exchange_rate DECIMAL(16,6) NOT NULL,
  base_amount   DECIMAL(14,2) NOT NULL,
  created_by    INT UNSIGNED NULL,
  created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_fsap_air (airline_id, payment_date),
  CONSTRAINT fk_fsap_air  FOREIGN KEY (airline_id) REFERENCES fs_airlines(id),
  CONSTRAINT fk_fsap_ship FOREIGN KEY (shipment_id) REFERENCES fs_shipments(id) ON DELETE SET NULL,
  CONSTRAINT fk_fsap_cur  FOREIGN KEY (currency_id) REFERENCES currencies(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- B2 / B3  order lines by stems or boxes; sample box contents
CALL mg_add_col('order_lines', 'unit', "ENUM('stems','boxes') NOT NULL DEFAULT 'stems' AFTER order_by_id");
CALL mg_add_col('order_lines', 'boxes', 'DECIMAL(10,2) NULL AFTER stems');
CALL mg_add_col('order_lines', 'sample_box_id', 'INT UNSIGNED NULL AFTER selling_price');
CALL mg_add_fk('order_lines', 'fk_ol_sample', 'FOREIGN KEY (sample_box_id) REFERENCES sample_boxes(id) ON DELETE CASCADE');
CALL mg_add_col('line_allocations', 'allocated_boxes', 'DECIMAL(10,2) NULL AFTER allocated_stems');
CALL mg_add_col('invoice_lines', 'is_sample', 'TINYINT(1) NOT NULL DEFAULT 0 AFTER amount');

-- B4  box weights: gross per box + volumetric weight per box (L x W x H / 6000)
CALL mg_add_col('box_types', 'gross_kg', 'DECIMAL(6,2) NULL AFTER height_cm');
CALL mg_add_col('box_types', 'volumetric_kg', 'DECIMAL(8,2) NULL AFTER gross_kg');
UPDATE box_types SET volumetric_kg = ROUND(length_cm * width_cm * height_cm / 6000, 2)
 WHERE length_cm IS NOT NULL AND width_cm IS NOT NULL AND height_cm IS NOT NULL;

-- settings
INSERT IGNORE INTO settings (`key`, `value`) VALUES ('volumetric_divisor', '6000'), ('fs_margin_pct', '12'), ('fs_origin', 'NBO');

-- B5  credit notes: accountants may raise them (administrators always can)
INSERT IGNORE INTO role_permissions (role_id, permission)
SELECT id, 'invoices.credit' FROM roles WHERE name = 'Accountant';

-- B6  freight space: starting list of commodities (edit under Freight Space → Setup)
INSERT IGNORE INTO fs_commodities (name, handling_notes) VALUES
  ('Flowers', 'Perishable (PEF), cool chain'),
  ('Meat', 'Perishable (PEM), chilled / frozen'),
  ('Fruits & vegetables', 'Perishable (PEP)'),
  ('Fish & seafood', 'Perishable (PES)'),
  ('Dry cargo (coffee, tea ...)', 'General cargo'),
  ('Human remains', 'HUM — special handling and documents'),
  ('General cargo', NULL);

DROP PROCEDURE IF EXISTS mg_add_col;
DROP PROCEDURE IF EXISTS mg_add_fk;
