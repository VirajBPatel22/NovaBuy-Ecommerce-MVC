<div align="center">
  <img src="Media/logo/novabuy-mark.svg" alt="NovaBuy Emblem" width="84" height="84" />
  <h1>NovaBuy — Modern Home &amp; Living E-Commerce</h1>
  <p>
    <strong>A custom Object-Oriented PHP 8 MVC storefront &amp; role-based admin platform inspired by Magento's modular architecture.</strong>
  </p>

  <p>
    <a href="https://novabuy-w7vv.onrender.com/" target="_blank"><img src="https://img.shields.io/badge/Live_Demo-Visit_Storefront-10B981?style=for-the-badge&logo=render&logoColor=white" alt="Live Demo on Render" /></a>
    <img src="https://img.shields.io/badge/PHP-8.x-777BB4?style=for-the-badge&logo=php&logoColor=white" alt="PHP 8" />
    <img src="https://img.shields.io/badge/Architecture-Custom_MVC-4F46E5?style=for-the-badge" alt="Custom MVC" />
    <img src="https://img.shields.io/badge/Database-MySQL_%2F_MariaDB-005C84?style=for-the-badge&logo=mariadb&logoColor=white" alt="MariaDB" />
    <img src="https://img.shields.io/badge/Payments-PayPal_REST_v2_%26_COD-00457C?style=for-the-badge&logo=paypal&logoColor=white" alt="PayPal REST v2" />
    <img src="https://img.shields.io/badge/UI-Bootstrap_5_%2B_Design_Tokens-0F172A?style=for-the-badge&logo=bootstrap&logoColor=white" alt="Bootstrap 5" />
  </p>

  <p>
    <a href="https://novabuy-w7vv.onrender.com/" target="_blank"><strong>Live Demo</strong></a> •
    <a href="#application-ui-showcase">UI Showcase</a> •
    <a href="#ui--design-system">Design System</a> •
    <a href="#curated-home--living-catalog">Catalog &amp; Studios</a> •
    <a href="#mvc-architecture--flows">MVC Architecture</a> •
    <a href="#local-setup-xampp">Local Setup</a> •
    <a href="#demo-credentials--coupons">Demo Credentials</a>
  </p>
</div>

---

## Overview

**NovaBuy** is a full-stack e-commerce web application built from scratch in **pure Object-Oriented PHP** without heavy third-party frameworks. Inspired by Magento's `Model / Resource / Collection / Block / Controller / Layout` pattern, it delivers a cohesive **Home & Living** storefront spanning **4 room collections**, **15 categories**, **56 curated furniture products**, **8 EAV specifications per item**, AJAX filtering, PayPal Checkout v2 integration, OTP email recovery, and an analytics-driven Admin Portal.

> **Built:** Designed and developed during my internship (**Feb – Apr 2025**) as a full-stack OOP PHP MVC e-commerce platform.

---

## Key Highlights

| Area | Implemented Capabilities |
|---|---|
| **Custom MVC Core** | Dynamic URL front controller (`module/controller/action`), request/session wrappers, `Mage` registry & factory, MySQLi adapter, ORM base models, and chainable SQL query builders |
| **Storefront & Discovery** | Hero spotlight (`nv-hero-showcase`), 10 room-aware category cards, Swiper featured showcase carousel, parent-category recursive filtering, and 3-column 12-per-page pagination (`9 / 12 / 15 / 24 / 48 / 100`) |
| **AJAX EAV Filtering** | Real-time multi-checkbox filtering by **Brand** and **Color** that dynamically refreshes product cards, item counts, and toolbar pagination (`js/catalog/filter.js`) |
| **Customer Experience** | Registration, login, profile dashboard, multi-address book with default address switching, and **PHPMailer** SMTP 4-digit OTP password reset |
| **Cart & Checkout Flow** | Persistent cart sessions, promo coupon engine, **3-step progress stepper**, auto-filled billing/shipping details with whitespace sanitization (`_trimDataFields` + `FormValidator`), shipping selection |
| **Payments & Orders** | Dual checkout: **Cash on Delivery** and **PayPal Orders REST API v2** (OAuth token, order creation, buyer approval redirect, capture & refund support) |
| **Admin Portal (RBAC)** | Role-based menu permissions (`Super Admin` / `Admin`), KPI metric cards, **Chart.js** category inventory chart, CSV export, category/product/gallery CRUD, and order status workflows |

