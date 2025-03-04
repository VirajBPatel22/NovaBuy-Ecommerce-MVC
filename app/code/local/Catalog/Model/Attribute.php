<?php
class Catalog_Model_Attribute extends Core_Model_Abstract{
    public function init(){
        $this->_resourceClassName = "Catalog_Model_Resource_Attribute";
        $this->_CollectionClassName = "Catalog_Model_Resource_Attribute_Collection";
}
    
}

?>