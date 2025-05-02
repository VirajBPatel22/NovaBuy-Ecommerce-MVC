<?php
ob_start();
$debug = getenv('APP_DEBUG');
$isLocalHost = isset($_SERVER['HTTP_HOST']) && (strpos($_SERVER['HTTP_HOST'], 'localhost') !== false || strpos($_SERVER['HTTP_HOST'], '127.0.0.1') !== false);
if ($debug === '1' || $debug === 'true' || ($debug === false && $isLocalHost)) {
    ini_set('display_errors', '1');
    ini_set('display_startup_errors', '1');
    error_reporting(E_ALL);
} else {
    ini_set('display_errors', '0');
    ini_set('display_startup_errors', '0');
    error_reporting(E_ALL & ~E_DEPRECATED & ~E_NOTICE & ~E_WARNING);
}

include_once "app/code/local/autoload.php";
include_once "app/Mage.php";

define("DS", DIRECTORY_SEPARATOR);
date_default_timezone_set('Asia/Kolkata');
Mage::getSingleton('core/session');
Mage::init();

?>