---

## Application UI Showcase

<div align="center">
  <table>
    <tr>
      <td align="center" width="50%">
        <img src="docs/screenshots/01-storefront-home.jpg" alt="NovaBuy Homepage & Hero Showcase" /><br />
        <strong>Storefront Homepage</strong><br />
        <sub>Hero spotlight, trust badges, room menus &amp; 10 collection cards</sub>
      </td>
      <td align="center" width="50%">
        <img src="docs/screenshots/02-catalog-filters.jpg" alt="Catalog Grid & Multi-Attribute Sidebar Filters" /><br />
        <strong>Catalog &amp; Live Filters</strong><br />
        <sub>3-column grid, 12-per-page toolbar &amp; AJAX category/color/brand filters</sub>
      </td>
    </tr>
    <tr>
      <td align="center" width="50%">
        <img src="docs/screenshots/03-product-detail.jpg" alt="Product Detail Page with 8 EAV Specifications" /><br />
        <strong>Product Detail &amp; Specifications</strong><br />
        <sub>Gallery thumbnails, stock pill &amp; 8 dynamic EAV attribute cards</sub>
      </td>
      <td align="center" width="50%">
        <img src="docs/screenshots/04-shopping-cart.png" alt="Shopping Cart & Coupon Discount" /><br />
        <strong>Shopping Cart &amp; Coupons</strong><br />
        <sub>Quantity updates &amp; promo engine (e.g. <code>viraj123</code> 10% off)</sub>
      </td>
    </tr>
    <tr>
      <td align="center" width="50%">
        <img src="docs/screenshots/05-checkout-address.png" alt="Auto-Filled Billing and Shipping Details" /><br />
        <strong>Checkout Step 2 — Addresses</strong><br />
        <sub>Auto-filled customer details, trimmed &amp; validated with <code>FormValidator</code></sub>
      </td>
      <td align="center" width="50%">
        <img src="docs/screenshots/06-checkout-payment.png" alt="Shipping & Payment Method Selection" /><br />
        <strong>Checkout Step 3 — Shipping &amp; Payment</strong><br />
        <sub>Standard, Express, Store Pickup + Cash on Delivery &amp; PayPal</sub>
      </td>
    </tr>
    <tr>
      <td align="center" width="50%">
        <img src="docs/screenshots/07-admin-dashboard.png" alt="Admin Dashboard with Chart.js Analytics" /><br />
        <strong>Admin Analytics Dashboard</strong><br />
        <sub>Live KPIs, Chart.js inventory distribution &amp; 1-click CSV export</sub>
      </td>
      <td align="center" width="50%">
        <img src="docs/screenshots/08-admin-order-detail.png" alt="Admin Order Inspection View" /><br />
        <strong>Admin Order Inspection</strong><br />
        <sub>Subtotal/discount breakdown, line items, billing/shipping &amp; status actions</sub>
      </td>
    </tr>
  </table>
</div>

---

## UI & Design System

NovaBuy uses a unified design system across both the customer storefront and Admin Portal ([css/page/common.css](css/page/common.css)):

- **Color Palette & Surface Hierarchy:**
  - **Primary Ink:** `#0f172a` (`--nv-ink`) & `#1e293b` (`--nv-ink-soft`)
  - **Indigo Accent:** `#4f46e5` (`--nv-accent`) with `#eef2ff` soft highlights
  - **Page Canvas:** `#f8fafc` (`--nv-bg`) & crisp white `#ffffff` elevated cards (`14px`–`20px` radius)
  - **Studio Product Stage:** Soft `#f4f5f7` stage panels combined with `mix-blend-mode: multiply` so white-background furniture cutouts blend naturally into every card, hero frame, and detail gallery
