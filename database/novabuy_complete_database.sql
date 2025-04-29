-- NovaBuy Complete Standalone Database Schema & Curated Seed Export
-- Database: `ccc`
-- Compatible with: XAMPP MariaDB / MySQL & phpMyAdmin import
--
-- Contains:
--   1. CREATE DATABASE IF NOT EXISTS `ccc` + DROP/CREATE TABLE for all 26 tables
--   2. Clean Admin Roles & Logins, 1 Checkout-Ready Sample Customer & Address
--   3. 8 Catalog Attributes, 15 Structured Categories, 56 Home & Living Products
--   4. 448 Product Attribute Values & 117 Clean Studio Media Gallery Rows
--   5. Primary Keys, Unique Keys, Indexes, AUTO_INCREMENT values, and Foreign Keys

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET FOREIGN_KEY_CHECKS = 0;
START TRANSACTION;
SET time_zone = "+00:00";
SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS `ccc` CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `ccc`;

-- ---------------------------------------------------------------------------
-- 1. Drop & Create All 26 Tables (Exact `ccc` Schema)
-- ---------------------------------------------------------------------------

DROP TABLE IF EXISTS `ticket_comment`;
DROP TABLE IF EXISTS `ticket`;
DROP TABLE IF EXISTS `system_config`;
DROP TABLE IF EXISTS `registrations`;
DROP TABLE IF EXISTS `order_shipment_type`;
DROP TABLE IF EXISTS `order_shipment`;
DROP TABLE IF EXISTS `order_payment`;
DROP TABLE IF EXISTS `order_item`;
DROP TABLE IF EXISTS `order_invoice`;
DROP TABLE IF EXISTS `order_address`;
DROP TABLE IF EXISTS `order`;
DROP TABLE IF EXISTS `event`;
DROP TABLE IF EXISTS `customer_address`;
DROP TABLE IF EXISTS `customer`;
DROP TABLE IF EXISTS `cms_page`;
DROP TABLE IF EXISTS `cms_block`;
DROP TABLE IF EXISTS `catalog_product_attribute`;
DROP TABLE IF EXISTS `catalog_product`;
DROP TABLE IF EXISTS `catalog_media_gallery`;
DROP TABLE IF EXISTS `catalog_category`;
DROP TABLE IF EXISTS `catalog_attribute`;
DROP TABLE IF EXISTS `cart_item`;
DROP TABLE IF EXISTS `cart_address`;
DROP TABLE IF EXISTS `cart`;
DROP TABLE IF EXISTS `admin_user`;
DROP TABLE IF EXISTS `admin_role`;

