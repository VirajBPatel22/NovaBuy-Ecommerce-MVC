<?php
class Varien_Object{
    protected $_data = [];

    public function __construct($data)
    {
        $this->_data = $data;    
    }
}

spl_autoload_register(function ($className) {
	$classPath = str_replace(["_", "\\"], "/", $className);
    @include $classPath . '.php';
});
spl_autoload_register(function ($className) {
	$classPath = str_replace(["_", "\\"], "/", $className);
    @include dirname(__DIR__, 3) . '/lib/' . $classPath . '.php';
});
@include dirname(__DIR__, 3) . '/lib/PayPal/autoload.php';
?>