- **Typography:** `Plus Jakarta Sans` headings paired with `Inter` body copy (`1240px` balanced container width).
- **UI Flows Built In:**
  - **Navigation Header:** Sticky storefront navbar (`Home`, `Shop All`, and 4 room dropdown menus with automatic child collection links), user pill dropdown, and live cart badge counter.
  - **3-Step Checkout Stepper:** Visual step progression (**Shopping Cart → Address → Shipping & Payment**) with automatic customer/address pre-fill, **"Same as Billing"** toggle, and instant inline `FormValidator` feedback.
  - **Admin Dashboard:** Responsive sidebar/topbar layout with KPI counters (`Orders`, `Products`, `Categories`, `Customers`), interactive **Products by Category** bar chart (`Chart.js`), and 1-click **Export CSV**.

---

## Curated Home & Living Catalog

All **56 curated furniture & workspace pieces** are organized into **4 Room Hubs** and **10 Leaf Collections** with clean plain-text architectural descriptions and studio photography:

<div align="center">
  <table>
    <tr>
      <td align="center" width="33%">
        <img src="Media/Product/studio/sofa-sectional-ivory.jpg" alt="Solvay Ivory L-Shape Sectional Sofa" width="220" /><br />
        <strong>Living Room — Modular Sofas</strong><br />
        <sub>Solvay Ivory L-Shape Sectional</sub>
      </td>
      <td align="center" width="33%">
        <img src="Media/Product/studio/sofabed-emerald-velvet.jpg" alt="Vespera Emerald Velvet Sofa Bed" width="220" /><br />
        <strong>Living Room — Sofa Beds</strong><br />
        <sub>Vespera Emerald Velvet Sleeper</sub>
      </td>
      <td align="center" width="33%">
        <img src="Media/Product/studio/table-coffee-marble.jpg" alt="Atelier Nero Plinth Marble Coffee Table" width="220" /><br />
        <strong>Living Room — Coffee Tables</strong><br />
        <sub>Atelier Nero Plinth Marble Table</sub>
      </td>
    </tr>
    <tr>
      <td align="center" width="33%">
        <img src="Media/Product/studio/chair-lounge-boucle.jpg" alt="Hollis Ivory Boucle Walnut Lounge Chair" width="220" /><br />
        <strong>Living Room — Lounge Chairs</strong><br />
        <sub>Hollis Ivory Boucle Lounge Chair</sub>
      </td>
      <td align="center" width="33%">
        <img src="Media/Product/studio/bed-upholstered-oatmeal.jpg" alt="Solvay Oatmeal Linen King Platform Bed" width="220" /><br />
        <strong>Bedroom — King &amp; Queen Beds</strong><br />
        <sub>Solvay Oatmeal Linen King Bed</sub>
      </td>
      <td align="center" width="33%">
        <img src="Media/Product/studio/wardrobe-sliding-charcoal.jpg" alt="Atelier Charcoal 3-Door Sliding Wardrobe" width="220" /><br />
        <strong>Bedroom — Sliding Wardrobes</strong><br />
        <sub>Atelier Charcoal 3-Door Wardrobe</sub>
      </td>
    </tr>
  </table>
</div>

<details>
<summary><strong>View Full Category Taxonomy (15 Categories · 56 Products · 8 EAV Attributes)</strong></summary>

<br />

| Room Hub (`parent_id = 1`) | Leaf Collection | Product Count | Sample SKUs |
|---|---|---:|---|
| **Living Room** | Modular Sofas | 6 | `NV-MOD-001` – `NV-MOD-006` |
| **Living Room** | Sofa Beds | 5 | `NV-SBD-001` – `NV-SBD-005` |
| **Living Room** | Coffee Tables | 6 | `NV-CFT-001` – `NV-CFT-006` |
| **Living Room** | Lounge Chairs | 5 | `NV-LCH-001` – `NV-LCH-005` |
| **Bedroom** | King &amp; Queen Beds | 6 | `NV-BED-001` – `NV-BED-006` |
| **Bedroom** | Sliding Wardrobes | 5 | `NV-SWD-001` – `NV-SWD-005` |
| **Bedroom** | Hinged Wardrobes | 5 | `NV-HWD-001` – `NV-HWD-005` |
| **Dining &amp; Kitchen** | Dining Sets | 6 | `NV-DIN-001` – `NV-DIN-006` |
| **Dining &amp; Kitchen** | Kitchen Storage | 6 | `NV-KST-001` – `NV-KST-006` |
| **Home Office** | Office Chairs | 6 | `NV-OFC-001` – `NV-OFC-006` |

