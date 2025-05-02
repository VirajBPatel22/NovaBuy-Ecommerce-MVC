<?php

class Mage {
    protected static $_registry=[];
    public static function init() {
        $front = new Core_Controller_Front();
        $front->init();
    }

    public static function getModel($class) {
        $class = str_replace("/", "_Model_", $class);
        $class = ucwords($class, "_");
        return new $class;
    }

    public static function getBlock($class) {

        $class = str_replace("/", "_Block_", $class);
        $class = ucwords($class, "_");
        //echo $class;
        //die;
        return new $class;
    }
    
    // Dynamic base URL across local XAMPP subfolders and live HTTPS cloud domains
    public static function getBaseDir() {
        return dirname(__DIR__);
    }

    public static function getBaseUrl() {
        $envUrl = getenv('APP_URL');
        if ($envUrl !== false && $envUrl !== '') {
            return rtrim($envUrl, '/') . '/';
        }
        $isHttps = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off')
            || (isset($_SERVER['HTTP_X_FORWARDED_PROTO']) && strtolower($_SERVER['HTTP_X_FORWARDED_PROTO']) === 'https')
            || (isset($_SERVER['SERVER_PORT']) && (int) $_SERVER['SERVER_PORT'] === 443);
        $scheme = $isHttps ? 'https' : 'http';
        if (isset($_SERVER['HTTP_HOST'])) {
            $scriptDir = str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'] ?? '/index.php'));
            $scriptDir = ($scriptDir === '/' || $scriptDir === '.' || $scriptDir === '') ? '' : rtrim($scriptDir, '/');
            return $scheme . '://' . $_SERVER['HTTP_HOST'] . $scriptDir . '/';
        }
        return 'http://localhost/' . basename(dirname(__DIR__)) . '/';
    }
    public static function getSingleton($className)
    {
        $class = str_replace("/", "_Model_", $className);
        $class = ucwords($class, "_");
        if (isset(self::$_registry[$class])) {
            return self::$_registry[$class];
        } else {
            return self::$_registry[$class] = new $class;
        }
    }
    public static function getBlockSingleton($className)
    {
        $class = str_replace("/", "_Block_", $className);
        $class = ucwords($class, "_");
        if (isset(self::$_registry[$class])) {
            return self::$_registry[$class];
        } else {
            return self::$_registry[$class] = new $class;
        }
        echo $class;
        return new $class;
    }
    public static function log($data){
        echo"<pre>";
        print_r($data);
        echo"</pre>";
    }
}

?>