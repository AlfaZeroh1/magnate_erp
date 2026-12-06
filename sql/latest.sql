-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: localhost    Database: magnate
-- ------------------------------------------------------
-- Server version	8.0.46-0ubuntu0.24.04.5

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `activity_log`
--

DROP TABLE IF EXISTS `activity_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `activity_log` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int unsigned DEFAULT NULL,
  `entity` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `entity_id` int unsigned DEFAULT NULL,
  `order_id` int unsigned DEFAULT NULL,
  `action` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `meta` json DEFAULT NULL,
  `ip` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_al_order` (`order_id`,`created_at`),
  KEY `idx_al_entity` (`entity`,`entity_id`),
  KEY `idx_al_user` (`user_id`,`created_at`),
  KEY `idx_al_created` (`created_at`)
) ENGINE=InnoDB AUTO_INCREMENT=130 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `activity_log`
--

LOCK TABLES `activity_log` WRITE;
/*!40000 ALTER TABLE `activity_log` DISABLE KEYS */;
INSERT INTO `activity_log` VALUES (1,1,'auth',1,NULL,'login','Signed in',NULL,'102.206.113.222','2026-10-28 13:08:09'),(2,1,'exchange_rate',3,NULL,'set','Set 1 EUR = 145 KES from 2026-10-28',NULL,'102.206.113.222','2026-10-28 13:08:43'),(3,1,'exchange_rate',4,NULL,'set','Set 1 GBP = 175 KES from 2026-10-28',NULL,'102.206.113.222','2026-10-28 13:08:43'),(4,1,'exchange_rate',2,NULL,'set','Set 1 USD = 130 KES from 2026-10-28',NULL,'102.206.113.222','2026-10-28 13:08:43'),(5,1,'auth',1,NULL,'login','Signed in',NULL,'102.206.113.222','2026-10-28 13:16:00'),(6,1,'auth',1,NULL,'login','Signed in',NULL,'105.161.36.90','2026-10-28 15:01:17'),(7,1,'auth',1,NULL,'login','Signed in',NULL,'217.199.144.90','2026-10-29 07:49:54'),(8,1,'auth',1,NULL,'login','Signed in',NULL,'102.206.113.138','2026-10-29 08:49:57'),(9,1,'auth',1,NULL,'login','Signed in',NULL,'217.199.144.90','2026-10-29 08:58:28'),(10,1,'auth',1,NULL,'login','Signed in',NULL,'102.206.113.138','2026-10-29 09:16:53'),(11,1,'user',2,NULL,'create','Created user alpha',NULL,'102.206.113.138','2026-10-29 09:17:49'),(12,1,'auth',1,NULL,'logout','Signed out',NULL,'102.206.113.138','2026-10-29 09:17:59'),(13,2,'auth',2,NULL,'login','Signed in',NULL,'102.206.113.138','2026-10-29 09:18:12'),(14,2,'auth',2,NULL,'login','Signed in',NULL,'102.206.113.138','2026-10-29 09:18:45'),(15,2,'order_by',1,NULL,'delete','Deleted order by (marks) \"Main\"','{\"id\": 1, \"name\": \"Main\", \"is_active\": 1}','102.206.113.138','2026-10-29 09:20:40'),(16,2,'order_by',2,NULL,'create','Created order by (marks) \"Stems\"',NULL,'196.96.81.35','2026-10-29 09:43:12'),(17,2,'order_by',2,NULL,'update','Updated order by (marks) \"Stems test\"',NULL,'196.96.81.35','2026-10-29 09:43:41'),(18,1,'auth',1,NULL,'logout','Signed out',NULL,'217.199.144.90','2026-10-29 09:44:20'),(19,1,'auth',1,NULL,'login','Signed in',NULL,'217.199.144.90','2026-10-29 09:47:02'),(20,1,'auth',1,NULL,'logout','Signed out',NULL,'217.199.144.90','2026-10-29 10:02:01'),(21,1,'auth',1,NULL,'login','Signed in',NULL,'217.199.144.90','2026-10-29 10:02:21'),(22,1,'order_by',2,NULL,'update','Updated order by (marks) \"Stems\"',NULL,'217.199.144.90','2026-10-29 10:02:48'),(23,1,'order_by',2,NULL,'update','Updated order by (marks) \"Stems\"',NULL,'217.199.144.90','2026-10-29 10:02:59'),(24,1,'order_by',3,NULL,'create','Created order by (marks) \"Boxes\"',NULL,'217.199.144.90','2026-10-29 10:04:09'),(25,1,'product_categories',1,NULL,'create','Created categorie \"T-Hybrid\"',NULL,'217.199.144.90','2026-10-29 10:04:49'),(26,1,'product_categories',2,NULL,'create','Created categorie \"Sprays\"',NULL,'217.199.144.90','2026-10-29 10:05:19'),(27,1,'customers',1,NULL,'create','Created customer \"DOUGLAS MUNGAI\"',NULL,'217.199.144.90','2026-10-29 10:19:20'),(28,1,'shipping_agents',1,NULL,'create','Created shipping agent \"KN\"',NULL,'217.199.144.90','2026-10-29 10:22:46'),(29,1,'order',1,1,'create','Order OD00001 captured',NULL,'217.199.144.90','2026-10-29 10:23:49'),(30,1,'varieties',1,NULL,'create','Created variety \"Abeba\"',NULL,'217.199.144.90','2026-10-29 10:25:43'),(31,1,'farms',1,NULL,'create','Created farm \"Red Lands Roses\"',NULL,'217.199.144.90','2026-10-29 10:30:18'),(32,1,'order_line',1,1,'save','Line Abeba 50: 300 stems across 1 farm(s)',NULL,'217.199.144.90','2026-10-29 10:31:39'),(33,1,'order',1,1,'stage:sourcing','Farm orders generated and sent to farms',NULL,'217.199.144.90','2026-10-29 10:34:50'),(34,1,'order',1,1,'confirm:save','Farm confirmations updated (1 line(s))',NULL,'217.199.144.90','2026-10-29 10:35:55'),(35,1,'order',1,1,'stage:confirmed','Farm confirmations completed: 300 of 300 stems confirmed',NULL,'217.199.144.90','2026-10-29 10:35:58'),(36,1,'order',1,1,'receive:save','Delivery quantities recorded',NULL,'217.199.144.90','2026-10-29 10:36:34'),(37,1,'order',1,1,'stage:received','Delivery check completed: 300 stems received vs 300 confirmed (+0), 0 rejected',NULL,'217.199.144.90','2026-10-29 10:36:36'),(38,1,'order',1,1,'stage:packing','Packing list PL260001 created',NULL,'217.199.144.90','2026-10-29 10:36:44'),(39,1,'drop_points',1,NULL,'create','Created drop point \"Holland\"',NULL,'217.199.144.90','2026-10-29 10:39:08'),(40,1,'order',1,1,'stage:invoiced','Invoice INV260001 issued: EUR 60.00',NULL,'217.199.144.90','2026-10-29 10:42:30'),(41,1,'auth',1,NULL,'login','Signed in',NULL,'217.199.144.90','2026-10-29 11:13:04'),(42,2,'auth',2,NULL,'login','Signed in',NULL,'102.206.113.106','2026-10-29 11:13:11'),(43,1,'farm_order',1,1,'update','Red Lands Roses: farm invoice no set to \"123\"',NULL,'217.199.144.90','2026-10-29 11:36:09'),(44,1,'farm_order',1,1,'update','Red Lands Roses: farm invoice amount set to \"51\"',NULL,'217.199.144.90','2026-10-29 11:36:39'),(45,1,'farm_order',1,1,'update','Red Lands Roses: phyto kg set to \"15\"',NULL,'217.199.144.90','2026-10-29 11:36:42'),(46,1,'farm_order',1,1,'update','Red Lands Roses: agent awb set to \"kn\"',NULL,'217.199.144.90','2026-10-29 11:36:48'),(47,1,'farm_order',1,1,'update','Red Lands Roses: comments set to \"test\"',NULL,'217.199.144.90','2026-10-29 11:36:55'),(48,1,'customer_payments',1,NULL,'create','Created payment \"Invoice payment\"',NULL,'217.199.144.90','2026-10-29 11:38:20'),(49,1,'farm_payments',1,NULL,'create','Created payment \"Invoice payment\"',NULL,'217.199.144.90','2026-10-29 11:39:31'),(50,1,'agent_payments',1,NULL,'create','Created payment \"Invoice payment\"',NULL,'217.199.144.90','2026-10-29 11:40:02'),(51,1,'other_sales',2,NULL,'create','Created other sale \"INV260002\"',NULL,'217.199.144.90','2026-10-29 11:41:02'),(52,1,'other_costs',1,NULL,'create','Created other cost \"Data Logger\"',NULL,'217.199.144.90','2026-10-29 11:42:05'),(53,1,'expenses',1,1,'create','Created expense \"Cheque Cost\"',NULL,'217.199.144.90','2026-10-29 11:43:32'),(54,1,'farm_price',NULL,NULL,'save','Farm price Red Lands Roses / Abeba (1 length(s)): buy 0.18, sell 0.2',NULL,'217.199.144.90','2026-10-29 11:48:13'),(55,1,'selling_price',1,NULL,'set','Selling price Abeba @ 50 set to EUR 0.2',NULL,'217.199.144.90','2026-10-29 11:48:53'),(56,1,'user',3,NULL,'create','Created user test',NULL,'217.199.144.90','2026-10-29 11:50:20'),(57,1,'user',3,NULL,'update','Updated user gladys',NULL,'217.199.144.90','2026-10-29 12:06:43'),(58,1,'auth',1,NULL,'logout','Signed out',NULL,'217.199.144.90','2026-10-29 12:06:52'),(59,3,'auth',3,NULL,'login','Signed in',NULL,'217.199.144.90','2026-10-29 12:07:06'),(60,3,'user',3,NULL,'password','Changed own password',NULL,'217.199.144.90','2026-10-29 12:08:17'),(61,3,'user',3,NULL,'update','Updated user magnate',NULL,'217.199.144.90','2026-10-29 12:10:08'),(62,3,'user',3,NULL,'update','Updated user magnate',NULL,'217.199.144.90','2026-10-29 12:10:24'),(63,3,'auth',3,NULL,'logout','Signed out',NULL,'217.199.144.90','2026-10-29 12:10:35'),(64,3,'auth',3,NULL,'login','Signed in',NULL,'217.199.144.90','2026-10-29 12:10:54'),(65,1,'auth',1,NULL,'login','Signed in',NULL,'102.202.189.66','2026-10-30 08:54:16'),(66,1,'auth',1,NULL,'login','Signed in',NULL,'102.202.189.66','2026-11-02 07:55:45'),(67,1,'exchange_rate',3,NULL,'set','Set 1 EUR = 145 KES from 2026-11-02',NULL,'102.202.189.66','2026-11-02 07:56:02'),(68,1,'exchange_rate',4,NULL,'set','Set 1 GBP = 175 KES from 2026-11-02',NULL,'102.202.189.66','2026-11-02 07:56:02'),(69,1,'exchange_rate',2,NULL,'set','Set 1 USD = 130 KES from 2026-11-02',NULL,'102.202.189.66','2026-11-02 07:56:02'),(70,1,'auth',1,NULL,'login','Signed in',NULL,'102.206.112.53','2026-11-03 09:13:05'),(71,1,'auth',1,NULL,'login','Signed in',NULL,'102.202.189.66','2026-11-10 07:25:49'),(72,1,'auth',1,NULL,'login','Signed in',NULL,'102.206.113.87','2026-11-10 08:50:33'),(73,1,'varieties',1,NULL,'update','Updated variety \"Abeba\"',NULL,'102.206.113.87','2026-11-10 09:39:33'),(74,1,'auth',1,NULL,'login','Signed in',NULL,'102.202.189.66','2026-11-10 13:51:46'),(75,1,'auth',1,NULL,'login','Signed in',NULL,'105.161.180.253','2026-11-10 15:18:12'),(76,1,'auth',1,NULL,'login','Signed in',NULL,'102.202.189.66','2026-11-10 15:18:23'),(77,1,'order',2,2,'create','Order OD00002 captured',NULL,'102.202.189.66','2026-11-10 15:21:09'),(78,1,'order_line',2,2,'save','Line Abeba 40: 300 stems across 1 farm(s)',NULL,'102.202.189.66','2026-11-10 15:23:35'),(79,1,'order_line',3,2,'save','Line Abeba 50: 260 stems across 1 farm(s)',NULL,'102.202.189.66','2026-11-10 15:24:48'),(80,1,'order',2,2,'stage:sourcing','Farm orders generated and sent to farms',NULL,'102.202.189.66','2026-11-10 15:25:06'),(81,1,'order',2,2,'confirm:save','Farm confirmations updated (2 line(s))',NULL,'102.202.189.66','2026-11-10 15:25:53'),(82,1,'order',2,2,'stage:confirmed','Farm confirmations completed: 560 of 560 stems confirmed',NULL,'102.202.189.66','2026-11-10 15:25:56'),(83,1,'order',2,2,'receive:save','Delivery quantities recorded',NULL,'102.202.189.66','2026-11-10 15:26:24'),(84,1,'order',2,2,'stage:received','Delivery check completed: 560 stems received vs 560 confirmed (+0), 0 rejected',NULL,'102.202.189.66','2026-11-10 15:26:25'),(85,1,'order',2,2,'stage:packing','Packing list PL260002 created',NULL,'102.202.189.66','2026-11-10 15:26:31'),(86,1,'order',2,2,'stage:invoiced','Invoice INV260003 issued: EUR 88.00',NULL,'102.202.189.66','2026-11-10 15:27:18'),(87,1,'expenses',2,2,'create','Created expense \"Test\"',NULL,'102.202.189.66','2026-11-10 15:30:31'),(88,1,'other_costs',2,2,'create','Created other cost \"Data Logger\"',NULL,'102.202.189.66','2026-11-10 15:33:07'),(89,1,'auth',1,NULL,'login','Signed in',NULL,'102.206.112.238','2026-11-11 22:00:36'),(90,1,'auth',1,NULL,'logout','Signed out',NULL,'102.206.112.238','2026-11-11 22:01:06'),(91,1,'auth',1,NULL,'login','Signed in',NULL,'217.199.148.244','2026-11-11 22:01:19'),(92,1,'auth',1,NULL,'login','Signed in',NULL,'102.206.112.238','2026-11-11 22:01:19'),(93,1,'auth',1,NULL,'logout','Signed out',NULL,'102.206.112.238','2026-11-11 22:01:23'),(94,1,'auth',1,NULL,'login','Signed in',NULL,'102.206.112.238','2026-11-11 22:01:31'),(95,1,'auth',1,NULL,'login','Signed in',NULL,'102.202.189.66','2026-11-12 11:34:39'),(96,1,'auth',1,NULL,'logout','Signed out',NULL,'102.202.189.66','2026-11-12 11:36:06'),(97,1,'auth',1,NULL,'login','Signed in',NULL,'102.202.189.66','2026-11-12 11:36:23'),(98,1,'auth',1,NULL,'login','Signed in',NULL,'102.202.189.66','2026-11-13 07:46:24'),(99,1,'auth',1,NULL,'login','Signed in',NULL,'105.161.156.115','2026-11-13 12:16:27'),(100,1,'auth',1,NULL,'login','Signed in',NULL,'102.208.82.142','2026-11-17 11:35:24'),(101,1,'auth',1,NULL,'login','Signed in',NULL,'102.206.112.74','2026-11-19 21:23:23'),(102,1,'auth',1,NULL,'login','Signed in',NULL,'102.202.189.66','2026-12-01 12:23:18'),(103,1,'exchange_rate',3,NULL,'set','Set 1 EUR = 145 KES from 2026-12-01',NULL,'102.202.189.66','2026-12-01 12:23:44'),(104,1,'exchange_rate',4,NULL,'set','Set 1 GBP = 175 KES from 2026-12-01',NULL,'102.202.189.66','2026-12-01 12:23:44'),(105,1,'exchange_rate',2,NULL,'set','Set 1 USD = 130 KES from 2026-12-01',NULL,'102.202.189.66','2026-12-01 12:23:44'),(106,1,'auth',1,NULL,'login','Signed in',NULL,'102.206.112.208','2026-12-01 21:24:24'),(107,1,'order',3,3,'create','Order OD00003 captured',NULL,'102.206.112.208','2026-12-01 21:29:28'),(108,1,'order_line',4,3,'save','Line Abeba 30: 500 stems across 1 farm(s)',NULL,'102.206.112.208','2026-12-01 21:31:59'),(109,1,'order_line',5,3,'save','Line Abeba 40: 1,000 stems across 1 farm(s)',NULL,'102.206.112.208','2026-12-01 21:32:27'),(110,1,'order_line',6,3,'save','Line Abeba 50: 300 stems across 1 farm(s)',NULL,'102.206.112.208','2026-12-01 21:32:45'),(111,1,'order',3,3,'stage:sourcing','Farm orders generated and sent to farms',NULL,'102.206.112.208','2026-12-01 21:33:15'),(112,1,'order',3,3,'confirm:save','Farm confirmations updated (3 line(s))',NULL,'102.206.112.208','2026-12-01 21:35:19'),(113,1,'order',3,3,'stage:confirmed','Farm confirmations completed: 1,800 of 1,800 stems confirmed',NULL,'102.206.112.208','2026-12-01 21:35:21'),(114,1,'order',3,3,'receive:save','Delivery quantities recorded',NULL,'102.206.112.208','2026-12-01 21:36:12'),(115,1,'order',3,3,'stage:received','Delivery check completed: 1,800 stems received vs 1,800 confirmed (+0), 0 rejected',NULL,'102.206.112.208','2026-12-01 21:36:13'),(116,1,'order',3,3,'stage:packing','Packing list PL260003 created',NULL,'102.206.112.208','2026-12-01 21:36:23'),(117,1,'packing_list',3,3,'update','Packing list PL260003 details updated',NULL,'102.206.112.208','2026-12-01 21:37:10'),(118,1,'order',3,3,'stage:invoiced','Invoice INV260004 issued: USD 1,966.93',NULL,'102.206.112.208','2026-12-01 21:38:40'),(119,1,'order',3,3,'stage:closed','Order closed',NULL,'102.206.112.208','2026-12-01 22:09:37'),(120,1,'auth',1,NULL,'login','Signed in',NULL,'102.140.218.150','2026-12-01 22:21:11'),(121,1,'freight_booking',1,NULL,'create','Booked 100 kg to DBX (FB260001)',NULL,'102.206.112.208','2026-12-01 22:21:14'),(122,1,'freight_allocation',1,NULL,'save','Sold 20 kg on FB260001 to DOUGLAS MUNGAI',NULL,'102.206.112.208','2026-12-01 22:22:55'),(123,1,'customers',2,NULL,'create','Created customer \"Alpha Dev\"',NULL,'102.206.112.208','2026-12-01 22:23:40'),(124,1,'customers',3,NULL,'create','Created customer \"Susan Bethany\"',NULL,'102.206.112.208','2026-12-01 22:24:08'),(125,1,'freight_allocation',2,NULL,'save','Sold 40 kg on FB260001 to Alpha Dev',NULL,'102.206.112.208','2026-12-01 22:24:53'),(126,1,'freight_allocation',3,NULL,'save','Sold 40 kg on FB260001 to Susan Bethany',NULL,'102.206.112.208','2026-12-01 22:25:30'),(127,1,'invoice',5,NULL,'create','Freight invoice INV260005 for booking FB260001',NULL,'102.206.112.208','2026-12-01 22:26:02'),(128,1,'invoice',6,NULL,'create','Freight invoice INV260006 for booking FB260001',NULL,'102.206.112.208','2026-12-01 22:26:06'),(129,1,'invoice',7,NULL,'create','Freight invoice INV260007 for booking FB260001',NULL,'102.206.112.208','2026-12-01 22:26:09');
/*!40000 ALTER TABLE `activity_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `agent_payments`
--

DROP TABLE IF EXISTS `agent_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `agent_payments` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `payment_date` date NOT NULL,
  `shipping_agent_id` int unsigned NOT NULL,
  `details` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `method` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `reference` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `amount` decimal(14,2) NOT NULL,
  `currency_id` int unsigned NOT NULL,
  `exchange_rate` decimal(16,6) NOT NULL,
  `base_amount` decimal(14,2) NOT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ap_agent` (`shipping_agent_id`,`payment_date`),
  KEY `fk_apay_cur` (`currency_id`),
  CONSTRAINT `fk_apay_agent` FOREIGN KEY (`shipping_agent_id`) REFERENCES `shipping_agents` (`id`),
  CONSTRAINT `fk_apay_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `agent_payments`
--

LOCK TABLES `agent_payments` WRITE;
/*!40000 ALTER TABLE `agent_payments` DISABLE KEYS */;
INSERT INTO `agent_payments` VALUES (1,'2026-10-29',1,'Invoice payment','SWIFT','123',200.00,2,130.000000,26000.00,NULL,'2026-10-29 11:40:02');
/*!40000 ALTER TABLE `agent_payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bank_accounts`
--

DROP TABLE IF EXISTS `bank_accounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bank_accounts` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `bank_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `branch` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `account_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `account_number` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `swift_code` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `bank_code` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `branch_code` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `currency_id` int unsigned DEFAULT NULL,
  `show_on_invoice` tinyint(1) NOT NULL DEFAULT '1',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `sort_order` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bank_accounts`
--

LOCK TABLES `bank_accounts` WRITE;
/*!40000 ALTER TABLE `bank_accounts` DISABLE KEYS */;
INSERT INTO `bank_accounts` VALUES (1,'Equity Bank','Westlands','Magnate Flowers Limited','1234567890','EQBLKENA',NULL,NULL,NULL,0,0,1),(2,'KCB Bank','Upper Hill','Magnate Flowers Limited','2345678901','KCBLKENX',NULL,NULL,NULL,0,0,2),(3,'Co-operative Bank','Karen','Magnate Flowers Limited','3456789012','COOPKENA',NULL,NULL,NULL,0,0,3),(4,'Equity Bank Ltd','JKIA','Magnate Flowers Ltd','0550296514728','EQBLKENA','068','148',NULL,1,1,0);
/*!40000 ALTER TABLE `bank_accounts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `box_types`
--

DROP TABLE IF EXISTS `box_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `box_types` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `length_cm` decimal(6,1) DEFAULT NULL,
  `width_cm` decimal(6,1) DEFAULT NULL,
  `height_cm` decimal(6,1) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `box_types`
--

LOCK TABLES `box_types` WRITE;
/*!40000 ALTER TABLE `box_types` DISABLE KEYS */;
INSERT INTO `box_types` VALUES (1,'Standard',100.0,50.0,30.0,1),(2,'Half Box',100.0,40.0,15.0,1),(3,'Quarter Box',100.0,25.0,15.0,1);
/*!40000 ALTER TABLE `box_types` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `countries`
--

DROP TABLE IF EXISTS `countries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `countries` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `iso2` char(2) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `countries`
--

LOCK TABLES `countries` WRITE;
/*!40000 ALTER TABLE `countries` DISABLE KEYS */;
INSERT INTO `countries` VALUES (1,'Kenya','KE',1),(2,'Netherlands','NL',1),(3,'United Kingdom','GB',1),(4,'Germany','DE',1),(5,'United Arab Emirates','AE',1),(6,'Kuwait','KW',1),(7,'Iraq','IQ',1),(8,'Saudi Arabia','SA',1),(9,'Qatar','QA',1),(10,'Russia','RU',1),(11,'Japan','JP',1),(12,'Australia','AU',1),(13,'Uganda','UG',1),(14,'Tanzania','TZ',1),(15,'Rwanda','RW',1);
/*!40000 ALTER TABLE `countries` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `currencies`
--

DROP TABLE IF EXISTS `currencies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `currencies` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `code` char(3) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `symbol` varchar(8) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_base` tinyint(1) NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `currencies`
--

LOCK TABLES `currencies` WRITE;
/*!40000 ALTER TABLE `currencies` DISABLE KEYS */;
INSERT INTO `currencies` VALUES (1,'KES','Kenya Shilling','KSh',1,1),(2,'USD','US Dollar','$',0,1),(3,'EUR','Euro','€',0,1),(4,'GBP','Pound Sterling','£',0,1);
/*!40000 ALTER TABLE `currencies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_other_costs`
--

DROP TABLE IF EXISTS `customer_other_costs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_other_costs` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `cost_date` date NOT NULL,
  `invoice_id` int unsigned NOT NULL,
  `customer_id` int unsigned NOT NULL,
  `details` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `currency_id` int unsigned NOT NULL,
  `exchange_rate` decimal(16,6) NOT NULL,
  `selling_price` decimal(14,2) NOT NULL DEFAULT '0.00',
  `buying_price` decimal(14,2) NOT NULL DEFAULT '0.00',
  `selling_base` decimal(14,2) NOT NULL DEFAULT '0.00',
  `buying_base` decimal(14,2) NOT NULL DEFAULT '0.00',
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_coc_inv` (`invoice_id`),
  KEY `idx_coc_cust` (`customer_id`,`cost_date`),
  KEY `fk_coc_cur` (`currency_id`),
  CONSTRAINT `fk_coc_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`),
  CONSTRAINT `fk_coc_cust` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `fk_coc_inv` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_other_costs`
--

LOCK TABLES `customer_other_costs` WRITE;
/*!40000 ALTER TABLE `customer_other_costs` DISABLE KEYS */;
INSERT INTO `customer_other_costs` VALUES (1,'2026-10-29',2,1,'Data Logger',3,145.000000,0.10,0.05,14.50,7.25,1,'2026-10-29 11:42:05'),(2,'2026-11-10',3,1,'Data Logger',3,145.000000,0.01,0.01,1.45,0.73,1,'2026-11-10 15:33:07');
/*!40000 ALTER TABLE `customer_other_costs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_payments`
--

DROP TABLE IF EXISTS `customer_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customer_payments` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `payment_date` date NOT NULL,
  `customer_id` int unsigned NOT NULL,
  `details` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `method` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `reference` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `amount` decimal(14,2) NOT NULL,
  `currency_id` int unsigned NOT NULL,
  `exchange_rate` decimal(16,6) NOT NULL,
  `base_amount` decimal(14,2) NOT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_cp_cust` (`customer_id`,`payment_date`),
  KEY `fk_cp_cur` (`currency_id`),
  CONSTRAINT `fk_cp_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`),
  CONSTRAINT `fk_cp_cust` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_payments`
--

LOCK TABLES `customer_payments` WRITE;
/*!40000 ALTER TABLE `customer_payments` DISABLE KEYS */;
INSERT INTO `customer_payments` VALUES (1,'2026-10-29',1,'Invoice payment',NULL,NULL,2000.00,3,145.000000,290000.00,NULL,'2026-10-29 11:38:20');
/*!40000 ALTER TABLE `customer_payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customers`
--

DROP TABLE IF EXISTS `customers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customers` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `contact_person` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(190) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `address` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `country_id` int unsigned DEFAULT NULL,
  `drop_point_id` int unsigned DEFAULT NULL,
  `truck` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `currency_id` int unsigned NOT NULL,
  `terms` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `credit_days` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`),
  UNIQUE KEY `name` (`name`),
  KEY `fk_cust_country` (`country_id`),
  KEY `fk_cust_drop` (`drop_point_id`),
  KEY `fk_cust_cur` (`currency_id`),
  CONSTRAINT `fk_cust_country` FOREIGN KEY (`country_id`) REFERENCES `countries` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_cust_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`),
  CONSTRAINT `fk_cust_drop` FOREIGN KEY (`drop_point_id`) REFERENCES `drop_points` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customers`
--

LOCK TABLES `customers` WRITE;
/*!40000 ALTER TABLE `customers` DISABLE KEYS */;
INSERT INTO `customers` VALUES (1,'ED01','DOUGLAS MUNGAI','DOUGLAS MUNGAI','dikeidaggy@gmail.com','+254184258753','Test',3,NULL,NULL,3,'FOB',0,1),(2,'43764367','Alpha Dev','Alha 2','alpha@gmail.com','0711235022',NULL,12,1,'4378748',2,NULL,0,1),(3,'4376843','Susan Bethany','Arnold','susan@gmail.com','94843784389',NULL,4,1,'47848',3,NULL,0,1);
/*!40000 ALTER TABLE `customers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `drop_points`
--

DROP TABLE IF EXISTS `drop_points`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `drop_points` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `drop_points`
--

LOCK TABLES `drop_points` WRITE;
/*!40000 ALTER TABLE `drop_points` DISABLE KEYS */;
INSERT INTO `drop_points` VALUES (1,'Holland','10, Ruiru',1);
/*!40000 ALTER TABLE `drop_points` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `exchange_rates`
--

DROP TABLE IF EXISTS `exchange_rates`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `exchange_rates` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `currency_id` int unsigned NOT NULL,
  `rate` decimal(16,6) NOT NULL,
  `effective_date` date NOT NULL,
  `notes` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_rate_day` (`currency_id`,`effective_date`),
  CONSTRAINT `fk_er_currency` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `exchange_rates`
--

LOCK TABLES `exchange_rates` WRITE;
/*!40000 ALTER TABLE `exchange_rates` DISABLE KEYS */;
INSERT INTO `exchange_rates` VALUES (1,1,1.000000,'2000-01-01','Base currency',NULL,'2026-10-28 11:07:02'),(2,3,145.000000,'2026-10-28','Set from monthly prompt',1,'2026-10-28 13:08:43'),(3,4,175.000000,'2026-10-28','Set from monthly prompt',1,'2026-10-28 13:08:43'),(4,2,130.000000,'2026-10-28','Set from monthly prompt',1,'2026-10-28 13:08:43'),(5,3,145.000000,'2026-11-02','Set from monthly prompt',1,'2026-11-02 07:56:02'),(6,4,175.000000,'2026-11-02','Set from monthly prompt',1,'2026-11-02 07:56:02'),(7,2,130.000000,'2026-11-02','Set from monthly prompt',1,'2026-11-02 07:56:02'),(8,3,145.000000,'2026-12-01','Set from monthly prompt',1,'2026-12-01 12:23:44'),(9,4,175.000000,'2026-12-01','Set from monthly prompt',1,'2026-12-01 12:23:44'),(10,2,130.000000,'2026-12-01','Set from monthly prompt',1,'2026-12-01 12:23:44');
/*!40000 ALTER TABLE `exchange_rates` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expense_types`
--

DROP TABLE IF EXISTS `expense_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expense_types` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expense_types`
--

LOCK TABLES `expense_types` WRITE;
/*!40000 ALTER TABLE `expense_types` DISABLE KEYS */;
INSERT INTO `expense_types` VALUES (1,'Freight & Handling',1),(2,'Clearing & Documentation',1),(3,'Phytosanitary',1),(4,'Packaging Materials',1),(5,'Transport / Trucking',1),(6,'Fuel & Parking',1),(7,'Salaries & Wages',1),(8,'Rent & Utilities',1),(9,'Bank Charges',1),(10,'Communication',1),(11,'Office Supplies',1),(12,'Other',1);
/*!40000 ALTER TABLE `expense_types` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expenses`
--

DROP TABLE IF EXISTS `expenses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expenses` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `expense_date` date NOT NULL,
  `expense_type_id` int unsigned NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payee` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `order_id` int unsigned DEFAULT NULL,
  `freight_booking_id` int unsigned DEFAULT NULL,
  `shipping_agent_id` int unsigned DEFAULT NULL,
  `method` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `reference` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `amount` decimal(14,2) NOT NULL,
  `currency_id` int unsigned NOT NULL,
  `exchange_rate` decimal(16,6) NOT NULL,
  `base_amount` decimal(14,2) NOT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_exp_date` (`expense_date`),
  KEY `idx_exp_order` (`order_id`),
  KEY `fk_exp_type` (`expense_type_id`),
  KEY `fk_exp_fb` (`freight_booking_id`),
  KEY `fk_exp_agent` (`shipping_agent_id`),
  KEY `fk_exp_cur` (`currency_id`),
  CONSTRAINT `fk_exp_agent` FOREIGN KEY (`shipping_agent_id`) REFERENCES `shipping_agents` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_exp_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`),
  CONSTRAINT `fk_exp_fb` FOREIGN KEY (`freight_booking_id`) REFERENCES `freight_bookings` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_exp_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_exp_type` FOREIGN KEY (`expense_type_id`) REFERENCES `expense_types` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses`
--

LOCK TABLES `expenses` WRITE;
/*!40000 ALTER TABLE `expenses` DISABLE KEYS */;
INSERT INTO `expenses` VALUES (1,'2026-10-29',9,'Cheque Cost','Equity Bank',1,NULL,1,'Bank Transfer','123',200.00,1,1.000000,200.00,1,'2026-10-29 11:43:32'),(2,'2026-11-10',1,'Test','KN',2,NULL,1,'Cheque','Test',10.00,1,1.000000,10.00,1,'2026-11-10 15:30:31');
/*!40000 ALTER TABLE `expenses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `farm_orders`
--

DROP TABLE IF EXISTS `farm_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `farm_orders` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `order_id` int unsigned NOT NULL,
  `farm_id` int unsigned NOT NULL,
  `farm_order_no` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` enum('pending','sent','confirmed','received','cancelled') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `currency_id` int unsigned NOT NULL,
  `exchange_rate` decimal(16,6) NOT NULL DEFAULT '1.000000',
  `cost_amount` decimal(14,2) NOT NULL DEFAULT '0.00',
  `farm_invoice_no` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `farm_invoice_amount` decimal(14,2) DEFAULT NULL,
  `phyto_kg` decimal(10,2) DEFAULT NULL,
  `agent_awb` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `comments` text COLLATE utf8mb4_unicode_ci,
  `sent_at` datetime DEFAULT NULL,
  `confirmed_at` datetime DEFAULT NULL,
  `received_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `farm_order_no` (`farm_order_no`),
  UNIQUE KEY `uq_fo` (`order_id`,`farm_id`),
  KEY `idx_fo_farm` (`farm_id`),
  KEY `fk_fo_cur` (`currency_id`),
  CONSTRAINT `fk_fo_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`),
  CONSTRAINT `fk_fo_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_fo_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `farm_orders`
--

LOCK TABLES `farm_orders` WRITE;
/*!40000 ALTER TABLE `farm_orders` DISABLE KEYS */;
INSERT INTO `farm_orders` VALUES (1,1,1,'OD00001-FM01','received',2,130.000000,51.00,'123',51.00,15.00,'kn','test','2026-10-29 10:34:50','2026-10-29 10:35:58','2026-10-29 10:36:36'),(2,2,1,'OD00002-FM01','received',2,130.000000,76.80,NULL,NULL,NULL,NULL,NULL,'2026-11-10 15:25:06','2026-11-10 15:25:56','2026-11-10 15:26:25'),(3,3,1,'OD00003-FM01','received',2,130.000000,1554.00,NULL,NULL,NULL,NULL,NULL,'2026-12-01 21:33:15','2026-12-01 21:35:21','2026-12-01 21:36:13');
/*!40000 ALTER TABLE `farm_orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `farm_payments`
--

DROP TABLE IF EXISTS `farm_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `farm_payments` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `payment_date` date NOT NULL,
  `farm_id` int unsigned NOT NULL,
  `details` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `method` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `reference` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `amount` decimal(14,2) NOT NULL,
  `currency_id` int unsigned NOT NULL,
  `exchange_rate` decimal(16,6) NOT NULL,
  `base_amount` decimal(14,2) NOT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_fp_farm_date` (`farm_id`,`payment_date`),
  KEY `fk_fpay_cur` (`currency_id`),
  CONSTRAINT `fk_fpay_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`),
  CONSTRAINT `fk_fpay_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `farm_payments`
--

LOCK TABLES `farm_payments` WRITE;
/*!40000 ALTER TABLE `farm_payments` DISABLE KEYS */;
INSERT INTO `farm_payments` VALUES (1,'2026-10-29',1,'Invoice payment','Bank Transfer','123',500.00,2,130.000000,65000.00,NULL,'2026-10-29 11:39:31');
/*!40000 ALTER TABLE `farm_payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `farm_prices`
--

DROP TABLE IF EXISTS `farm_prices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `farm_prices` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `farm_id` int unsigned NOT NULL,
  `variety_id` int unsigned NOT NULL,
  `length_id` int unsigned NOT NULL,
  `buying_price` decimal(12,4) NOT NULL DEFAULT '0.0000',
  `selling_price` decimal(12,4) DEFAULT NULL,
  `currency_id` int unsigned NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `updated_by` int unsigned DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_fp` (`farm_id`,`variety_id`,`length_id`),
  KEY `idx_fp_vl` (`variety_id`,`length_id`),
  KEY `fk_fp_len` (`length_id`),
  KEY `fk_fp_cur` (`currency_id`),
  CONSTRAINT `fk_fp_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`),
  CONSTRAINT `fk_fp_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_fp_len` FOREIGN KEY (`length_id`) REFERENCES `lengths` (`id`),
  CONSTRAINT `fk_fp_var` FOREIGN KEY (`variety_id`) REFERENCES `varieties` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `farm_prices`
--

LOCK TABLES `farm_prices` WRITE;
/*!40000 ALTER TABLE `farm_prices` DISABLE KEYS */;
INSERT INTO `farm_prices` VALUES (1,1,1,5,0.1800,0.2000,2,1,1,'2026-10-29 11:48:13');
/*!40000 ALTER TABLE `farm_prices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `farms`
--

DROP TABLE IF EXISTS `farms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `farms` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contact_person` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(190) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `currency_id` int unsigned NOT NULL,
  `payment_terms_days` int NOT NULL DEFAULT '30',
  `notes` text COLLATE utf8mb4_unicode_ci,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`),
  UNIQUE KEY `name` (`name`),
  KEY `fk_farm_cur` (`currency_id`),
  CONSTRAINT `fk_farm_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `farms`
--

LOCK TABLES `farms` WRITE;
/*!40000 ALTER TABLE `farms` DISABLE KEYS */;
INSERT INTO `farms` VALUES (1,'FM01','Red Lands Roses','10, Ruiru','DOUGLAS MUNGAI','dikeidaggy@gmail.com','+254184258753',2,30,NULL,1);
/*!40000 ALTER TABLE `farms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `freight_allocations`
--

DROP TABLE IF EXISTS `freight_allocations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `freight_allocations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `booking_id` int unsigned NOT NULL,
  `customer_id` int unsigned NOT NULL,
  `goods_description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `hawb_no` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `boxes` int unsigned NOT NULL DEFAULT '0',
  `gross_kg` decimal(10,2) NOT NULL DEFAULT '0.00',
  `volume_kg` decimal(10,2) NOT NULL DEFAULT '0.00',
  `chargeable_kg` decimal(10,2) NOT NULL DEFAULT '0.00',
  `rate_per_kg` decimal(12,4) NOT NULL,
  `extra_charges` decimal(14,2) NOT NULL DEFAULT '0.00',
  `currency_id` int unsigned NOT NULL,
  `exchange_rate` decimal(16,6) NOT NULL DEFAULT '1.000000',
  `amount` decimal(14,2) NOT NULL DEFAULT '0.00',
  `base_amount` decimal(14,2) NOT NULL DEFAULT '0.00',
  `invoice_id` int unsigned DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_fa_booking` (`booking_id`),
  KEY `fk_fa_cust` (`customer_id`),
  KEY `fk_fa_cur` (`currency_id`),
  KEY `fk_fa_inv` (`invoice_id`),
  CONSTRAINT `fk_fa_booking` FOREIGN KEY (`booking_id`) REFERENCES `freight_bookings` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_fa_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`),
  CONSTRAINT `fk_fa_cust` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `fk_fa_inv` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `freight_allocations`
--

LOCK TABLES `freight_allocations` WRITE;
/*!40000 ALTER TABLE `freight_allocations` DISABLE KEYS */;
INSERT INTO `freight_allocations` VALUES (1,1,1,'Boxes 10','3242',10,15.00,20.00,20.00,15.0000,0.00,2,130.000000,300.00,39000.00,5,1,'2026-12-01 22:22:55'),(2,1,2,'Fresh Abeba 30 boxes','432',30,30.00,40.00,40.00,16.0000,0.00,2,130.000000,640.00,83200.00,6,1,'2026-12-01 22:24:53'),(3,1,3,'Fresh Roses, 25 Boxes','437',25,40.00,40.00,40.00,17.0000,0.00,3,145.000000,680.00,98600.00,7,1,'2026-12-01 22:25:30');
/*!40000 ALTER TABLE `freight_allocations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `freight_bookings`
--

DROP TABLE IF EXISTS `freight_bookings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `freight_bookings` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `booking_no` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `shipping_agent_id` int unsigned NOT NULL,
  `airline` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `flight_no` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `awb_no` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `origin` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'NBO',
  `destination` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `departure_date` date NOT NULL,
  `capacity_kg` decimal(10,2) NOT NULL,
  `cost_per_kg` decimal(12,4) NOT NULL,
  `other_costs` decimal(14,2) NOT NULL DEFAULT '0.00',
  `currency_id` int unsigned NOT NULL,
  `exchange_rate` decimal(16,6) NOT NULL DEFAULT '1.000000',
  `total_cost` decimal(14,2) NOT NULL DEFAULT '0.00',
  `base_cost` decimal(14,2) NOT NULL DEFAULT '0.00',
  `status` enum('open','closed','cancelled') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'open',
  `notes` text COLLATE utf8mb4_unicode_ci,
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `booking_no` (`booking_no`),
  KEY `fk_fb_agent` (`shipping_agent_id`),
  KEY `fk_fb_cur` (`currency_id`),
  CONSTRAINT `fk_fb_agent` FOREIGN KEY (`shipping_agent_id`) REFERENCES `shipping_agents` (`id`),
  CONSTRAINT `fk_fb_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `freight_bookings`
--

LOCK TABLES `freight_bookings` WRITE;
/*!40000 ALTER TABLE `freight_bookings` DISABLE KEYS */;
INSERT INTO `freight_bookings` VALUES (1,'FB260001',1,'KQ','YT556','35235','NBO','DBX','2026-12-03',100.00,10.0000,0.00,2,130.000000,1000.00,130000.00,'open','Test 1',1,'2026-12-01 22:21:14');
/*!40000 ALTER TABLE `freight_bookings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `invoice_lines`
--

DROP TABLE IF EXISTS `invoice_lines`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `invoice_lines` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `invoice_id` int unsigned NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `variety_id` int unsigned DEFAULT NULL,
  `length_label` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `order_by_label` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `colour` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `category_label` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `farm_id` int unsigned DEFAULT NULL,
  `farm_label` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `quantity` decimal(12,2) NOT NULL DEFAULT '0.00',
  `unit` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'stems',
  `pack_rate` decimal(10,2) DEFAULT NULL,
  `boxes` decimal(10,2) DEFAULT NULL,
  `unit_price` decimal(12,4) NOT NULL DEFAULT '0.0000',
  `amount` decimal(14,2) NOT NULL DEFAULT '0.00',
  `sort_order` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_il_inv` (`invoice_id`),
  CONSTRAINT `fk_il_inv` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `invoice_lines`
--

LOCK TABLES `invoice_lines` WRITE;
/*!40000 ALTER TABLE `invoice_lines` DISABLE KEYS */;
INSERT INTO `invoice_lines` VALUES (1,1,'Abeba',1,'50','Stems','Gold','Sprays',NULL,NULL,300.00,'stems',300.00,1.00,0.2000,60.00,0),(2,2,'Consolidation',NULL,NULL,NULL,NULL,NULL,NULL,NULL,10.00,'boxes',NULL,10.00,0.0500,0.50,0),(3,3,'Abeba',1,'40','Stems','Gold','Sprays',1,'Red Lands Roses',300.00,'stems',300.00,1.00,0.1200,36.00,0),(4,3,'Abeba',1,'50','Stems','Gold','Sprays',1,'Red Lands Roses',260.00,'stems',260.00,1.00,0.2000,52.00,1),(5,4,'Abeba',1,'30','Stems','Gold','Sprays',1,'Red Lands Roses',500.00,'stems',250.00,2.00,1.2000,600.00,0),(6,4,'Abeba',1,'40','Stems','Gold','Sprays',1,'Red Lands Roses',1000.00,'stems',250.00,4.00,1.3000,1300.00,1),(7,4,'Abeba',1,'50','Stems','Gold','Sprays',1,'Red Lands Roses',300.00,'stems',150.00,2.00,0.2231,66.93,2),(8,5,'Air freight space — Boxes 10 (HAWB 3242)',NULL,NULL,NULL,NULL,NULL,NULL,NULL,20.00,'kg',NULL,10.00,15.0000,300.00,0),(9,6,'Air freight space — Fresh Abeba 30 boxes (HAWB 432)',NULL,NULL,NULL,NULL,NULL,NULL,NULL,40.00,'kg',NULL,30.00,16.0000,640.00,0),(10,7,'Air freight space — Fresh Roses, 25 Boxes (HAWB 437)',NULL,NULL,NULL,NULL,NULL,NULL,NULL,40.00,'kg',NULL,25.00,17.0000,680.00,0);
/*!40000 ALTER TABLE `invoice_lines` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `invoices`
--

DROP TABLE IF EXISTS `invoices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `invoices` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `invoice_no` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kind` enum('order','other_sale','freight') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'order',
  `order_id` int unsigned DEFAULT NULL,
  `packing_list_id` int unsigned DEFAULT NULL,
  `freight_booking_id` int unsigned DEFAULT NULL,
  `customer_id` int unsigned NOT NULL,
  `bill_to_customer_id` int unsigned NOT NULL,
  `invoice_date` date NOT NULL,
  `due_date` date DEFAULT NULL,
  `currency_id` int unsigned NOT NULL,
  `exchange_rate` decimal(16,6) NOT NULL DEFAULT '1.000000',
  `total` decimal(14,2) NOT NULL DEFAULT '0.00',
  `base_total` decimal(14,2) NOT NULL DEFAULT '0.00',
  `shipment_details` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `s_number` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `boxes` decimal(10,2) DEFAULT NULL,
  `net_weight_kg` decimal(10,2) DEFAULT NULL,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `status` enum('open','void') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'open',
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `invoice_no` (`invoice_no`),
  KEY `idx_inv_billto` (`bill_to_customer_id`,`invoice_date`),
  KEY `idx_inv_order` (`order_id`),
  KEY `fk_inv_pl` (`packing_list_id`),
  KEY `fk_inv_fb` (`freight_booking_id`),
  KEY `fk_inv_cust` (`customer_id`),
  KEY `fk_inv_cur` (`currency_id`),
  CONSTRAINT `fk_inv_billto` FOREIGN KEY (`bill_to_customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `fk_inv_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`),
  CONSTRAINT `fk_inv_cust` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `fk_inv_fb` FOREIGN KEY (`freight_booking_id`) REFERENCES `freight_bookings` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_inv_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_inv_pl` FOREIGN KEY (`packing_list_id`) REFERENCES `packing_lists` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `invoices`
--

LOCK TABLES `invoices` WRITE;
/*!40000 ALTER TABLE `invoices` DISABLE KEYS */;
INSERT INTO `invoices` VALUES (1,'INV260001','order',1,1,NULL,1,1,'2026-10-29','2026-10-29',3,145.000000,60.00,8700.00,'KN',NULL,1.00,NULL,NULL,'open',1,'2026-10-29 10:42:30'),(2,'INV260002','other_sale',NULL,NULL,NULL,1,1,'2026-10-29','2026-10-29',3,145.000000,0.50,72.50,'Consolidation','123',10.00,NULL,'Test','open',1,'2026-10-29 11:41:02'),(3,'INV260003','order',2,2,NULL,1,1,'2026-11-10','2026-11-10',3,145.000000,88.00,12760.00,'KN',NULL,2.00,30.00,NULL,'open',1,'2026-11-10 15:27:18'),(4,'INV260004','order',3,3,NULL,1,1,'2026-12-01','2026-12-01',2,130.000000,1966.93,255700.90,'KN AWB 465363',NULL,8.00,120.00,NULL,'open',1,'2026-12-01 21:38:40'),(5,'INV260005','freight',NULL,NULL,1,1,1,'2026-12-01','2026-12-01',2,130.000000,300.00,39000.00,'NBO → DBX · KQ YT556 · 03 Dec 2026','35235',10.00,NULL,NULL,'open',1,'2026-12-01 22:26:02'),(6,'INV260006','freight',NULL,NULL,1,2,2,'2026-12-01','2026-12-01',2,130.000000,640.00,83200.00,'NBO → DBX · KQ YT556 · 03 Dec 2026','35235',30.00,NULL,NULL,'open',1,'2026-12-01 22:26:06'),(7,'INV260007','freight',NULL,NULL,1,3,3,'2026-12-01','2026-12-01',3,145.000000,680.00,98600.00,'NBO → DBX · KQ YT556 · 03 Dec 2026','35235',25.00,NULL,NULL,'open',1,'2026-12-01 22:26:09');
/*!40000 ALTER TABLE `invoices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `lengths`
--

DROP TABLE IF EXISTS `lengths`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `lengths` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `lengths`
--

LOCK TABLES `lengths` WRITE;
/*!40000 ALTER TABLE `lengths` DISABLE KEYS */;
INSERT INTO `lengths` VALUES (1,'30',30,1),(2,'35',35,1),(3,'40',40,1),(4,'45',45,1),(5,'50',50,1),(6,'55',55,1),(7,'60',60,1),(8,'70',70,1),(9,'80',80,1);
/*!40000 ALTER TABLE `lengths` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `line_allocations`
--

DROP TABLE IF EXISTS `line_allocations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `line_allocations` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `order_line_id` int unsigned NOT NULL,
  `farm_id` int unsigned NOT NULL,
  `allocated_stems` int unsigned NOT NULL,
  `buying_price` decimal(12,4) NOT NULL DEFAULT '0.0000',
  `currency_id` int unsigned NOT NULL,
  `confirmed_stems` int unsigned DEFAULT NULL,
  `pack_rate` decimal(10,2) DEFAULT NULL,
  `confirmed_boxes` decimal(10,2) DEFAULT NULL,
  `received_stems` int unsigned DEFAULT NULL,
  `received_boxes` decimal(10,2) DEFAULT NULL,
  `rejected_stems` int unsigned NOT NULL DEFAULT '0',
  `variance_reason` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `confirmed_at` datetime DEFAULT NULL,
  `received_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_la_line` (`order_line_id`),
  KEY `idx_la_farm` (`farm_id`),
  KEY `fk_la_cur` (`currency_id`),
  CONSTRAINT `fk_la_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`),
  CONSTRAINT `fk_la_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`id`),
  CONSTRAINT `fk_la_line` FOREIGN KEY (`order_line_id`) REFERENCES `order_lines` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `line_allocations`
--

LOCK TABLES `line_allocations` WRITE;
/*!40000 ALTER TABLE `line_allocations` DISABLE KEYS */;
INSERT INTO `line_allocations` VALUES (1,1,1,300,0.1700,2,300,300.00,1.00,300,1.00,0,NULL,'2026-10-29 10:35:55','2026-10-29 10:36:34'),(2,2,1,300,0.1000,2,300,300.00,1.00,300,1.00,0,NULL,'2026-11-10 15:25:53','2026-11-10 15:26:24'),(3,3,1,260,0.1800,2,260,260.00,1.00,260,1.00,0,NULL,'2026-11-10 15:25:53','2026-11-10 15:26:24'),(4,4,1,500,1.0000,2,500,250.00,2.00,500,2.00,0,NULL,'2026-12-01 21:35:19','2026-12-01 21:36:12'),(5,5,1,1000,1.0000,2,1000,250.00,4.00,1000,4.00,0,NULL,'2026-12-01 21:35:19','2026-12-01 21:36:12'),(6,6,1,300,0.1800,2,300,150.00,2.00,300,2.00,0,NULL,'2026-12-01 21:35:19','2026-12-01 21:36:12');
/*!40000 ALTER TABLE `line_allocations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `login_attempts`
--

DROP TABLE IF EXISTS `login_attempts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `login_attempts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `username` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ip` varchar(45) COLLATE utf8mb4_unicode_ci NOT NULL,
  `success` tinyint(1) NOT NULL DEFAULT '0',
  `attempted_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_la_user_time` (`username`,`attempted_at`),
  KEY `idx_la_ip_time` (`ip`,`attempted_at`)
) ENGINE=InnoDB AUTO_INCREMENT=56 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `login_attempts`
--

LOCK TABLES `login_attempts` WRITE;
/*!40000 ALTER TABLE `login_attempts` DISABLE KEYS */;
INSERT INTO `login_attempts` VALUES (1,'bisoft','102.206.113.222',1,'2026-10-28 13:08:09'),(2,'bisoft','102.206.113.222',1,'2026-10-28 13:16:00'),(3,'alpha','196.97.1.117',0,'2026-10-28 15:00:41'),(4,'bisoft','105.161.36.90',1,'2026-10-28 15:01:17'),(5,'bisoft','217.199.144.90',1,'2026-10-29 07:49:54'),(6,'bisoft','102.206.113.138',1,'2026-10-29 08:49:57'),(7,'bisoft','217.199.144.90',1,'2026-10-29 08:58:28'),(8,'bisoft','102.206.113.138',1,'2026-10-29 09:16:53'),(9,'alpha','102.206.113.138',1,'2026-10-29 09:18:12'),(10,'alpha','102.206.113.138',1,'2026-10-29 09:18:45'),(11,'bisoft','217.199.144.90',1,'2026-10-29 09:47:01'),(12,'bisoft','217.199.144.90',1,'2026-10-29 10:02:21'),(13,'bisoft','217.199.144.90',1,'2026-10-29 11:13:04'),(14,'alpha','102.206.113.106',1,'2026-10-29 11:13:11'),(15,'Gladys','217.199.144.90',1,'2026-10-29 12:07:06'),(16,'magnate','217.199.144.90',1,'2026-10-29 12:10:54'),(17,'bisoft','102.202.189.66',1,'2026-10-30 08:54:16'),(18,'bisift','102.202.189.66',0,'2026-11-02 07:55:24'),(19,'bisoft','102.202.189.66',1,'2026-11-02 07:55:45'),(20,'bisoft','102.206.112.53',1,'2026-11-03 09:13:05'),(21,'bisoft','102.202.189.66',1,'2026-11-10 07:25:49'),(22,'bisoft','102.206.113.87',1,'2026-11-10 08:50:33'),(23,'bisoft','102.202.189.66',1,'2026-11-10 13:51:46'),(24,'bisoft','105.161.180.253',1,'2026-11-10 15:18:12'),(25,'bisoft','102.202.189.66',1,'2026-11-10 15:18:23'),(26,'bisoft','102.206.112.238',1,'2026-11-11 22:00:36'),(27,'bisoft','217.199.148.244',1,'2026-11-11 22:01:19'),(28,'bisoft','102.206.112.238',1,'2026-11-11 22:01:19'),(29,'bisoft','102.206.112.238',1,'2026-11-11 22:01:31'),(30,'bisoft','102.202.189.66',1,'2026-11-12 11:34:39'),(31,'bisoft','102.202.189.66',1,'2026-11-12 11:36:23'),(32,'bisoft','102.202.189.66',1,'2026-11-13 07:46:24'),(33,'bisoft','105.161.156.115',1,'2026-11-13 12:16:27'),(34,'admin','102.208.82.142',0,'2026-11-17 11:34:58'),(35,'esther','102.208.82.142',0,'2026-11-17 11:35:07'),(36,'esther','102.208.82.142',0,'2026-11-17 11:35:21'),(37,'bisoft','102.208.82.142',1,'2026-11-17 11:35:24'),(38,'bisoft','102.206.112.74',1,'2026-11-19 21:23:23'),(39,'timcatech@gmail.com','102.202.189.66',0,'2026-12-01 12:23:02'),(40,'bisoft','102.202.189.66',1,'2026-12-01 12:23:18'),(41,'bisoft','102.206.112.208',1,'2026-12-01 21:24:24'),(42,'bisoft','102.140.218.150',1,'2026-12-01 22:21:11'),(43,'bisoft','102.140.218.150',0,'2026-12-01 22:30:46'),(44,'bisoft','102.140.218.150',0,'2026-12-01 22:30:47'),(45,'bisoft','102.140.218.150',0,'2026-12-01 22:30:49'),(46,'bisoft','102.140.218.150',0,'2026-12-01 22:30:51'),(47,'bisoft','102.140.218.150',0,'2026-12-01 22:30:53'),(48,'bisoft','102.140.218.150',0,'2026-12-01 22:30:55'),(49,'bisoft','102.140.218.150',0,'2026-12-01 22:30:57'),(50,'bisoft','102.140.218.150',0,'2026-12-01 22:30:59'),(51,'bisoft','102.140.218.150',0,'2026-12-01 22:31:01'),(52,'bisoft','102.140.218.150',0,'2026-12-01 22:31:03'),(53,'bisoft','102.140.218.150',0,'2026-12-01 22:31:12'),(54,'nosuchuser_zz9','102.140.218.150',0,'2026-12-01 22:31:12'),(55,'timcatech@gmail.com','102.202.189.66',0,'2026-12-01 22:45:08');
/*!40000 ALTER TABLE `login_attempts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_by`
--

DROP TABLE IF EXISTS `order_by`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_by` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_by`
--

LOCK TABLES `order_by` WRITE;
/*!40000 ALTER TABLE `order_by` DISABLE KEYS */;
INSERT INTO `order_by` VALUES (2,'Stems',1),(3,'Boxes',1);
/*!40000 ALTER TABLE `order_by` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_lines`
--

DROP TABLE IF EXISTS `order_lines`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_lines` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `order_id` int unsigned NOT NULL,
  `variety_id` int unsigned NOT NULL,
  `length_id` int unsigned NOT NULL,
  `order_by_id` int unsigned DEFAULT NULL,
  `stems` int unsigned NOT NULL,
  `selling_price` decimal(12,4) NOT NULL DEFAULT '0.0000',
  `remarks` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_ol_order` (`order_id`),
  KEY `fk_ol_var` (`variety_id`),
  KEY `fk_ol_len` (`length_id`),
  KEY `fk_ol_by` (`order_by_id`),
  CONSTRAINT `fk_ol_by` FOREIGN KEY (`order_by_id`) REFERENCES `order_by` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_ol_len` FOREIGN KEY (`length_id`) REFERENCES `lengths` (`id`),
  CONSTRAINT `fk_ol_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ol_var` FOREIGN KEY (`variety_id`) REFERENCES `varieties` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_lines`
--

LOCK TABLES `order_lines` WRITE;
/*!40000 ALTER TABLE `order_lines` DISABLE KEYS */;
INSERT INTO `order_lines` VALUES (1,1,1,5,2,300,0.2000,'Test',1,'2026-10-29 10:31:39'),(2,2,1,3,2,300,0.1200,'Test',1,'2026-11-10 15:23:35'),(3,2,1,5,2,260,0.2000,'Test',1,'2026-11-10 15:24:48'),(4,3,1,1,2,500,1.2000,NULL,1,'2026-12-01 21:31:59'),(5,3,1,3,2,1000,1.3000,NULL,1,'2026-12-01 21:32:27'),(6,3,1,5,2,300,0.2231,NULL,1,'2026-12-01 21:32:45');
/*!40000 ALTER TABLE `order_lines` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `order_no` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `customer_id` int unsigned NOT NULL,
  `order_date` date NOT NULL,
  `departure_date` date NOT NULL,
  `box_type_id` int unsigned DEFAULT NULL,
  `shipping_agent_id` int unsigned DEFAULT NULL,
  `drop_point_id` int unsigned DEFAULT NULL,
  `currency_id` int unsigned NOT NULL,
  `exchange_rate` decimal(16,6) NOT NULL DEFAULT '1.000000',
  `stage` enum('draft','sourcing','confirmed','received','packing','invoiced','closed','cancelled') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'draft',
  `customer_ref` varchar(80) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `remarks` text COLLATE utf8mb4_unicode_ci,
  `sourcing_at` datetime DEFAULT NULL,
  `confirmed_at` datetime DEFAULT NULL,
  `received_at` datetime DEFAULT NULL,
  `packed_at` datetime DEFAULT NULL,
  `invoiced_at` datetime DEFAULT NULL,
  `closed_at` datetime DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` int unsigned DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_no` (`order_no`),
  KEY `idx_orders_stage` (`stage`,`departure_date`),
  KEY `idx_orders_customer` (`customer_id`,`order_date`),
  KEY `fk_o_box` (`box_type_id`),
  KEY `fk_o_agent` (`shipping_agent_id`),
  KEY `fk_o_drop` (`drop_point_id`),
  KEY `fk_o_cur` (`currency_id`),
  CONSTRAINT `fk_o_agent` FOREIGN KEY (`shipping_agent_id`) REFERENCES `shipping_agents` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_o_box` FOREIGN KEY (`box_type_id`) REFERENCES `box_types` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_o_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`),
  CONSTRAINT `fk_o_cust` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `fk_o_drop` FOREIGN KEY (`drop_point_id`) REFERENCES `drop_points` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES (1,'OD00001',1,'2026-10-29','2026-10-31',1,1,NULL,3,145.000000,'invoiced',NULL,NULL,'2026-10-29 10:34:50','2026-10-29 10:35:58','2026-10-29 10:36:36','2026-10-29 10:36:44','2026-10-29 10:42:30',NULL,1,'2026-10-29 10:23:49',1,'2026-10-29 10:42:30'),(2,'OD00002',1,'2026-11-10','2026-11-11',1,1,1,3,145.000000,'invoiced','1234','test','2026-11-10 15:25:06','2026-11-10 15:25:56','2026-11-10 15:26:25','2026-11-10 15:26:31','2026-11-10 15:27:18',NULL,1,'2026-11-10 15:21:09',1,'2026-11-10 15:27:18'),(3,'OD00003',1,'2026-12-01','2026-12-03',1,1,1,2,130.000000,'closed',NULL,'Test 3','2026-12-01 21:33:15','2026-12-01 21:35:21','2026-12-01 21:36:13','2026-12-01 21:36:23','2026-12-01 21:38:40','2026-12-01 22:09:37',1,'2026-12-01 21:29:28',1,'2026-12-01 22:09:37');
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `packing_lists`
--

DROP TABLE IF EXISTS `packing_lists`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `packing_lists` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `order_id` int unsigned NOT NULL,
  `packing_list_no` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `consignment_no` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `drop_point_id` int unsigned DEFAULT NULL,
  `awb_no` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `airline` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `flight_no` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `gross_weight_kg` decimal(10,2) DEFAULT NULL,
  `volume_weight_kg` decimal(10,2) DEFAULT NULL,
  `net_weight_kg` decimal(10,2) DEFAULT NULL,
  `arrival_date` date DEFAULT NULL,
  `arrival_note` varchar(150) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `status` enum('open','invoiced') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'open',
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_id` (`order_id`),
  UNIQUE KEY `packing_list_no` (`packing_list_no`),
  UNIQUE KEY `consignment_no` (`consignment_no`),
  KEY `fk_pl_drop` (`drop_point_id`),
  CONSTRAINT `fk_pl_drop` FOREIGN KEY (`drop_point_id`) REFERENCES `drop_points` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_pl_order` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `packing_lists`
--

LOCK TABLES `packing_lists` WRITE;
/*!40000 ALTER TABLE `packing_lists` DISABLE KEYS */;
INSERT INTO `packing_lists` VALUES (1,1,'PL260001','GL260001',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'invoiced',1,'2026-10-29 10:36:44'),(2,2,'PL260002','GL260002',1,NULL,NULL,NULL,NULL,NULL,30.00,NULL,NULL,NULL,'invoiced',1,'2026-11-10 15:26:31'),(3,3,'PL260003','GL260003',1,'465363','KQ','TY655',200.00,200.00,120.00,'2026-12-02','Wednesday Evening','Test 3','invoiced',1,'2026-12-01 21:36:23');
/*!40000 ALTER TABLE `packing_lists` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `product_categories`
--

DROP TABLE IF EXISTS `product_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product_categories` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `product_categories`
--

LOCK TABLES `product_categories` WRITE;
/*!40000 ALTER TABLE `product_categories` DISABLE KEYS */;
INSERT INTO `product_categories` VALUES (1,'T-Hybrid',1),(2,'Sprays',1);
/*!40000 ALTER TABLE `product_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_permissions`
--

DROP TABLE IF EXISTS `role_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_permissions` (
  `role_id` int unsigned NOT NULL,
  `permission` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`role_id`,`permission`),
  CONSTRAINT `fk_rp_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_permissions`
--

LOCK TABLES `role_permissions` WRITE;
/*!40000 ALTER TABLE `role_permissions` DISABLE KEYS */;
INSERT INTO `role_permissions` VALUES (2,'customers.create'),(2,'customers.edit'),(2,'customers.view'),(2,'dashboard.view'),(2,'exchange_rates.view'),(2,'farm_prices.edit'),(2,'farm_prices.view'),(2,'farm_records.edit'),(2,'farm_records.view'),(2,'farms.create'),(2,'farms.edit'),(2,'farms.view'),(2,'freight.create'),(2,'freight.edit'),(2,'freight.invoice'),(2,'freight.view'),(2,'invoices.view'),(2,'orders.confirm'),(2,'orders.create'),(2,'orders.delete'),(2,'orders.edit'),(2,'orders.invoice'),(2,'orders.pack'),(2,'orders.receive'),(2,'orders.view'),(2,'packing.edit'),(2,'packing.view'),(2,'reports.view'),(2,'selling_prices.edit'),(2,'selling_prices.view'),(2,'setup.edit'),(2,'setup.view'),(2,'shipping_agents.create'),(2,'shipping_agents.edit'),(2,'shipping_agents.view'),(2,'varieties.create'),(2,'varieties.edit'),(2,'varieties.view'),(3,'agent_payments.create'),(3,'agent_payments.delete'),(3,'agent_payments.edit'),(3,'agent_payments.view'),(3,'customer_payments.create'),(3,'customer_payments.delete'),(3,'customer_payments.edit'),(3,'customer_payments.view'),(3,'customers.view'),(3,'dashboard.view'),(3,'exchange_rates.edit'),(3,'exchange_rates.view'),(3,'expenses.create'),(3,'expenses.delete'),(3,'expenses.edit'),(3,'expenses.view'),(3,'farm_payments.create'),(3,'farm_payments.delete'),(3,'farm_payments.edit'),(3,'farm_payments.view'),(3,'farm_prices.view'),(3,'farm_records.edit'),(3,'farm_records.view'),(3,'farms.view'),(3,'freight.invoice'),(3,'freight.view'),(3,'invoices.view'),(3,'invoices.void'),(3,'orders.invoice'),(3,'orders.view'),(3,'other_costs.create'),(3,'other_costs.delete'),(3,'other_costs.edit'),(3,'other_costs.view'),(3,'other_sales.create'),(3,'other_sales.delete'),(3,'other_sales.edit'),(3,'other_sales.view'),(3,'packing.view'),(3,'reports.financial'),(3,'reports.view'),(3,'selling_prices.view'),(3,'setup.view'),(3,'shipping_agents.view'),(3,'statements.view'),(3,'varieties.view'),(4,'customers.view'),(4,'dashboard.view'),(4,'exchange_rates.view'),(4,'farm_prices.view'),(4,'farm_records.view'),(4,'farms.view'),(4,'freight.view'),(4,'invoices.view'),(4,'orders.view'),(4,'packing.view'),(4,'reports.view'),(4,'selling_prices.view'),(4,'shipping_agents.view'),(4,'varieties.view');
/*!40000 ALTER TABLE `role_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_super` tinyint(1) NOT NULL DEFAULT '0',
  `is_system` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (1,'Administrator','Full access to everything',1,1,'2026-10-28 11:07:02'),(2,'Operations Manager','Runs the order pipeline, freight and master data',0,1,'2026-10-28 11:07:02'),(3,'Accountant','Payments, costs, expenses, statements and reports',0,1,'2026-10-28 11:07:02'),(4,'Viewer','Read-only access',0,1,'2026-10-28 11:07:02');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `selling_prices`
--

DROP TABLE IF EXISTS `selling_prices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `selling_prices` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `variety_id` int unsigned NOT NULL,
  `length_id` int unsigned NOT NULL,
  `price` decimal(12,4) NOT NULL,
  `currency_id` int unsigned NOT NULL,
  `updated_by` int unsigned DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_sp` (`variety_id`,`length_id`),
  KEY `fk_sp_len` (`length_id`),
  KEY `fk_sp_cur` (`currency_id`),
  CONSTRAINT `fk_sp_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`),
  CONSTRAINT `fk_sp_len` FOREIGN KEY (`length_id`) REFERENCES `lengths` (`id`),
  CONSTRAINT `fk_sp_var` FOREIGN KEY (`variety_id`) REFERENCES `varieties` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `selling_prices`
--

LOCK TABLES `selling_prices` WRITE;
/*!40000 ALTER TABLE `selling_prices` DISABLE KEYS */;
INSERT INTO `selling_prices` VALUES (1,1,5,0.2000,3,1,'2026-10-29 11:48:53');
/*!40000 ALTER TABLE `selling_prices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sequences`
--

DROP TABLE IF EXISTS `sequences`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sequences` (
  `name` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `period` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  `next_value` int unsigned NOT NULL DEFAULT '1',
  PRIMARY KEY (`name`,`period`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sequences`
--

LOCK TABLES `sequences` WRITE;
/*!40000 ALTER TABLE `sequences` DISABLE KEYS */;
INSERT INTO `sequences` VALUES ('freight','26',2),('invoice','26',8),('order','',4),('packing','26',4);
/*!40000 ALTER TABLE `sequences` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `settings`
--

DROP TABLE IF EXISTS `settings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `settings` (
  `key` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` text COLLATE utf8mb4_unicode_ci,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `settings`
--

LOCK TABLES `settings` WRITE;
/*!40000 ALTER TABLE `settings` DISABLE KEYS */;
INSERT INTO `settings` VALUES ('base_currency','KES','2026-10-28 11:07:02'),('company_address','P.O. Box 190-00515, Nairobi, Kenya','2026-11-10 07:35:46'),('company_email','magnateflowers@gmail.com','2026-11-10 07:35:46'),('company_email2','sales@magnateflowers.com','2026-11-10 07:35:46'),('company_name','Magnate Flowers Limited','2026-10-28 11:07:02'),('company_phone','+254 722 777 051','2026-11-10 07:35:46'),('company_pin','','2026-11-10 07:35:46'),('company_tagline','Fresh-cut flower exporters','2026-10-28 11:07:02'),('company_website','www.magnateflowers.com','2026-11-10 07:35:46'),('default_origin','NBO','2026-10-28 11:07:02'),('doc_accent','#BE185D','2026-10-28 11:07:02'),('invoice_terms','All invoices to be paid before the day of shipping.','2026-10-28 11:07:02'),('kg_per_box','15','2026-11-10 07:35:46'),('origin_declaration','The exporter of the products covered by this document declares that, except where otherwise clearly indicated, these products are of Kenyan preferential origin.','2026-10-28 11:07:02'),('volumetric_divisor','6000','2026-10-28 11:07:02');
/*!40000 ALTER TABLE `settings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `shipping_agents`
--

DROP TABLE IF EXISTS `shipping_agents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `shipping_agents` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `contact_person` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(190) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `currency_id` int unsigned DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  KEY `fk_agent_cur` (`currency_id`),
  CONSTRAINT `fk_agent_cur` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `shipping_agents`
--

LOCK TABLES `shipping_agents` WRITE;
/*!40000 ALTER TABLE `shipping_agents` DISABLE KEYS */;
INSERT INTO `shipping_agents` VALUES (1,'KN','DOUGLAS MUNGAI','dikeidaggy@gmail.com','+254184258753',2,1);
/*!40000 ALTER TABLE `shipping_agents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_permissions`
--

DROP TABLE IF EXISTS `user_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_permissions` (
  `user_id` int unsigned NOT NULL,
  `permission` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `allow` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`user_id`,`permission`),
  CONSTRAINT `fk_up_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_permissions`
--

LOCK TABLES `user_permissions` WRITE;
/*!40000 ALTER TABLE `user_permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `full_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `username` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(190) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `job_title` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role_id` int unsigned NOT NULL,
  `avatar` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `theme` enum('light','dark','auto') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'auto',
  `status` enum('active','inactive') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'active',
  `must_change_password` tinyint(1) NOT NULL DEFAULT '0',
  `last_login_at` datetime DEFAULT NULL,
  `password_changed_at` datetime DEFAULT NULL,
  `created_by` int unsigned DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `email` (`email`),
  KEY `fk_users_role` (`role_id`),
  CONSTRAINT `fk_users_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'Bisoft Dev','bisoft','bisoftsystemsltd@gmail.com',NULL,NULL,'$2y$10$c98jADI46GGGJwAco4OSBORBu3MScPbK7LWgWZKnKQxNsvPwOq29m',1,NULL,'light','active',0,'2026-12-01 22:21:11','2026-10-28 11:07:56',NULL,'2026-10-28 11:07:56','2026-12-01 22:21:11'),(2,'Alphaxard','alpha','timcatech@gmail.com','0711235022','Dev','$2y$10$ok6Qm9iG8UOoYyoHcNafMukT7W.vRZtDQA3WOw4kS9UVRF9q7tlLK',1,NULL,'light','active',0,'2026-10-29 11:13:11',NULL,1,'2026-10-29 09:17:49','2026-10-29 11:31:51'),(3,'Magnate','magnate','info@magnateflowers.com','+254184258753','Director','$2y$10$gWKu4BAX7vP3WrtpZMDyd.Uqs1MyNmnf5bPNVNbNqMupZcxtOVcea',1,NULL,'auto','active',0,'2026-10-29 12:10:54','2026-10-29 12:10:08',1,'2026-10-29 11:50:20','2026-10-29 12:10:54');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `varieties`
--

DROP TABLE IF EXISTS `varieties`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `varieties` (
  `id` int unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category_id` int unsigned DEFAULT NULL,
  `colour` varchar(60) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `image` varchar(190) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  KEY `fk_var_cat` (`category_id`),
  CONSTRAINT `fk_var_cat` FOREIGN KEY (`category_id`) REFERENCES `product_categories` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `varieties`
--

LOCK TABLES `varieties` WRITE;
/*!40000 ALTER TABLE `varieties` DISABLE KEYS */;
INSERT INTO `varieties` VALUES (1,'Abeba',2,'Gold','v_17ab0f9e11946d99.jpg',1);
/*!40000 ALTER TABLE `varieties` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-06 21:45:09