CREATE TABLE `admin_role` (
  `role_id` int(11) NOT NULL,
  `role_name` varchar(100) NOT NULL,
  `permissions` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`permissions`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `admin_user` (
  `admin_id` int(11) NOT NULL,
  `username` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `role_id` int(20) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `cart` (
  `cart_id` int(11) NOT NULL,
  `customer_id` int(11) DEFAULT NULL,
  `total_amount` decimal(10,2) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `coupon_code` text NOT NULL,
  `coupon_discount` text NOT NULL,
  `email` varchar(50) NOT NULL,
  `shipping_method` varchar(20) NOT NULL,
  `shipping_amount` int(10) NOT NULL,
  `payment_method` varchar(20) NOT NULL,
  `is_active` int(10) NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `cart_address` (
  `address_id` int(11) NOT NULL,
  `cart_id` int(11) NOT NULL,
  `fname` varchar(50) NOT NULL,
  `lname` varchar(50) NOT NULL,
  `street` varchar(255) NOT NULL,
  `city` varchar(100) NOT NULL,
  `region` varchar(100) NOT NULL,
  `country` varchar(100) NOT NULL,
  `zipcode` varchar(20) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `typeofaddress` varchar(20) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `cart_item` (
  `item_id` int(11) NOT NULL,
  `cart_id` int(11) DEFAULT NULL,
  `product_id` int(11) DEFAULT NULL,
  `product_quantity` int(11) DEFAULT NULL,
  `price` int(11) DEFAULT NULL,
  `sub_total` int(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `catalog_attribute` (
  `attribute_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `type` enum('text','number','date','boolean') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `catalog_category` (
  `category_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `parent_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `catalog_media_gallery` (
  `media_id` int(11) NOT NULL,
  `product_id` int(11) DEFAULT NULL,
  `file_path` varchar(255) NOT NULL,
  `type` enum('image','video','document') NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `default_img` int(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `catalog_product` (
  `product_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `sku` varchar(50) NOT NULL,
  `price` decimal(10,2) NOT NULL,
  `stock_quantity` int(11) DEFAULT 0,
  `category_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `catalog_product_attribute` (
  `value_id` int(11) NOT NULL,
  `attribute_id` int(11) DEFAULT NULL,
  `product_id` int(11) NOT NULL,
  `value` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `cms_block` (
  `block_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `content` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `cms_page` (
  `page_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `content` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `customer` (
  `customer_id` int(11) NOT NULL,
  `first_name` varchar(255) NOT NULL,
  `last_name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `password` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `customer_address` (
  `address_id` int(11) NOT NULL,
  `customer_id` int(11) DEFAULT NULL,
  `street` varchar(255) NOT NULL,
  `city` varchar(100) NOT NULL,
  `state` varchar(100) NOT NULL,
  `zip_code` varchar(20) NOT NULL,
  `country` varchar(100) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `phone_number` bigint(255) NOT NULL,
  `address_type` varchar(10) NOT NULL,
  `default_address` int(2) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `event` (
  `event_id` int(11) NOT NULL,
  `title` varchar(30) NOT NULL,
  `description` varchar(100) NOT NULL,
  `date` varchar(40) NOT NULL,
  `location` varchar(40) NOT NULL,
  `capacity` int(40) NOT NULL,
  `created_by` int(40) NOT NULL,
  `created_date` varchar(40) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `order` (
  `order_id` int(11) NOT NULL,
  `customer_id` int(11) DEFAULT NULL,
  `total_amount` decimal(10,2) NOT NULL,
  `order_status` enum('pending','shipped','delivered','cancelled') NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `coupon_code` varchar(50) DEFAULT NULL,
  `coupon_discount` decimal(10,2) DEFAULT 0.00,
  `email` varchar(255) NOT NULL,
  `shipping_method` varchar(50) NOT NULL,
  `shipping_amount` decimal(10,2) NOT NULL DEFAULT 0.00,
  `payment_method` varchar(50) NOT NULL,
  `order_ip` varchar(50) NOT NULL,
  `order_number` int(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `order_address` (
  `address_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `fname` varchar(255) NOT NULL,
  `lname` varchar(255) NOT NULL,
  `street` text NOT NULL,
  `city` varchar(100) NOT NULL,
  `region` varchar(100) NOT NULL,
  `country` varchar(100) NOT NULL,
  `zipcode` varchar(20) NOT NULL,
  `phone` varchar(20) NOT NULL,
  `typeofaddress` enum('billing','shipping') NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `order_invoice` (
  `invoice_id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `invoice_date` timestamp NOT NULL DEFAULT current_timestamp(),
  `total` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `order_item` (
  `item_id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `product_quantity` int(11) NOT NULL DEFAULT 1,
  `price` decimal(10,2) NOT NULL,
  `sub_total` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `order_payment` (
  `payment_id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `amount` decimal(10,2) NOT NULL,
  `payment_method` varchar(50) NOT NULL,
  `status` enum('pending','completed','failed','refund') NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `transaction_id` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `order_shipment` (
  `shipment_id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `shipment_date` timestamp NOT NULL DEFAULT current_timestamp(),
  `tracking_number` varchar(255) DEFAULT NULL,
  `carrier` varchar(100) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `order_shipment_type` (
  `shipment_type_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `registrations` (
  `reg_id` int(10) NOT NULL,
  `user_id` int(10) NOT NULL,
  `event_id` int(10) NOT NULL,
  `status` varchar(10) NOT NULL,
  `registered_at` date NOT NULL,
  `updated_at` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `system_config` (
  `config_id` int(11) NOT NULL,
  `config_key` varchar(255) NOT NULL,
  `config_value` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `ticket` (
  `ticket_id` int(11) NOT NULL,
  `title` varchar(300) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE `ticket_comment` (
  `comment_id` int(11) NOT NULL,
  `ticket_id` int(11) NOT NULL,
  `parent_id` int(11) DEFAULT NULL,
  `comment` varchar(250) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `is_complete` int(20) NOT NULL DEFAULT 0,
  `level` int(5) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ---------------------------------------------------------------------------
-- 2. Admin Roles & Clean Admin Logins
-- ---------------------------------------------------------------------------
INSERT INTO `admin_role` (`role_id`, `role_name`, `permissions`) VALUES
(1, 'Super Admin', '{\n  "menu": ["category",\n   \n    "product",\n    "order",\n    "customer","event","replay"\n  ]\n}'),
(2, 'admin', '{\n  "menu": [\n    "category",\n    "product",\n    "customer","replay"\n  ]\n}');

INSERT INTO `admin_user` (`admin_id`, `username`, `password_hash`, `email`, `role_id`, `created_at`, `updated_at`) VALUES
(1, 'viraj', 'viraj123', 'viraj@gmail.com', 1, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(2, 'viraj_patel', 'viraj123', 'viraj2204@gmail.com', 1, '2026-12-05 10:00:00', '2026-12-05 10:00:00');

-- ---------------------------------------------------------------------------
-- 3. Clean Sample Customer & Checkout-Ready Address
-- ---------------------------------------------------------------------------
INSERT INTO `customer` (`customer_id`, `first_name`, `last_name`, `email`, `phone`, `created_at`, `updated_at`, `password`) VALUES
(1, 'Viraj', 'Patel', 'patelviraj2204@gmail.com', '6354430999', '2026-12-05 10:00:00', '2026-12-05 10:00:00', 'Viraj@123');

INSERT INTO `customer_address` (`address_id`, `customer_id`, `street`, `city`, `state`, `zip_code`, `country`, `created_at`, `phone_number`, `address_type`, `default_address`) VALUES
(1, 1, '14 Sindhu Bhavan Road, Bodakdev', 'Ahmedabad', 'Gujarat', '380054', 'India', '2026-12-05 10:00:00', 6354430999, 'Home', 1);

-- ---------------------------------------------------------------------------
-- 4. Catalog Attribute Schema (Exact 8 attributes)
-- ---------------------------------------------------------------------------
INSERT INTO `catalog_attribute` (`attribute_id`, `name`, `type`) VALUES
(1, 'color', 'text'),
(2, 'weight', 'number'),
(3, 'size', 'text'),
(4, 'brand', 'text'),
(5, 'warranty', 'number'),
(6, 'material', 'text'),
(7, 'made In', 'text'),
(8, 'Manufacturing Date', 'date');

-- ---------------------------------------------------------------------------
-- 5. Clean 15-Category Architecture (1 Root + 4 Rooms + 10 Curated Collections)
-- ---------------------------------------------------------------------------
INSERT INTO `catalog_category` (`category_id`, `name`, `description`, `parent_id`, `created_at`, `updated_at`) VALUES
(1, 'All Categories', 'Complete architectural furniture and home living collection.', NULL, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(2, 'Living Room', 'Sculptural seating, convertible sofa beds, and stone or hardwood centerpiece tables.', 1, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(3, 'Bedroom', 'Architectural platform beds and organized hinged or sliding wardrobe systems.', 1, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(4, 'Dining & Kitchen', 'Joinery-led dining ensembles and modular pantry cabinetry for everyday hosting.', 1, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(5, 'Home Office', 'Ergonomic task and executive seating engineered for all-day posture support.', 1, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(6, 'Modular Sofas', 'Deep-seated corner sectionals and flexible modular sofas tailored to modern lounges.', 2, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(7, 'Sofa Beds', 'Dual-purpose sleeper sofas with smooth fold-out decks for compact homes and guests.', 2, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(8, 'Coffee Tables', 'Carved marble, travertine, and fluted walnut coffee and side tables.', 2, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(9, 'Lounge Chairs', 'Textural boucle and hand-woven cane accent armchairs for reading corners.', 2, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(10, 'King & Queen Beds', 'Upholstered linen and solid teak slat platform beds built on rigid hardwood frames.', 3, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(11, 'Sliding Wardrobes', 'Flush-track sliding wardrobes with mirrored fronts and soft-close steel hardware.', 3, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(12, 'Hinged Wardrobes', 'Classic four-door and three-door hinged wardrobes with generous hanging and shelf bays.', 3, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(13, 'Dining Sets', 'Solid-wood dining tables and upholstered dining chairs scaled for family meals.', 4, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(14, 'Kitchen Storage', 'Tall pantry cabinets and multi-door kitchen dressers with adjustable shelving.', 4, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(15, 'Office Chairs', 'Breathable mesh task chairs and leather executive seating with synchronized tilt.', 5, '2026-12-05 10:00:00', '2026-12-05 10:00:00');

-- ---------------------------------------------------------------------------
-- 6. 56 Curated Boutique Home & Living Products
-- ---------------------------------------------------------------------------
INSERT INTO `catalog_product` (`product_id`, `name`, `description`, `sku`, `price`, `stock_quantity`, `category_id`, `created_at`, `updated_at`) VALUES
(1, 'Solvay Ivory L-Shape Sectional Sofa', 'Wrapped in textured ivory performance linen over a kiln-dried hardwood chassis, the Solvay sectional pairs deep feather-wrapped seat cushions with a generous right-facing chaise. Concealed steel interlocking clips keep every module firmly aligned while tapered ash legs lend an airy profile to open living rooms.', 'NV-MOD-001', 84999.00, 14, 6, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(2, 'Kanso Terracotta Modular Corner Sofa', 'Engineered for relaxed architectural lounging, the Kanso corner sofa features warm terracotta chenille upholstery and low shelter arms. Multi-density memory foam cushions hold their crisp tailored edge through daily family gatherings.', 'NV-MOD-002', 78500.00, 12, 6, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(3, 'Vespera Emerald Velvet Sofa Bed', 'Transition effortlessly from daytime seating to overnight comfort with the Vespera tufted emerald velvet sleeper. A precision counterbalanced steel mechanism unfolds into a flat supportive bed in seconds without removing the seat cushions.', 'NV-SBD-001', 54999.00, 18, 7, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(4, 'Atelier Nero Plinth Marble Coffee Table', 'Cut from honed veined marble atop a recessed solid plinth base, the Atelier Plinth table grounds living spaces with natural stone weight and quiet gallery geometry. Each slab is sealed with a matte stain-resistant finish for everyday hospitality.', 'NV-CFT-001', 38999.00, 16, 8, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(5, 'Brampton Fluted Walnut Pedestal Coffee Table', 'Hand-turned solid walnut slats wrap twin sculptural pedestal columns beneath a bullnose oval tabletop. The Brampton table softens linear sofas while offering generous surface area for coffee trays and art monographs.', 'NV-CFT-002', 32499.00, 19, 8, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(6, 'Hollis Ivory Boucle Walnut Lounge Chair', 'Curved solid American walnut armrests cradle deep cream boucle cushions in a mid-century silhouette made for conversation corners. Subtle brass bracket accents catch natural window light without overpowering calm interiors.', 'NV-LCH-001', 28999.00, 22, 9, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(7, 'Kanso Mid-Century Teak & Cane Armchair', 'Crafted from seasoned Burmese teak with breathable hand-woven rattan cane panels, the Kanso lounge chair brings tropical modernism indoors. Angled spindle legs and a gently pitched backrest invite long afternoon reading.', 'NV-LCH-002', 24999.00, 20, 9, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(8, 'Solvay Oatmeal Linen King Platform Bed', 'Framed by a softly padded winged headboard in oatmeal Belgian linen, the Solvay king platform bed delivers hotel-calm acoustics and back support. Heavy-duty center rails and closely spaced beech slats support any mattress without box springs.', 'NV-BED-001', 69999.00, 15, 10, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(9, 'Brampton Solid Teak Slat King Bed', 'Minimalist Japanese joinery meets warm golden teak grain in this low-profile king platform bed. Its slatted spindle headboard allows airflow around pillows while keeping visual weight grounded and serene.', 'NV-BED-002', 64500.00, 17, 10, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(10, 'Atelier Charcoal 3-Door Sliding Wardrobe', 'Equipped with silent aluminum glide tracks and anodized charcoal fluted panels, this three-door sliding wardrobe maximizes floor space in contemporary bedrooms. Inside, adjustable double hanging rods and soft-close accessory drawers keep garments organized.', 'NV-SWD-001', 62999.00, 10, 11, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(11, 'Brampton Natural Oak 4-Door Hinged Wardrobe', 'Finished in matte European oak laminate with crisp vertical finger-pull profiles, the Brampton four-door wardrobe offers unobstructed full-bay access. Dual hanging zones, top luggage shelves, and lockable valet drawers cover multi-season storage.', 'NV-HWD-001', 54499.00, 13, 12, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(12, 'Brampton 6-Seater Walnut & Cream Dining Set', 'Anchor everyday dinners around a solid-wood walnut tabletop paired with six ergonomic curved-back chairs in cream upholstery. Mortise-and-tenon corner blocks ensure zero wobble across years of family hosting.', 'NV-DIN-001', 58999.00, 11, 13, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(13, 'Vespera Walnut & Linen 4-Chair Dining Pairing', 'Compact yet welcoming, this four-person dining ensemble matches a beveled walnut table with cushioned linen seating. Ideal for apartment dining alcoves seeking warm timber character.', 'NV-DIN-002', 42999.00, 16, 13, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(14, 'Atelier Nord Tall Dual-Tone Pantry Cabinet', 'Combining crisp matte-white doors with warm walnut drawer fronts and open appliance cubbies, this six-door kitchen pantry turns vertical walls into high-capacity prep storage. Moisture-resistant edge banding stands up cleanly to busy kitchens.', 'NV-KST-001', 34999.00, 21, 14, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(15, 'Hollis Kos Mesh Ergonomic Task Chair', 'Engineered with breathable Korean elastomeric mesh, dynamic lumbar tension control, and 4D height-adjustable armrests for eight-hour desk focus. A die-cast aluminum five-star base and synchronized lockable recline keep posture aligned effortlessly.', 'NV-OFC-001', 21999.00, 28, 15, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(16, 'Hollis Jalsa High-Back Executive Office Chair', 'Tailored in supple charcoal upholstery with ribbed bolster stitching and a tall contoured headrest, the Jalsa chair brings boardroom poise to home studios. Quiet PU casters glide smoothly across both hardwood and woven rugs.', 'NV-OFC-002', 26999.00, 24, 15, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(17, 'Hollis Cognac Top-Grain Leather 3-Seater Sofa', 'Hand-upholstered in full-aniline cognac leather that develops a rich warm patina over time, this low-slung three-seater anchors loft and heritage rooms alike. Solid oak dowel legs support pocket-spring seat cores for enduring bounce.', 'NV-MOD-003', 96999.00, 9, 6, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(18, 'Vespera Sculpted Charcoal Modular Curve Sofa', 'Organic curved bolsters define the Vespera sculptural sofa, finished in charcoal boucle wool for cozy tactile depth. Deep pocketed foam layers deliver cloud-like sink without losing architectural poise.', 'NV-MOD-004', 89999.00, 11, 6, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(19, 'Atelier Cloud Ivory Reversible Chaise Sectional', 'A generous four-seat layout with a reversible ottoman module adapts gracefully when moving or rearranging rooms. Removable zipped cushion covers simplify seasonal spot cleaning.', 'NV-MOD-005', 79500.00, 13, 6, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(20, 'Solvay Amber Velvet Twin-Chaise Pit Sofa', 'Deep amber molded foam modules form a sociable conversation pit suitable for media rooms and large family lounges. Heavy-gauge sinuous springs distribute weight evenly across every seat.', 'NV-MOD-006', 104999.00, 7, 6, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(21, 'Solvay Compact Ivory Click-Clack Sofa Bed', 'Built for city studios, this three-position click-clack sofa flattens smoothly into a firm twin-plus sleeper. Solid beechwood feet and tailored piped seams elevate it beyond standard guest futons.', 'NV-SBD-002', 44999.00, 20, 7, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(22, 'Kanso Terracotta Lounge Pull-Out Sleeper', 'Pull-out trundle runners tuck seamlessly beneath a broad terracotta modular bench, revealing a supportive pocketed guest mattress whenever visitors arrive. Side magazine pockets hold remotes and reading glasses.', 'NV-SBD-003', 59999.00, 14, 7, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(23, 'Vespera Forest Velvet Corner Sleeper Bed', 'Deep forest velvet wraps a clever storage chaise alongside a full queen pull-out sleeping platform. Hidden under-chaise gas struts lift effortlessly to stow extra quilts and pillows.', 'NV-SBD-004', 66999.00, 12, 7, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(24, 'Atelier Nord Slate Wool Daybed & Trundle', 'Tailored bolster pillows bookend a deep upholstered daybed clad in charcoal woven wool blend. Ideal for dual-use guest studies that demand sharp daytime proportions.', 'NV-SBD-005', 51499.00, 15, 7, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(25, 'Kanso Carved Travertine & Oak Side Table', 'Porous Roman-toned travertine rests upon interlocked white oak ribs to create a crisp drum-style accent table. Perfectly scaled beside armchairs or low sectionals for drinks and bedside lamps.', 'NV-CFT-003', 18999.00, 26, 8, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(26, 'Vespera Round Carrara & Walnut Center Table', 'A chamfered Carrara marble top crowns a sculpted cross-grain walnut base for balanced lightness in compact lounges. Protective felt glides keep marble tiles and wood parquet scratch-free.', 'NV-CFT-004', 29499.00, 17, 8, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(27, 'Solvay Two-Tier Acacia & Matte Black Table', 'Engineered with a warm solid acacia deck and an offset lower gallery shelf, the Solvay table organizes books and woven baskets below a clean entertaining surface. Powder-coated steel rails add subtle industrial crispness.', 'NV-CFT-005', 22999.00, 23, 8, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(28, 'Hollis Nesting Marble & Brushed Brass Tables', 'Two staggered heights slide neatly over one another or spread apart across larger sectionals during gatherings. Natural stone veining ensures every pair is completely one of a kind.', 'NV-CFT-006', 34499.00, 14, 8, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(29, 'Solvay Curated Cloud Boucle Accent Chair', 'Plump lumbar cushioning and flared espresso timber legs give this compact accent chair effortless visual warmth. Upholstered in durable cream boucle tested for high-traffic living rooms.', 'NV-LCH-003', 26999.00, 19, 9, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(30, 'Brampton Teak Woven Cane Lounge Rocker', 'Hand-laced natural rattan back webbing keeps air circulating while a contoured lumbar cushion supports upright reading. Smooth solid-teak rockers feature felt floor strips for quiet motion.', 'NV-LCH-004', 27499.00, 16, 9, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(31, 'Atelier Nord Low-Slung Club Armchair', 'Architectural timber rails frame wide sling-style cream seat cushions for relaxed weekend lounging. Works handsomely in paired living-room arrangements flanking a fireplace or console.', 'NV-LCH-005', 31999.00, 15, 9, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(32, 'Atelier Queen Upholstered Pebble Linen Bed', 'Scaled gracefully for secondary bedrooms and city apartments, this queen platform bed features rounded corner joinery that protects shins in tighter walk paths. Deep woven linen upholstery removes easily for dry cleaning.', 'NV-BED-003', 56999.00, 18, 10, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(33, 'Kanso Kyoto Teak Hydraulic Storage King Bed', 'Concealed beneath a warm slatted teak platform, dual hydraulic lift pistons open a full-compartment bed box for suitcases and winter duvets. Dust-proof MDF floor panels protect stored linens year-round.', 'NV-BED-004', 76999.00, 12, 10, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(34, 'Vespera Fluted Headboard Oatmeal King Bed', 'Vertical channel quilting along the generous headboard lends quiet boutique-hotel texture to master suites. Steel corner brackets tie into solid oak side rails for rock-solid silence.', 'NV-BED-005', 72999.00, 11, 10, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(35, 'Hollis Craftsman Teak Queen Slat Bed', 'Clean bevel edges and mortise-pegged corner posts celebrate honest hardwood carpentry at queen dimensions. Hand-rubbed natural oil protects the golden teak luster from humidity.', 'NV-BED-006', 54999.00, 20, 10, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(36, 'Vespera Onyx Full-Mirror 2-Door Sliding Wardrobe', 'A full-height shatter-backed dressing mirror pairs with matte black sliding panels to bounce daylight deeper into dressing rooms. Heavy-duty ball-bearing rollers ensure fingertip glide even when doors carry full-length glass.', 'NV-SWD-002', 49999.00, 14, 11, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(37, 'Solvay Obsidian Glass-Trim Sliding Wardrobe', 'Refined smoked glass inserts break up matte onyx door panels for an architectural wardrobe facade. Modular interior dividers separate folded knits from tailored jackets cleanly.', 'NV-SWD-003', 56499.00, 12, 11, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(38, 'Atelier Nord Charcoal Trio Architectural Closet', 'Three wide fluted charcoal bays span generous wall widths with zero swing clearance needed alongside queen or king beds. Integrated top cornice lighting channels accommodate LED wardrobe strips.', 'NV-SWD-004', 68999.00, 9, 11, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(39, 'Kanso Matte Black Studio Mirror Slider', 'Designed specifically for urban master suites, this compact two-door sliding cabinet packs a dedicated shoe rack, belt pull-out, and mirrored dressing face into a slim footprint.', 'NV-SWD-005', 45999.00, 16, 11, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(40, 'Brampton Organza Oak 4-Door Wardrobe with Drawers', 'Four soft-close European hinged doors reveal dual steel garment rods, six deep sweater cubbies, and two smooth lower linen drawers. Warm oak grain brightens bedrooms while concealing seasonal clutter.', 'NV-HWD-002', 58999.00, 14, 12, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(41, 'Atelier Nord Compact 3-Door Oak Hinged Closet', 'Ideal for guest bedrooms or children suites, this three-door hinged oak cabinet blends full-height coat hanging with stacked shelving. Concealed 110-degree hinges keep external lines minimal and crisp.', 'NV-HWD-003', 42999.00, 18, 12, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(42, 'Solvay Nordic Oak Valet Armoire', 'Tall vertical proportions house an internal dressing mirror, padded jewelry organizer tray, and sturdy coat rod behind twin flush-fitted oak doors. Raised floor plinth prevents dust traps along baseboards.', 'NV-HWD-004', 47499.00, 15, 12, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(43, 'Hollis Heritage 4-Door Master Suite Wardrobe', 'Double-compartment width accommodates two full wardrobes comfortably under one clean continuous walnut-oak veneer canopy. Heavy-duty nickel brackets support winter overcoats without bowing.', 'NV-HWD-005', 64999.00, 10, 12, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(44, 'Brampton 8-Seater Banquet Walnut Dining Set', 'Built for Sunday family feasts, an extended plank-style walnut table anchors eight curved cream dining chairs with sculpted lumbar support. Scratch-resistant satin lacquer wipes clean easily after festive meals.', 'NV-DIN-003', 74999.00, 8, 13, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(45, 'Kanso Curved Back Walnut Dining Chair Pair', 'Offered as a complementary set of two sculpted walnut dining chairs cushioned in wipeable cream fabric. Designed to pair seamlessly with existing rectangle or round timber tables.', 'NV-DIN-004', 18499.00, 32, 13, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(46, 'Solvay Apartment 4-Seater Walnut Bistro Set', 'Proportionally scaled for breakfast nooks and two-bedroom city apartments, featuring slender tapered legs that maximize under-table knee room. Soft curved chair backs tuck flush underneath the tabletop.', 'NV-DIN-005', 38999.00, 17, 13, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(47, 'Atelier Nord Grand Walnut Entertaining Table Set', 'Thick chamfered walnut rails and upholstered performance seating deliver relaxed fine-dining ergonomics from appetizer to espresso. Concealed steel stretchers prevent sag over time.', 'NV-DIN-006', 62999.00, 10, 13, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(48, 'Atelier Nord 6-Door Microwave & Pantry Hutch', 'A dedicated ventilated open counter deck houses microwaves or espresso machines cleanly between upper glass-free pantry doors and lower cookware cabinets. Twin walnut utility drawers keep cutlery neatly sorted.', 'NV-KST-002', 36999.00, 19, 14, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(49, 'Kanso Compact Matte White Kitchen Dresser', 'Clever interior spice tiers and deep cereal shelves fit effortlessly into narrower kitchen corridors without crowding doorways. Elevated polymer floor feet shield cabinetry from mopping moisture.', 'NV-KST-003', 28499.00, 22, 14, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(50, 'Brampton Walnut & Chalk Tall Larder Cabinet', 'Six concealed storage compartments with adjustable pegged shelves convert easily between dry-goods jars, pressure cookers, and dinnerware stacks. Satin black bar handles add comfortable grip.', 'NV-KST-004', 32999.00, 18, 14, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(51, 'Solvay Butler Crockery & Appliance Console', 'A recessed walnut backsplash framing the mid-level prep niche creates a stylish home coffee station alongside generous closed crockery cupboards. Smooth steel glides support fully loaded utensil drawers.', 'NV-KST-005', 31499.00, 20, 14, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(52, 'Vespera Double-Bay Modular Baker Pantry', 'Twin full-height storage columns flank a central microwave bay with cable routing grommets molded into the back panel. Durable melamine veneer resists heat marks and kitchen grease.', 'NV-KST-006', 39999.00, 14, 14, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(53, 'Atelier Nord Kos Grey Mesh Studio Chair', 'Cool slate breathable back mesh pairs with a thick waterfall molded seat cushion to reduce under-thigh pressure during deep creative sprints. Class-4 gas lift adjusts smoothly across all standard desk heights.', 'NV-OFC-003', 19999.00, 30, 15, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(54, 'Vespera Z407 High-Back Drafting & Study Chair', 'Sculpted dual-density upholstery and chrome architectural armrests deliver crisp mid-century elegance alongside full pneumatic tilt tension. Ideal for corner desks and client conference tables.', 'NV-OFC-004', 24499.00, 25, 15, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(55, 'Hollis Jalsa Tan Leatherette Executive Swivel', 'Soft walnut-toned upholstery meets polished aluminum base arms for executives seeking tactile warmth without losing lumbar precision. Built-in synchro-tilt locks securely in three upright or reclined angles.', 'NV-OFC-005', 28499.00, 18, 15, '2026-12-05 10:00:00', '2026-12-05 10:00:00'),
(56, 'Kanso Agile Knit Low-Back Work Chair', 'Lightweight and visually airy, this compact ergonomic task chair tucks cleanly under study desks in multipurpose living rooms. Smooth tension dial adapts effortlessly between seated postures.', 'NV-OFC-006', 16499.00, 34, 15, '2026-12-05 10:00:00', '2026-12-05 10:00:00');

-- ---------------------------------------------------------------------------
-- 7. Complete Product Attributes (All 8 Attributes x 56 Products = 448 Rows)
-- ---------------------------------------------------------------------------
INSERT INTO `catalog_product_attribute` (`value_id`, `attribute_id`, `product_id`, `value`) VALUES
(1, 1, 1, 'ivory'), (2, 2, 1, '78'), (3, 3, 1, '268 x 162 x 80 cm'), (4, 4, 1, 'Solvay Studio'), (5, 5, 1, '60'), (6, 6, 1, 'Kiln-Dried Ash & Performance Linen'), (7, 7, 1, 'India'), (8, 8, 1, '2026-09-12'),
(9, 1, 2, 'terracotta'), (10, 2, 2, '74'), (11, 3, 2, '254 x 156 x 78 cm'), (12, 4, 2, 'Kanso Living'), (13, 5, 2, '60'), (14, 6, 2, 'Solid Beech & Textured Chenille'), (15, 7, 2, 'India'), (16, 8, 2, '2026-09-18'),
(17, 1, 3, 'emerald'), (18, 2, 3, '64'), (19, 3, 3, '214 x 96 x 84 cm'), (20, 4, 3, 'Vespera Home'), (21, 5, 3, '36'), (22, 6, 3, 'Performance Velvet & Steel Frame'), (23, 7, 3, 'Italy'), (24, 8, 3, '2026-08-22'),
(25, 1, 4, 'charcoal'), (26, 2, 4, '56'), (27, 3, 4, '130 x 72 x 36 cm'), (28, 4, 4, 'Atelier Nord'), (29, 5, 4, '36'), (30, 6, 4, 'Honed Nero Marquina Marble'), (31, 7, 4, 'Italy'), (32, 8, 4, '2026-10-04'),
(33, 1, 5, 'walnut'), (34, 2, 5, '38'), (35, 3, 5, '138 x 68 x 38 cm'), (36, 4, 5, 'Brampton Oak'), (37, 5, 5, '36'), (38, 6, 5, 'Solid American Walnut'), (39, 7, 5, 'India'), (40, 8, 5, '2026-09-25'),
(41, 1, 6, 'cream'), (42, 2, 6, '22'), (43, 3, 6, '76 x 82 x 79 cm'), (44, 4, 6, 'Hollis & Co.'), (45, 5, 6, '36'), (46, 6, 6, 'Wool Boucle & Solid Walnut'), (47, 7, 6, 'Denmark'), (48, 8, 6, '2026-08-19'),
(49, 1, 7, 'teak'), (50, 2, 7, '19'), (51, 3, 7, '72 x 79 x 76 cm'), (52, 4, 7, 'Kanso Living'), (53, 5, 7, '36'), (54, 6, 7, 'Seasoned Teak & Natural Cane'), (55, 7, 7, 'India'), (56, 8, 7, '2026-09-02'),
(57, 1, 8, 'oatmeal'), (58, 2, 8, '92'), (59, 3, 8, '218 x 198 x 114 cm'), (60, 4, 8, 'Solvay Studio'), (61, 5, 8, '60'), (62, 6, 8, 'Belgian Linen & Engineered Beech'), (63, 7, 8, 'India'), (64, 8, 8, '2026-10-10'),
(65, 1, 9, 'teak'), (66, 2, 9, '96'), (67, 3, 9, '216 x 194 x 106 cm'), (68, 4, 9, 'Brampton Oak'), (69, 5, 9, '60'), (70, 6, 9, 'Solid Burmese Teak Hardwood'), (71, 7, 9, 'India'), (72, 8, 9, '2026-09-14'),
(73, 1, 10, 'charcoal'), (74, 2, 10, '135'), (75, 3, 10, '210 x 62 x 218 cm'), (76, 4, 10, 'Atelier Nord'), (77, 5, 10, '60'), (78, 6, 10, 'Fluted Oak Veneer & Steel Track'), (79, 7, 10, 'India'), (80, 8, 10, '2026-10-01'),
(81, 1, 11, 'oak'), (82, 2, 11, '128'), (83, 3, 11, '182 x 58 x 214 cm'), (84, 4, 11, 'Brampton Oak'), (85, 5, 11, '60'), (86, 6, 11, 'European Oak Grain & Soft-Close Steel'), (87, 7, 11, 'India'), (88, 8, 11, '2026-08-30'),
(89, 1, 12, 'walnut'), (90, 2, 12, '104'), (91, 3, 12, '180 x 95 x 76 cm'), (92, 4, 12, 'Brampton Oak'), (93, 5, 12, '36'), (94, 6, 12, 'Solid Walnut & Performance Cotton'), (95, 7, 12, 'India'), (96, 8, 12, '2026-09-09'),
(97, 1, 13, 'walnut'), (98, 2, 13, '74'), (99, 3, 13, '135 x 85 x 76 cm'), (100, 4, 13, 'Vespera Home'), (101, 5, 13, '36'), (102, 6, 13, 'Solid Walnut & Woven Linen'), (103, 7, 13, 'India'), (104, 8, 13, '2026-08-15'),
(105, 1, 14, 'ivory'), (106, 2, 14, '88'), (107, 3, 14, '108 x 45 x 192 cm'), (108, 4, 14, 'Atelier Nord'), (109, 5, 14, '36'), (110, 6, 14, 'Moisture-Sealed Board & Walnut Veneer'), (111, 7, 14, 'India'), (112, 8, 14, '2026-10-08'),
(113, 1, 15, 'black'), (114, 2, 15, '18'), (115, 3, 15, '66 x 64 x 118 cm'), (116, 4, 15, 'Hollis & Co.'), (117, 5, 15, '36'), (118, 6, 15, 'Korean Elastomeric Mesh & Cast Alloy'), (119, 7, 15, 'Japan'), (120, 8, 15, '2026-09-20'),
(121, 1, 16, 'charcoal'), (122, 2, 16, '21'), (123, 3, 16, '68 x 66 x 124 cm'), (124, 4, 16, 'Hollis & Co.'), (125, 5, 16, '36'), (126, 6, 16, 'Vegan Pebble Leather & Aluminum'), (127, 7, 16, 'India'), (128, 8, 16, '2026-10-15'),
(129, 1, 17, 'cognac'), (130, 2, 17, '62'), (131, 3, 17, '224 x 94 x 78 cm'), (132, 4, 17, 'Hollis & Co.'), (133, 5, 17, '60'), (134, 6, 17, 'Full-Aniline Leather & Solid Oak'), (135, 7, 17, 'Italy'), (136, 8, 17, '2026-09-05'),
(137, 1, 18, 'charcoal'), (138, 2, 18, '66'), (139, 3, 18, '232 x 102 x 74 cm'), (140, 4, 18, 'Vespera Home'), (141, 5, 18, '36'), (142, 6, 18, 'Wool Boucle & Pocket Spring Core'), (143, 7, 18, 'Denmark'), (144, 8, 18, '2026-08-28'),
(145, 1, 19, 'ivory'), (146, 2, 19, '72'), (147, 3, 19, '248 x 154 x 82 cm'), (148, 4, 19, 'Atelier Nord'), (149, 5, 19, '36'), (150, 6, 19, 'Performance Linen & Solid Pine'), (151, 7, 19, 'India'), (152, 8, 19, '2026-09-29'),
(153, 1, 20, 'cognac'), (154, 2, 20, '84'), (155, 3, 20, '285 x 165 x 76 cm'), (156, 4, 20, 'Solvay Studio'), (157, 5, 20, '60'), (158, 6, 20, 'Italian Velvet & Hardwood Frame'), (159, 7, 20, 'Italy'), (160, 8, 20, '2026-10-02'),
(161, 1, 21, 'ivory'), (162, 2, 21, '48'), (163, 3, 21, '196 x 92 x 82 cm'), (164, 4, 21, 'Solvay Studio'), (165, 5, 21, '24'), (166, 6, 21, 'Woven Linen & Solid Beechwood'), (167, 7, 21, 'India'), (168, 8, 21, '2026-08-11'),
(169, 1, 22, 'terracotta'), (170, 2, 22, '68'), (171, 3, 22, '218 x 98 x 80 cm'), (172, 4, 22, 'Kanso Living'), (173, 5, 22, '36'), (174, 6, 22, 'Soft Chenille & Powder-Coated Steel'), (175, 7, 22, 'India'), (176, 8, 22, '2026-09-07'),
(177, 1, 23, 'emerald'), (178, 2, 23, '79'), (179, 3, 23, '242 x 152 x 84 cm'), (180, 4, 23, 'Vespera Home'), (181, 5, 23, '36'), (182, 6, 23, 'Matte Velvet & Eucalyptus Hardwood'), (183, 7, 23, 'India'), (184, 8, 23, '2026-10-18'),
(185, 1, 24, 'slate'), (186, 2, 24, '54'), (187, 3, 24, '204 x 94 x 78 cm'), (188, 4, 24, 'Atelier Nord'), (189, 5, 24, '36'), (190, 6, 24, 'Woven Wool Blend & Steel Rails'), (191, 7, 24, 'Denmark'), (192, 8, 24, '2026-09-14'),
(193, 1, 25, 'travertine'), (194, 2, 25, '24'), (195, 3, 25, '54 x 54 x 50 cm'), (196, 4, 25, 'Kanso Living'), (197, 5, 25, '36'), (198, 6, 25, 'Roman Travertine & White Oak'), (199, 7, 25, 'Italy'), (200, 8, 25, '2026-10-06'),
(201, 1, 26, 'cream'), (202, 2, 26, '36'), (203, 3, 26, '92 x 92 x 37 cm'), (204, 4, 26, 'Vespera Home'), (205, 5, 26, '36'), (206, 6, 26, 'Carrara Marble & Solid Walnut'), (207, 7, 26, 'Italy'), (208, 8, 26, '2026-09-22'),
(209, 1, 27, 'walnut'), (210, 2, 27, '28'), (211, 3, 27, '120 x 60 x 42 cm'), (212, 4, 27, 'Solvay Studio'), (213, 5, 27, '24'), (214, 6, 27, 'Solid Acacia & Matte Steel'), (215, 7, 27, 'India'), (216, 8, 27, '2026-08-27'),
(217, 1, 28, 'travertine'), (218, 2, 28, '34'), (219, 3, 28, '80 x 80 x 40 cm'), (220, 4, 28, 'Hollis & Co.'), (221, 5, 28, '36'), (222, 6, 28, 'Travertine Stone & Brushed Brass'), (223, 7, 28, 'India'), (224, 8, 28, '2026-10-12'),
(225, 1, 29, 'ivory'), (226, 2, 29, '21'), (227, 3, 29, '74 x 80 x 77 cm'), (228, 4, 29, 'Solvay Studio'), (229, 5, 29, '36'), (230, 6, 29, 'Cream Boucle & Espresso Ash'), (231, 7, 29, 'India'), (232, 8, 29, '2026-09-16'),
(233, 1, 30, 'teak'), (234, 2, 30, '18'), (235, 3, 30, '70 x 84 x 82 cm'), (236, 4, 30, 'Brampton Oak'), (237, 5, 30, '36'), (238, 6, 30, 'Solid Teak & Hand-Laced Rattan'), (239, 7, 30, 'India'), (240, 8, 30, '2026-09-03'),
(241, 1, 31, 'cream'), (242, 2, 31, '24'), (243, 3, 31, '78 x 82 x 74 cm'), (244, 4, 31, 'Atelier Nord'), (245, 5, 31, '36'), (246, 6, 31, 'Belgian Boucle & Solid Walnut'), (247, 7, 31, 'Denmark'), (248, 8, 31, '2026-10-09'),
(249, 1, 32, 'oatmeal'), (250, 2, 32, '82'), (251, 3, 32, '212 x 168 x 110 cm'), (252, 4, 32, 'Atelier Nord'), (253, 5, 32, '60'), (254, 6, 32, 'Pebble Linen & Beech Slats'), (255, 7, 32, 'India'), (256, 8, 32, '2026-09-28'),
(257, 1, 33, 'teak'), (258, 2, 33, '112'), (259, 3, 33, '218 x 194 x 104 cm'), (260, 4, 33, 'Kanso Living'), (261, 5, 33, '60'), (262, 6, 33, 'Solid Teak & Hydraulic Steel'), (263, 7, 33, 'Japan'), (264, 8, 33, '2026-10-11'),
(265, 1, 34, 'oatmeal'), (266, 2, 34, '94'), (267, 3, 34, '220 x 198 x 116 cm'), (268, 4, 34, 'Vespera Home'), (269, 5, 34, '60'), (270, 6, 34, 'Fluted Belgian Linen & Solid Oak'), (271, 7, 34, 'India'), (272, 8, 34, '2026-08-21'),
(273, 1, 35, 'teak'), (274, 2, 35, '84'), (275, 3, 35, '210 x 164 x 102 cm'), (276, 4, 35, 'Hollis & Co.'), (277, 5, 35, '60'), (278, 6, 35, 'Kiln-Dried Teak Wood'), (279, 7, 35, 'India'), (280, 8, 35, '2026-09-19'),
(281, 1, 36, 'black'), (282, 2, 36, '118'), (283, 3, 36, '160 x 60 x 210 cm'), (284, 4, 36, 'Vespera Home'), (285, 5, 36, '36'), (286, 6, 36, 'Engineered Matte Board & Mirror Glass'), (287, 7, 36, 'India'), (288, 8, 36, '2026-09-24'),
(289, 1, 37, 'black'), (290, 2, 37, '124'), (291, 3, 37, '180 x 60 x 212 cm'), (292, 4, 37, 'Solvay Studio'), (293, 5, 37, '36'), (294, 6, 37, 'Obsidian Laminate & Smoked Mirror'), (295, 7, 37, 'India'), (296, 8, 37, '2026-10-03'),
(297, 1, 38, 'charcoal'), (298, 2, 38, '142'), (299, 3, 38, '225 x 64 x 220 cm'), (300, 4, 38, 'Atelier Nord'), (301, 5, 38, '60'), (302, 6, 38, 'Charcoal Fluted Veneer & Alloy'), (303, 7, 38, 'India'), (304, 8, 38, '2026-09-30'),
(305, 1, 39, 'black'), (306, 2, 39, '106'), (307, 3, 39, '150 x 58 x 205 cm'), (308, 4, 39, 'Kanso Living'), (309, 5, 39, '36'), (310, 6, 39, 'Matte Woodgrain Board & Glass'), (311, 7, 39, 'India'), (312, 8, 39, '2026-08-29'),
(313, 1, 40, 'oak'), (314, 2, 40, '132'), (315, 3, 40, '186 x 58 x 216 cm'), (316, 4, 40, 'Brampton Oak'), (317, 5, 40, '60'), (318, 6, 40, 'Organza Oak Finish & Soft-Close Steel'), (319, 7, 40, 'India'), (320, 8, 40, '2026-09-11'),
(321, 1, 41, 'oak'), (322, 2, 41, '98'), (323, 3, 41, '138 x 56 x 208 cm'), (324, 4, 41, 'Atelier Nord'), (325, 5, 41, '36'), (326, 6, 41, 'European Oak Veneer & Hardwood'), (327, 7, 41, 'India'), (328, 8, 41, '2026-10-05'),
(329, 1, 42, 'oak'), (330, 2, 42, '102'), (331, 3, 42, '124 x 58 x 212 cm'), (332, 4, 42, 'Solvay Studio'), (333, 5, 42, '36'), (334, 6, 42, 'Natural Oak Laminate & Velvet Tray'), (335, 7, 42, 'Denmark'), (336, 8, 42, '2026-09-21'),
(337, 1, 43, 'oak'), (338, 2, 43, '138'), (339, 3, 43, '192 x 60 x 218 cm'), (340, 4, 43, 'Hollis & Co.'), (341, 5, 43, '60'), (342, 6, 43, 'White Oak Veneer & Brushed Nickel'), (343, 7, 43, 'India'), (344, 8, 43, '2026-10-14'),
(345, 1, 44, 'walnut'), (346, 2, 44, '126'), (347, 3, 44, '215 x 100 x 76 cm'), (348, 4, 44, 'Brampton Oak'), (349, 5, 44, '60'), (350, 6, 44, 'Solid Walnut & Performance Cream Linen'), (351, 7, 44, 'India'), (352, 8, 44, '2026-09-26'),
(353, 1, 45, 'cream'), (354, 2, 45, '16'), (355, 3, 45, '54 x 56 x 81 cm'), (356, 4, 45, 'Kanso Living'), (357, 5, 45, '36'), (358, 6, 45, 'Bent Walnut & Cotton Weave'), (359, 7, 45, 'India'), (360, 8, 45, '2026-08-25'),
(361, 1, 46, 'walnut'), (362, 2, 46, '68'), (363, 3, 46, '125 x 82 x 76 cm'), (364, 4, 46, 'Solvay Studio'), (365, 5, 46, '36'), (366, 6, 46, 'Solid Walnut Timber & Cream Cushion'), (367, 7, 46, 'India'), (368, 8, 46, '2026-10-07'),
(369, 1, 47, 'walnut'), (370, 2, 47, '108'), (371, 3, 47, '185 x 96 x 76 cm'), (372, 4, 47, 'Atelier Nord'), (373, 5, 47, '60'), (374, 6, 47, 'Kiln-Dried Walnut & Cotton Upholstery'), (375, 7, 47, 'India'), (376, 8, 47, '2026-09-17'),
(377, 1, 48, 'ivory'), (378, 2, 48, '90'), (379, 3, 48, '112 x 46 x 195 cm'), (380, 4, 48, 'Atelier Nord'), (381, 5, 48, '36'), (382, 6, 48, 'Chalk Matte Board & Walnut Accent'), (383, 7, 48, 'India'), (384, 8, 48, '2026-10-16'),
(385, 1, 49, 'ivory'), (386, 2, 49, '66'), (387, 3, 49, '88 x 42 x 182 cm'), (388, 4, 49, 'Kanso Living'), (389, 5, 49, '24'), (390, 6, 49, 'Matte White Engineered Wood & Metal'), (391, 7, 49, 'India'), (392, 8, 49, '2026-09-08'),
(393, 1, 50, 'walnut'), (394, 2, 50, '84'), (395, 3, 50, '104 x 44 x 188 cm'), (396, 4, 50, 'Brampton Oak'), (397, 5, 50, '36'), (398, 6, 50, 'Walnut Veneer & Matte Chalk Fronts'), (399, 7, 50, 'India'), (400, 8, 50, '2026-08-31'),
(401, 1, 51, 'ivory'), (402, 2, 51, '78'), (403, 3, 51, '100 x 44 x 185 cm'), (404, 4, 51, 'Solvay Studio'), (405, 5, 51, '36'), (406, 6, 51, 'Water-Resistant Laminate & Walnut'), (407, 7, 51, 'India'), (408, 8, 51, '2026-09-23'),
(409, 1, 52, 'walnut'), (410, 2, 52, '98'), (411, 3, 52, '120 x 48 x 198 cm'), (412, 4, 52, 'Vespera Home'), (413, 5, 52, '36'), (414, 6, 52, 'Melamine Chalk & Walnut Joinery'), (415, 7, 52, 'India'), (416, 8, 52, '2026-10-13'),
(417, 1, 53, 'slate'), (418, 2, 53, '17'), (419, 3, 53, '65 x 64 x 116 cm'), (420, 4, 53, 'Atelier Nord'), (421, 5, 53, '36'), (422, 6, 53, 'Slate Breathable Mesh & Nylon Base'), (423, 7, 53, 'Japan'), (424, 8, 53, '2026-09-13'),
(425, 1, 54, 'black'), (426, 2, 54, '20'), (427, 3, 54, '67 x 65 x 122 cm'), (428, 4, 54, 'Vespera Home'), (429, 5, 54, '36'), (430, 6, 54, 'Ribbed Leatherette & Chrome Alloy'), (431, 7, 54, 'India'), (432, 8, 54, '2026-08-29'),
(433, 1, 55, 'cognac'), (434, 2, 55, '22'), (435, 3, 55, '69 x 66 x 125 cm'), (436, 4, 55, 'Hollis & Co.'), (437, 5, 55, '36'), (438, 6, 55, 'Tan Micro-Leather & Polished Alloy'), (439, 7, 55, 'India'), (440, 8, 55, '2026-10-04'),
(441, 1, 56, 'slate'), (442, 2, 56, '15'), (443, 3, 56, '62 x 60 x 98 cm'), (444, 4, 56, 'Kanso Living'), (445, 5, 56, '24'), (446, 6, 56, 'Knit Mesh & Glass-Filled Polymer'), (447, 7, 56, 'Japan'), (448, 8, 56, '2026-09-27');

-- ---------------------------------------------------------------------------
-- 8. Studio Media Gallery (117 Verified Clean Studio Photography Rows)
-- ---------------------------------------------------------------------------
INSERT INTO `catalog_media_gallery` (`media_id`, `product_id`, `file_path`, `type`, `created_at`, `default_img`) VALUES
(1, 1, 'Media/Product/studio/sofa-sectional-ivory.jpg', 'image', '2026-12-05 10:00:00', 1),
(2, 1, 'Media/Product/71u3F2NZ9gL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(3, 2, 'Media/Product/studio/sofa-modular-terracotta.jpg', 'image', '2026-12-05 10:00:00', 1),
(4, 2, 'Media/Product/b_Tom-Dixon_FAT-SOFA_aAmMfXnXmG.webp', 'image', '2026-12-05 10:00:00', 0),
(5, 3, 'Media/Product/studio/sofabed-emerald-velvet.jpg', 'image', '2026-12-05 10:00:00', 1),
(6, 3, 'Media/Product/studio/sofa-modular-terracotta.jpg', 'image', '2026-12-05 10:00:00', 0),
(7, 4, 'Media/Product/studio/table-coffee-marble.jpg', 'image', '2026-12-05 10:00:00', 1),
(8, 4, 'Media/Product/studio/table-side-travertine.jpg', 'image', '2026-12-05 10:00:00', 0),
(9, 5, 'Media/Product/studio/table-coffee-walnut-fluted.jpg', 'image', '2026-12-05 10:00:00', 1),
(10, 5, 'Media/Product/61L71gJjWDL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(11, 6, 'Media/Product/studio/chair-lounge-boucle.jpg', 'image', '2026-12-05 10:00:00', 1),
(12, 6, 'Media/Product/51ooBUZf5NL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(13, 7, 'Media/Product/studio/chair-lounge-cane.jpg', 'image', '2026-12-05 10:00:00', 1),
(14, 7, 'Media/Product/studio/chair-lounge-boucle.jpg', 'image', '2026-12-05 10:00:00', 0),
(15, 8, 'Media/Product/studio/bed-upholstered-oatmeal.jpg', 'image', '2026-12-05 10:00:00', 1),
(16, 8, 'Media/Product/studio/bed-teak-slat.jpg', 'image', '2026-12-05 10:00:00', 0),
(17, 9, 'Media/Product/studio/bed-teak-slat.jpg', 'image', '2026-12-05 10:00:00', 1),
(18, 9, 'Media/Product/studio/bed-upholstered-oatmeal.jpg', 'image', '2026-12-05 10:00:00', 0),
(19, 10, 'Media/Product/studio/wardrobe-sliding-charcoal.jpg', 'image', '2026-12-05 10:00:00', 1),
(20, 10, 'Media/Product/51LOxQIdU+L._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(21, 11, 'Media/Product/1.avif', 'image', '2026-12-05 10:00:00', 1),
(22, 11, 'Media/Product/4.avif', 'image', '2026-12-05 10:00:00', 0),
(23, 11, 'Media/Product/WWRB4DH1ORGANZAPUTR1_LS_1.avif', 'image', '2026-12-05 10:00:00', 0),
(24, 12, 'Media/Product/61ubNEks6JL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 1),
(25, 12, 'Media/Product/51ooBUZf5NL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(26, 13, 'Media/Product/51ooBUZf5NL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 1),
(27, 13, 'Media/Product/61ubNEks6JL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(28, 14, 'Media/Product/51NVW01+J+L._SX679_.jpg', 'image', '2026-12-05 10:00:00', 1),
(29, 14, 'Media/Product/51nJFis9khL._SL1500_.jpg', 'image', '2026-12-05 10:00:00', 0),
(30, 15, 'Media/Product/Hof-Kos-m_1_8ead9e0e-c204-4f2c-b781-67eaadeb783d.webp', 'image', '2026-12-05 10:00:00', 1),
(31, 15, 'Media/Product/Hof-Kos-m_2_c6fba411-f25c-47d7-abf9-b730f6282abb.webp', 'image', '2026-12-05 10:00:00', 0),
(32, 15, 'Media/Product/Hof-Kos-m_3_06a167a7-bce0-4dd6-97ae-52312235508a.webp', 'image', '2026-12-05 10:00:00', 0),
(33, 16, 'Media/Product/hof-jalsa_2_f59eae6c-0a27-4e5b-b72b-3775ca9ff524.webp', 'image', '2026-12-05 10:00:00', 1),
(34, 16, 'Media/Product/hof-jalsa_1_7d832e54-d304-494e-b141-805d37955d2c.webp', 'image', '2026-12-05 10:00:00', 0),
(35, 16, 'Media/Product/hof-jalsa_3.webp', 'image', '2026-12-05 10:00:00', 0),
(36, 17, 'Media/Product/studio/sofa-cognac-leather.jpg', 'image', '2026-12-05 10:00:00', 1),
(37, 17, 'Media/Product/b_Tom-Dixon_FAT-SOFA_WsOspGNvYu.webp', 'image', '2026-12-05 10:00:00', 0),
(38, 18, 'Media/Product/b_Tom-Dixon_FAT-SOFA_gbynQoTfYk.webp', 'image', '2026-12-05 10:00:00', 1),
(39, 18, 'Media/Product/b_Tom-Dixon_FAT-SOFA_dhHWOGIUIe.webp', 'image', '2026-12-05 10:00:00', 0),
(40, 18, 'Media/Product/b_Tom-Dixon_FAT-SOFA_59ypVeSP6x.webp', 'image', '2026-12-05 10:00:00', 0),
(41, 19, 'Media/Product/71u3F2NZ9gL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 1),
(42, 19, 'Media/Product/studio/sofa-sectional-ivory.jpg', 'image', '2026-12-05 10:00:00', 0),
(43, 20, 'Media/Product/b_Tom-Dixon_FAT-SOFA_WsOspGNvYu.webp', 'image', '2026-12-05 10:00:00', 1),
(44, 20, 'Media/Product/b_Tom-Dixon_FAT-SOFA_aAmMfXnXmG.webp', 'image', '2026-12-05 10:00:00', 0),
(45, 21, 'Media/Product/studio/sofa-sectional-ivory.jpg', 'image', '2026-12-05 10:00:00', 1),
(46, 21, 'Media/Product/studio/sofabed-emerald-velvet.jpg', 'image', '2026-12-05 10:00:00', 0),
(47, 22, 'Media/Product/studio/sofa-modular-terracotta.jpg', 'image', '2026-12-05 10:00:00', 1),
(48, 22, 'Media/Product/71u3F2NZ9gL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(49, 23, 'Media/Product/studio/sofabed-emerald-velvet.jpg', 'image', '2026-12-05 10:00:00', 1),
(50, 23, 'Media/Product/b_Tom-Dixon_FAT-SOFA_59ypVeSP6x.webp', 'image', '2026-12-05 10:00:00', 0),
(51, 24, 'Media/Product/b_Tom-Dixon_FAT-SOFA_dhHWOGIUIe.webp', 'image', '2026-12-05 10:00:00', 1),
(52, 24, 'Media/Product/b_Tom-Dixon_FAT-SOFA_gbynQoTfYk.webp', 'image', '2026-12-05 10:00:00', 0),
(53, 25, 'Media/Product/studio/table-side-travertine.jpg', 'image', '2026-12-05 10:00:00', 1),
(54, 25, 'Media/Product/studio/table-coffee-marble.jpg', 'image', '2026-12-05 10:00:00', 0),
(55, 26, 'Media/Product/studio/table-coffee-marble.jpg', 'image', '2026-12-05 10:00:00', 1),
(56, 26, 'Media/Product/studio/table-coffee-walnut-fluted.jpg', 'image', '2026-12-05 10:00:00', 0),
(57, 27, 'Media/Product/61L71gJjWDL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 1),
(58, 27, 'Media/Product/studio/table-coffee-walnut-fluted.jpg', 'image', '2026-12-05 10:00:00', 0),
(59, 28, 'Media/Product/studio/table-side-travertine.jpg', 'image', '2026-12-05 10:00:00', 1),
(60, 28, 'Media/Product/61L71gJjWDL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(61, 29, 'Media/Product/studio/chair-lounge-boucle.jpg', 'image', '2026-12-05 10:00:00', 1),
(62, 29, 'Media/Product/studio/chair-lounge-cane.jpg', 'image', '2026-12-05 10:00:00', 0),
(63, 30, 'Media/Product/studio/chair-lounge-cane.jpg', 'image', '2026-12-05 10:00:00', 1),
(64, 30, 'Media/Product/51ooBUZf5NL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(65, 31, 'Media/Product/studio/chair-lounge-boucle.jpg', 'image', '2026-12-05 10:00:00', 1),
(66, 31, 'Media/Product/studio/chair-lounge-cane.jpg', 'image', '2026-12-05 10:00:00', 0),
(67, 32, 'Media/Product/studio/bed-upholstered-oatmeal.jpg', 'image', '2026-12-05 10:00:00', 1),
(68, 32, 'Media/Product/studio/bed-teak-slat.jpg', 'image', '2026-12-05 10:00:00', 0),
(69, 33, 'Media/Product/studio/bed-teak-slat.jpg', 'image', '2026-12-05 10:00:00', 1),
(70, 33, 'Media/Product/studio/bed-upholstered-oatmeal.jpg', 'image', '2026-12-05 10:00:00', 0),
(71, 34, 'Media/Product/studio/bed-upholstered-oatmeal.jpg', 'image', '2026-12-05 10:00:00', 1),
(72, 34, 'Media/Product/studio/bed-teak-slat.jpg', 'image', '2026-12-05 10:00:00', 0),
(73, 35, 'Media/Product/studio/bed-teak-slat.jpg', 'image', '2026-12-05 10:00:00', 1),
(74, 35, 'Media/Product/studio/bed-upholstered-oatmeal.jpg', 'image', '2026-12-05 10:00:00', 0),
(75, 36, 'Media/Product/51LOxQIdU+L._SX679_.jpg', 'image', '2026-12-05 10:00:00', 1),
(76, 36, 'Media/Product/3114nnnfoIL._SX300_SY300_QL70_FMwebp_.webp', 'image', '2026-12-05 10:00:00', 0),
(77, 37, 'Media/Product/3114nnnfoIL._SX300_SY300_QL70_FMwebp_.webp', 'image', '2026-12-05 10:00:00', 1),
(78, 37, 'Media/Product/51LOxQIdU+L._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(79, 38, 'Media/Product/studio/wardrobe-sliding-charcoal.jpg', 'image', '2026-12-05 10:00:00', 1),
(80, 38, 'Media/Product/51LOxQIdU+L._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(81, 39, 'Media/Product/51LOxQIdU+L._SX679_.jpg', 'image', '2026-12-05 10:00:00', 1),
(82, 39, 'Media/Product/studio/wardrobe-sliding-charcoal.jpg', 'image', '2026-12-05 10:00:00', 0),
(83, 40, 'Media/Product/WWRB4DH1ORGANZAPUTR1_LS_1.avif', 'image', '2026-12-05 10:00:00', 1),
(84, 40, 'Media/Product/1.avif', 'image', '2026-12-05 10:00:00', 0),
(85, 40, 'Media/Product/4.avif', 'image', '2026-12-05 10:00:00', 0),
(86, 41, 'Media/Product/4.avif', 'image', '2026-12-05 10:00:00', 1),
(87, 41, 'Media/Product/1.avif', 'image', '2026-12-05 10:00:00', 0),
(88, 42, 'Media/Product/1.avif', 'image', '2026-12-05 10:00:00', 1),
(89, 42, 'Media/Product/WWRB4DH1ORGANZAPUTR1_LS_1.avif', 'image', '2026-12-05 10:00:00', 0),
(90, 43, 'Media/Product/WWRB4DH1ORGANZAPUTR1_LS_1.avif', 'image', '2026-12-05 10:00:00', 1),
(91, 43, 'Media/Product/4.avif', 'image', '2026-12-05 10:00:00', 0),
(92, 44, 'Media/Product/61ubNEks6JL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 1),
(93, 44, 'Media/Product/51ooBUZf5NL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(94, 45, 'Media/Product/51ooBUZf5NL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 1),
(95, 45, 'Media/Product/61ubNEks6JL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(96, 46, 'Media/Product/61ubNEks6JL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 1),
(97, 46, 'Media/Product/51ooBUZf5NL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(98, 47, 'Media/Product/61ubNEks6JL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 1),
(99, 47, 'Media/Product/51ooBUZf5NL._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(100, 48, 'Media/Product/51nJFis9khL._SL1500_.jpg', 'image', '2026-12-05 10:00:00', 1),
(101, 48, 'Media/Product/51NVW01+J+L._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(102, 49, 'Media/Product/51NVW01+J+L._SX679_.jpg', 'image', '2026-12-05 10:00:00', 1),
(103, 49, 'Media/Product/51nJFis9khL._SL1500_.jpg', 'image', '2026-12-05 10:00:00', 0),
(104, 50, 'Media/Product/51nJFis9khL._SL1500_.jpg', 'image', '2026-12-05 10:00:00', 1),
(105, 50, 'Media/Product/51NVW01+J+L._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(106, 51, 'Media/Product/51NVW01+J+L._SX679_.jpg', 'image', '2026-12-05 10:00:00', 1),
(107, 51, 'Media/Product/51nJFis9khL._SL1500_.jpg', 'image', '2026-12-05 10:00:00', 0),
(108, 52, 'Media/Product/51nJFis9khL._SL1500_.jpg', 'image', '2026-12-05 10:00:00', 1),
(109, 52, 'Media/Product/51NVW01+J+L._SX679_.jpg', 'image', '2026-12-05 10:00:00', 0),
(110, 53, 'Media/Product/Hof-Kos-m_2_c6fba411-f25c-47d7-abf9-b730f6282abb.webp', 'image', '2026-12-05 10:00:00', 1),
(111, 53, 'Media/Product/Hof-Kos-m_1_8ead9e0e-c204-4f2c-b781-67eaadeb783d.webp', 'image', '2026-12-05 10:00:00', 0),
(112, 54, 'Media/Product/hof-z407-hb_4.webp', 'image', '2026-12-05 10:00:00', 1),
(113, 54, 'Media/Product/Hof-Kos-m_3_06a167a7-bce0-4dd6-97ae-52312235508a.webp', 'image', '2026-12-05 10:00:00', 0),
(114, 55, 'Media/Product/hof-jalsa_1_7d832e54-d304-494e-b141-805d37955d2c.webp', 'image', '2026-12-05 10:00:00', 1),
(115, 55, 'Media/Product/hof-jalsa_2_f59eae6c-0a27-4e5b-b72b-3775ca9ff524.webp', 'image', '2026-12-05 10:00:00', 0),
(116, 56, 'Media/Product/Hof-Kos-m_3_06a167a7-bce0-4dd6-97ae-52312235508a.webp', 'image', '2026-12-05 10:00:00', 1),
(117, 56, 'Media/Product/hof-jalsa_3.webp', 'image', '2026-12-05 10:00:00', 0);

-- ---------------------------------------------------------------------------
-- 9. Primary Keys & Indexes
-- ---------------------------------------------------------------------------
ALTER TABLE `admin_role`
  ADD PRIMARY KEY (`role_id`),
  ADD UNIQUE KEY `role_name` (`role_name`);

ALTER TABLE `admin_user`
  ADD PRIMARY KEY (`admin_id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `role_id` (`role_id`);

ALTER TABLE `cart`
  ADD PRIMARY KEY (`cart_id`);

ALTER TABLE `cart_address`
  ADD PRIMARY KEY (`address_id`),
  ADD KEY `cart_id` (`cart_id`);

ALTER TABLE `cart_item`
  ADD PRIMARY KEY (`item_id`),
  ADD KEY `cart_id` (`cart_id`);

ALTER TABLE `catalog_attribute`
  ADD PRIMARY KEY (`attribute_id`);

ALTER TABLE `catalog_category`
  ADD PRIMARY KEY (`category_id`),
  ADD KEY `parent_id` (`parent_id`);

ALTER TABLE `catalog_media_gallery`
  ADD PRIMARY KEY (`media_id`),
  ADD KEY `product_id` (`product_id`);

ALTER TABLE `catalog_product`
  ADD PRIMARY KEY (`product_id`),
  ADD UNIQUE KEY `sku` (`sku`),
  ADD KEY `category_id` (`category_id`);

ALTER TABLE `catalog_product_attribute`
  ADD PRIMARY KEY (`value_id`),
  ADD KEY `product_id` (`product_id`);

ALTER TABLE `cms_block`
  ADD PRIMARY KEY (`block_id`);

ALTER TABLE `cms_page`
  ADD PRIMARY KEY (`page_id`);

ALTER TABLE `customer`
  ADD PRIMARY KEY (`customer_id`),
  ADD UNIQUE KEY `email` (`email`);

ALTER TABLE `customer_address`
  ADD PRIMARY KEY (`address_id`);

ALTER TABLE `event`
  ADD PRIMARY KEY (`event_id`);

ALTER TABLE `order`
  ADD PRIMARY KEY (`order_id`);

ALTER TABLE `order_address`
  ADD PRIMARY KEY (`address_id`),
  ADD KEY `order_id` (`order_id`);

ALTER TABLE `order_invoice`
  ADD PRIMARY KEY (`invoice_id`),
  ADD KEY `order_id` (`order_id`);

ALTER TABLE `order_item`
  ADD PRIMARY KEY (`item_id`),
  ADD KEY `order_id` (`order_id`);

ALTER TABLE `order_payment`
  ADD PRIMARY KEY (`payment_id`),
  ADD KEY `order_id` (`order_id`);

ALTER TABLE `order_shipment`
  ADD PRIMARY KEY (`shipment_id`),
  ADD KEY `order_id` (`order_id`);

ALTER TABLE `order_shipment_type`
  ADD PRIMARY KEY (`shipment_type_id`);

ALTER TABLE `registrations`
  ADD PRIMARY KEY (`reg_id`);

ALTER TABLE `system_config`
  ADD PRIMARY KEY (`config_id`),
  ADD UNIQUE KEY `config_key` (`config_key`);

ALTER TABLE `ticket`
  ADD PRIMARY KEY (`ticket_id`);

ALTER TABLE `ticket_comment`
  ADD PRIMARY KEY (`comment_id`),
  ADD KEY `ticket_id` (`ticket_id`),
  ADD KEY `parent_id` (`parent_id`);

-- ---------------------------------------------------------------------------
-- 10. AUTO_INCREMENT Configuration
-- ---------------------------------------------------------------------------
ALTER TABLE `admin_role` MODIFY `role_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;
ALTER TABLE `admin_user` MODIFY `admin_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;
ALTER TABLE `cart` MODIFY `cart_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `cart_address` MODIFY `address_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `cart_item` MODIFY `item_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `catalog_attribute` MODIFY `attribute_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;
ALTER TABLE `catalog_category` MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;
ALTER TABLE `catalog_media_gallery` MODIFY `media_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=118;
ALTER TABLE `catalog_product` MODIFY `product_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=57;
ALTER TABLE `catalog_product_attribute` MODIFY `value_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=449;
ALTER TABLE `cms_block` MODIFY `block_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `cms_page` MODIFY `page_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `customer` MODIFY `customer_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;
ALTER TABLE `customer_address` MODIFY `address_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;
ALTER TABLE `event` MODIFY `event_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `order` MODIFY `order_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `order_address` MODIFY `address_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `order_invoice` MODIFY `invoice_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `order_item` MODIFY `item_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `order_payment` MODIFY `payment_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `order_shipment` MODIFY `shipment_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `order_shipment_type` MODIFY `shipment_type_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `registrations` MODIFY `reg_id` int(10) NOT NULL AUTO_INCREMENT;
ALTER TABLE `system_config` MODIFY `config_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `ticket` MODIFY `ticket_id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `ticket_comment` MODIFY `comment_id` int(11) NOT NULL AUTO_INCREMENT;

-- ---------------------------------------------------------------------------
-- 11. Foreign Key Constraints
-- ---------------------------------------------------------------------------
ALTER TABLE `admin_user`
  ADD CONSTRAINT `admin_user_ibfk_1` FOREIGN KEY (`role_id`) REFERENCES `admin_role` (`role_id`) ON DELETE CASCADE;

ALTER TABLE `cart_address`
  ADD CONSTRAINT `cart_address_ibfk_1` FOREIGN KEY (`cart_id`) REFERENCES `cart` (`cart_id`) ON DELETE CASCADE;

ALTER TABLE `catalog_category`
  ADD CONSTRAINT `catalog_category_ibfk_1` FOREIGN KEY (`parent_id`) REFERENCES `catalog_category` (`category_id`) ON DELETE SET NULL;

ALTER TABLE `catalog_media_gallery`
  ADD CONSTRAINT `catalog_media_gallery_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `catalog_product` (`product_id`) ON DELETE CASCADE;

ALTER TABLE `catalog_product`
  ADD CONSTRAINT `catalog_product_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `catalog_category` (`category_id`) ON DELETE SET NULL;

ALTER TABLE `catalog_product_attribute`
  ADD CONSTRAINT `catalog_product_attribute_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `catalog_product` (`product_id`) ON DELETE CASCADE;

ALTER TABLE `order_address`
  ADD CONSTRAINT `order_address_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `order` (`order_id`) ON DELETE CASCADE;

ALTER TABLE `order_invoice`
  ADD CONSTRAINT `order_invoice_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `order` (`order_id`) ON DELETE CASCADE;

ALTER TABLE `order_payment`
  ADD CONSTRAINT `order_payment_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `order` (`order_id`) ON DELETE CASCADE;

ALTER TABLE `order_shipment`
  ADD CONSTRAINT `order_shipment_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `order` (`order_id`) ON DELETE CASCADE;

ALTER TABLE `ticket_comment`
  ADD CONSTRAINT `ticket_comment_ibfk_1` FOREIGN KEY (`ticket_id`) REFERENCES `ticket` (`ticket_id`) ON DELETE CASCADE;

SET FOREIGN_KEY_CHECKS = 1;
COMMIT;
