<?php
class Checkout_Model_Cart_Address extends Core_Model_Abstract
{
    // protected $_product;

    public function init()
    {
        $this->_resourceClassName = "Checkout_Model_Resource_Cart_Address";
        $this->_CollectionClassName = "Checkout_Model_Resource_Cart_Address_Collection";
    }
    public function _beforeSave()
    {
        $this->_trimDataFields();
        $date = new DateTime();
        $this->setUpdatedAt($date->format("Y/m/d H:i:s"));
        return $this;
    }
    protected function _afterLoad()
    {
        $this->_trimDataFields();
    }
}
