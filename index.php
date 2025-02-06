<?php
ini_set('display_errors', 1);
ini_set('display_startup_errors', 1);
error_reporting(E_ALL);

include_once "app/code/local/autoload.php";
include_once "app/Mage.php";

error_reporting(E_ALL);
define("DS", DIRECTORY_SEPARATOR);
date_default_timezone_set('Asia/Kolkata');
Mage::getSingleton('core/session');
Mage::init();

?>