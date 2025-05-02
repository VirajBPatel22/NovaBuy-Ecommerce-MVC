<?php

class Core_Model_Request {
    protected $_moduleName = "";
    protected $_controllerName = "";
    protected $_actionName = "";
    protected $_baseUrl = '';
    protected $_baseDir = '';

    public function __construct() {
        $this->_baseUrl = Mage::getBaseUrl();
        $this->_baseDir = Mage::getBaseDir();
        $uri = $this->getRequestUri();
        $uri = $uri !== '' ? array_values(array_filter(explode("/", $uri))) : [];
        $this->_moduleName = isset($uri[0]) ? $uri[0] : "cms";
        $this->_controllerName = isset($uri[1]) ? $uri[1] : "index";
        $this->_actionName = isset($uri[2]) ? $uri[2] : "index";
    }

    public function getRequestUri() {
        $baseurl = isset($_SERVER['REQUEST_URI']) ? $_SERVER['REQUEST_URI'] : '/';
        $baseurl = strtok($baseurl, '?');
        $scriptDir = str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'] ?? '/index.php'));
        if ($scriptDir !== '/' && $scriptDir !== '.' && $scriptDir !== '') {
            $prefix = preg_quote(rtrim($scriptDir, '/'), '#');
            $baseurl = preg_replace('#^' . $prefix . '(/|$)#', '', $baseurl);
        }
        return trim($baseurl, '/');
    }

    public function getModuleName() {
        return $this->_moduleName;
    }

    public function getControllerName() {
        return $this->_controllerName;
    }
    
    public function getActionName() {
        return $this->_actionName;
    }
    public static function getParam($field) {
        if(isset($_POST[$field])) {
            return $_POST[$field];
        } else {
            return "";
        }
    }
    
    public static function getQuery($field=null) {
        if($field == null){
            return $_GET;
        }
        if(isset($_GET[$field])) {
            return $_GET[$field];
        } else {
            return '';
        }
    }
    public function getBaseUrl(){
        return $this->_baseUrl;
    } 
    public static function getParams() {
        return $_POST;
        
    }
    public function isPost(){
        return isset($_SERVER['REQUEST_METHOD']) && $_SERVER['REQUEST_METHOD'] === 'POST';

    }
    public function isget(){
        return isset($_SERVER['REQUEST_METHOD']) && $_SERVER['REQUEST_METHOD'] === 'GET';

    }
    public function isAjax(){
        return isset($_SERVER['HTTP_X_REQUESTED_WITH']) && strtolower($_SERVER['HTTP_X_REQUESTED_WITH']) == 'xmlhttprequest';
    }
   
}

?>