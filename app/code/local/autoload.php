<?php
class Varien_Object{
    protected $_data = [];

    public function __construct($data)
    {
        $this->_data = $data;    
    }
}

if (!function_exists('novabuyResolvePath')) {
    function novabuyResolvePath($baseDir, $relativePath) {
        $relativePath = ltrim(str_replace('\\', '/', $relativePath), '/');
        $baseDir = rtrim(str_replace('\\', '/', $baseDir), '/');
        $exact = $baseDir . '/' . $relativePath;
        if (is_file($exact)) {
            return $exact;
        }
        $cur = $baseDir;
        foreach (explode('/', $relativePath) as $part) {
            if ($part === '') {
                continue;
            }
            $next = $cur . '/' . $part;
            if (file_exists($next)) {
                $cur = $next;
                continue;
            }
            if (!is_dir($cur)) {
                return null;
            }
            $found = null;
            $lower = strtolower($part);
            foreach (@scandir($cur) ?: [] as $entry) {
                if ($entry === '.' || $entry === '..') {
                    continue;
                }
                if (strtolower($entry) === $lower) {
                    $found = $cur . '/' . $entry;
                    break;
                }
            }
            if ($found === null) {
                return null;
            }
            $cur = $found;
        }
        return is_file($cur) ? $cur : null;
    }
}

spl_autoload_register(function ($className) {
    $classPath = str_replace(["_", "\\"], "/", $className) . '.php';
    $resolved = novabuyResolvePath(__DIR__, $classPath);
    if ($resolved !== null) {
        include_once $resolved;
    }
});
spl_autoload_register(function ($className) {
    $classPath = str_replace(["_", "\\"], "/", $className) . '.php';
    $resolved = novabuyResolvePath(dirname(__DIR__, 3) . '/lib', $classPath);
    if ($resolved !== null) {
        include_once $resolved;
    }
});
$paypalAutoload = novabuyResolvePath(dirname(__DIR__, 3) . '/lib', 'PayPal/autoload.php');
if ($paypalAutoload !== null) {
    @include_once $paypalAutoload;
}
$composerAutoload = dirname(__DIR__, 3) . '/vendor/autoload.php';
if (is_file($composerAutoload)) {
    @include_once $composerAutoload;
}
?>