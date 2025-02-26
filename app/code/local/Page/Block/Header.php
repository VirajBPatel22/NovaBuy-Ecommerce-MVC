<?php

class Page_Block_Header extends Core_Block_Template
{
    public function __construct()
    {
        $this->setTemplate('page/header.phtml');
    }
    public function CategoryData(){
        return  Mage::getModel('catalog/category')
            ->getCollection()
            ->getdata();
    }
    public function customerDetail(){
        $customerId = Mage::getSingleton('core/session')
            ->get('customer_id');
        $CustomerDetail = Mage::getModel('customer/account')
            ->load($customerId);
        return $CustomerDetail;
    }
    public function getLogin(){
        return Mage::getSingleton('core/session')
            ->get('login');
    }
    public function getcount(){
        $cartId = Mage::getSingleton('core/session')->get('cart_id');
        if (!$cartId) {
            return 0;
        }
        $countdata = Mage::getModel('checkout/cart_item')
            ->getCollection()
            ->addFieldToFilter('cart_id', ['=' => $cartId])
            ->getData();
        return count($countdata);
    }
    public function isAllowed($role)
    {
        if (!$this->getLogin()) {
            return false;
        }
        $permission = Mage::getSingleton('admin/session')->getRole()->getPermissions();
        $decoded = $permission ? json_decode($permission, true) : null;
        if (isset($decoded['menu'])) {
            $json = $decoded['menu'];

            if (in_array($role, $json)) {
                return true;
            } else {
                return false;
            }
        }
        return false;
    }
}
?>