Every product carries all **8 `catalog_attribute` specifications** (`color`, `weight`, `size`, `brand`, `warranty`, `material`, `made In`, `Manufacturing Date`) across 6 studio design houses (`Atelier Nord`, `Kanso Living`, `Vespera Home`, `Brampton Oak`, `Solvay Studio`, `Hollis & Co.`).

</details>

---

## MVC Architecture & Flows

### 1. Request & MVC Composition Pipeline

```mermaid
flowchart LR
    U["Browser Request\n/catalog/product/list?id=2"] --> HT[".htaccess Rewrite"]
    HT --> IDX["index.php\nMage::init()"]
    IDX --> FC["Core_Controller_Front\nParse module/controller/action"]
    FC --> CTRL["Module Controller\ne.g. Catalog_Controller_Product"]
    CTRL --> MOD["Model / Resource / Collection\nCore_Model_DB_Adapter (MySQLi)"]
    MOD --> DB[("MySQL / MariaDB\nDatabase: ccc (26 tables)")]
    CTRL --> LAY["Core_Block_Layout\nHeader + Content + Footer"]
    LAY --> TPL["Modular .phtml Views\n+ Bootstrap 5 + common.css"]
```

### 2. Checkout & PayPal Orders v2 Flow

```mermaid
sequenceDiagram
    actor C as Customer
    participant Cart as Cart & Coupon Engine
    participant Addr as Checkout Address
    participant Pay as Sale_Controller_Payment
    participant PP as PayPal REST v2 API
    participant Order as Order Placement & DB

    C->>Cart: Add products + apply coupon (viraj123 / first100)
    C->>Addr: Auto-fill billing & shipping (trimmed & validated)
    C->>Pay: Select Shipping + PayPal or COD
    alt PayPal Checkout
        Pay->>PP: POST /v1/oauth2/token + /v2/checkout/orders
        PP-->>C: Redirect to PayPal Sandbox Approval URL
        C->>Pay: Return to /sale/payment/success?token=...
        Pay->>PP: POST /v2/checkout/orders/{id}/capture
        PP-->>Order: Capture Transaction ID -> Save Order & Payment
    else Cash on Delivery
        Pay-->>Order: Create Order + Payment Record
    end
```

---

## Project Structure

```text
novabuy/
├── .htaccess                         # Apache clean URL routing to index.php
├── index.php                         # Application front entrypoint
├── composer.json / composer.lock     # PHPMailer dependency specification
├── app/
│   ├── Mage.php                      # Registry, singleton factories & dynamic getBaseUrl()
│   ├── etc/
│   │   └── local.example.php         # Safe credentials template (copy to app/etc/local.php)
│   ├── code/local/
│   │   ├── autoload.php              # Underscore & PSR autoloader (+ lib/ fallback)
│   │   ├── Core/                     # Front controller, Request, Session, DB Adapter, ORM & Layout
│   │   ├── Page/                     # Global navbar, breadcrumbs & footer blocks
│   │   ├── Cms/                      # Homepage hero showcase & featured product loader
│   │   ├── Catalog/                  # Category tree, EAV attributes, Filter, Toolbar & PDP
│   │   ├── Customer/                 # Registration, Login, PHPMailer OTP reset, Profile & Addresses
│   │   ├── Checkout/                 # Cart, Coupons, Shipping & sanitized Address auto-fill
│   │   ├── Sale/                     # PayPal v2 payment, capture, cancel & refund controller
│   │   └── Admin/                    # RBAC admin auth, catalog CRUD, order management & Chart.js stats
│   └── design/frontend/template/     # Modular view templates matching each module
├── css/page/common.css               # Complete storefront & admin UI design tokens
├── js/
│   ├── page/common.js                # Global FormValidator with auto-trimming & live feedback
│   └── catalog/filter.js             # Real-time AJAX catalog filter & toolbar updater
├── lib/Paypal/Init.php               # PayPal REST v2 & SDK wrapper (reads env or local.php)
├── Media/
│   ├── logo/novabuy-mark.svg         # Brand vector emblem & favicon
│   └── Product/                      # Curated studio furniture photography (56 products)
├── docs/
│   └── screenshots/                  # Storefront, checkout & admin UI showcase captures
└── database/
    ├── novabuy_complete_database.sql # Standalone CREATE DATABASE + 26 tables + clean seed
    ├── setup_fresh_store.sh          # One-command studio photo & clean DB installer
    └── backup_project.sh             # Full project ZIP + mysqldump snapshot utility
```

