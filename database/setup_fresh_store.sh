#!/usr/bin/env bash
set -euo pipefail

ART_DIR="/Users/viraj/.gemini/antigravity/brain/5d4e70c0-79dc-479e-98d1-f942d3b8297c"
SITE_DIR="/Applications/XAMPP/xamppfiles/htdocs/novabuy"
STUDIO_DIR="${SITE_DIR}/Media/Product/studio"
SQL_FILE="${SITE_DIR}/database/novabuy_complete_database.sql"
MYSQL_BIN="/Applications/XAMPP/xamppfiles/bin/mysql"

echo "1) Creating studio photography directory: ${STUDIO_DIR}"
mkdir -p "${STUDIO_DIR}"

echo "2) Copying 12 studio product images..."
cp "${ART_DIR}/sofa_sectional_ivory_1796463781168.jpg"             "${STUDIO_DIR}/sofa-sectional-ivory.jpg"
cp "${ART_DIR}/sofa_modular_terracotta_1796463781435.jpg"          "${STUDIO_DIR}/sofa-modular-terracotta.jpg"
cp "${ART_DIR}/cognac_leather_sofa_1796463849137.jpg"              "${STUDIO_DIR}/sofa-cognac-leather.jpg"
cp "${ART_DIR}/sofabed_emerald_velvet_clean_1796463798979.jpg"     "${STUDIO_DIR}/sofabed-emerald-velvet.jpg"
cp "${ART_DIR}/table_coffee_marble_1796463782776.jpg"              "${STUDIO_DIR}/table-coffee-marble.jpg"
cp "${ART_DIR}/walnut_fluted_pedestal_coffee_table_1796463846897.jpg" "${STUDIO_DIR}/table-coffee-walnut-fluted.jpg"
cp "${ART_DIR}/travertine_oak_side_table_1796463851510.jpg"        "${STUDIO_DIR}/table-side-travertine.jpg"
cp "${ART_DIR}/cream_boucle_walnut_armchair_1796463851446.jpg"     "${STUDIO_DIR}/chair-lounge-boucle.jpg"
cp "${ART_DIR}/mid_century_teak_lounge_chair_1796463858294.jpg"    "${STUDIO_DIR}/chair-lounge-cane.jpg"
cp "${ART_DIR}/king_platform_bed_oatmeal_linen_1796463850341.jpg"  "${STUDIO_DIR}/bed-upholstered-oatmeal.jpg"
cp "${ART_DIR}/teak_king_platform_bed_1796463857905.jpg"           "${STUDIO_DIR}/bed-teak-slat.jpg"
cp "${ART_DIR}/charcoal_3door_sliding_wardrobe_1796463863974.jpg"  "${STUDIO_DIR}/wardrobe-sliding-charcoal.jpg"

chmod 644 "${STUDIO_DIR}"/*.jpg
echo "   Copied $(ls -1 "${STUDIO_DIR}"/*.jpg | wc -l | tr -d ' ') studio images."

echo "3) Importing clean database reset into 'ccc'..."
if [[ ! -x "${MYSQL_BIN}" ]]; then
    echo "Error: XAMPP mysql client not found at ${MYSQL_BIN}" >&2
    exit 1
fi

"${MYSQL_BIN}" -u root -e "CREATE DATABASE IF NOT EXISTS ccc CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
"${MYSQL_BIN}" -u root ccc < "${SQL_FILE}"

echo "4) Verifying database counts..."
"${MYSQL_BIN}" -u root -D ccc -e "
SELECT 'categories' AS tbl, COUNT(*) AS rows_count FROM catalog_category
UNION ALL SELECT 'products', COUNT(*) FROM catalog_product
UNION ALL SELECT 'attributes_values', COUNT(*) FROM catalog_product_attribute
UNION ALL SELECT 'media_gallery', COUNT(*) FROM catalog_media_gallery
UNION ALL SELECT 'orders', COUNT(*) FROM \`order\`
UNION ALL SELECT 'carts', COUNT(*) FROM cart
UNION ALL SELECT 'customers', COUNT(*) FROM customer
UNION ALL SELECT 'admin_users', COUNT(*) FROM admin_user;
"

echo "Done! NovaBuy has been cleanly reset and seeded with 56 boutique products."