<details>
<summary><strong>Explore Route Map & Database Tables (26 Tables)</strong></summary>

<br />

**Key Application Routes:**
- Storefront Home: `/`
- All Products / Filtered Room: `/catalog/product/list` or `/catalog/product/list/?id=2`
- Product Detail & Specs: `/catalog/product/view/?id=1`
- Customer Login / Register / OTP Reset: `/customer/account/login`, `/customer/account/registration`, `/customer/account/forgetpassword`
- Customer Profile & Orders: `/customer/account_profile/dashboard`, `/checkout/order/yourorder`
- Multi-Step Checkout: `/checkout/cart/index` → `/checkout/address/index` → `/checkout/shipping/index`
- Admin Portal & Analytics: `/admin`

**Database Schema (`ccc`):**
- **Admin:** `admin_role`, `admin_user`
- **Catalog & EAV:** `catalog_category`, `catalog_product`, `catalog_attribute`, `catalog_product_attribute`, `catalog_media_gallery`
- **Customer:** `customer`, `customer_address`
- **Cart & Checkout:** `cart`, `cart_item`, `cart_address`
- **Orders & Payments:** `order`, `order_item`, `order_address`, `order_payment`, `order_invoice`, `order_shipment`, `order_shipment_type`
- **CMS & Legacy Modules:** `cms_block`, `cms_page`, `event`, `registrations`, `ticket`, `ticket_comment`, `system_config`

</details>

---

## Live Demo

- **Live Storefront:** [novabuy-w7vv.onrender.com](https://novabuy-w7vv.onrender.com/)
- **Live Admin Portal:** [novabuy-w7vv.onrender.com/admin](https://novabuy-w7vv.onrender.com/admin)
- **Cloud Stack:** Docker (`php:8.2-apache`) on Render + TiDB Cloud (MySQL-compatible TLS) + Brevo HTTPS Email API + PayPal Sandbox

> *Note: Hosted on Render's free tier — the first request after idle periods may take a brief moment while the container wakes up.*

---

## Local Setup (XAMPP)

1. **Clone into your Apache/XAMPP `htdocs` directory:**
   ```bash
   git clone https://github.com/VirajBPatel22/NovaBuy-Ecommerce-MVC.git novabuy
   cd novabuy
   ```

2. **Install PHP dependencies (PHPMailer):**
   ```bash
   composer install
   ```

3. **Configure local credentials** (`app/etc/local.php` is excluded via `.gitignore`):
   ```bash
   cp app/etc/local.example.php app/etc/local.php
   ```
   Update `app/etc/local.php` with your Gmail SMTP App Password and PayPal Sandbox credentials (or set `SMTP_*` and `PAYPAL_*` environment variables).

4. **Import the standalone database:**
   Import [database/novabuy_complete_database.sql](database/novabuy_complete_database.sql) via **phpMyAdmin** or run in Terminal:
   ```bash
   /Applications/XAMPP/xamppfiles/bin/mysql -u root < database/novabuy_complete_database.sql
   ```

5. **Launch Apache & MySQL in XAMPP Manager (`manager-osx`)** and visit:
   - **Storefront:** `http://localhost/novabuy/`
   - **Admin Portal:** `http://localhost/novabuy/admin`

---

## Demo Credentials & Coupons

| Account Type | Login | Password | Purpose |
|---|---|---|---|
| **Super Admin** | `viraj` | `viraj123` | Admin dashboard, category/product CRUD, order management |
| **Customer** | `patelviraj2204@gmail.com` | `Viraj@123` | Storefront checkout with pre-saved Ahmedabad address |

**Active Checkout Promo Coupons:**
- `viraj123` — **10% discount** on cart subtotal
- `first100` — **Flat ₹100 discount**

---

<div align="center">
  <sub>Built with custom OOP PHP MVC architecture by <strong>Viraj Patel</strong> (<a href="https://github.com/VirajBPatel22">@VirajBPatel22</a>).</sub>
</div>
