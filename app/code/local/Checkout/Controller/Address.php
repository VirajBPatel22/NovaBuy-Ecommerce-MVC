<?php 
class Checkout_Controller_Address extends Core_Controller_Front_Action{
    public function indexAction() {
        $layout =  Mage::getBlock('core/layout');
        $view = $layout->createBlock('checkout/Address_Index')
                    ->setTemplate('checkout/address/index.phtml');
        $layout->getChild('content')->addChild('address', $view);
        $layout->toHtml();
    }
    public function saveAction(){
        $request=Mage::getModel('core/request')
            ->getparams();
        
        $cart = Mage::getSingleton('checkout/session')->getCart();
        $sessionCustomerId = Mage::getSingleton('core/session')->get('customer_id');
        if (!empty($sessionCustomerId) && empty($cart->getCustomerId())) {
            $cart->setCustomerId((int) $sessionCustomerId);
        }
        $cartId = $cart
            ->setEmail(trim((string) $request['email']))
            ->save()
            ->getCartId();
        $billing = array_merge($request['personal'], $request['billing']);
        $billing['cart_id']=$cartId;
        $shipping = array_merge($request['personal'], $request['shipping']);
        $shipping['cart_id']=$cartId;
        $billing['typeofaddress']='billing';
        $shipping['typeofaddress']='shipping';
        if (empty($billing['address_id'])) {
            unset($billing['address_id']);
        }
        if (empty($shipping['address_id'])) {
            unset($shipping['address_id']);
        }
        Mage::getModel('checkout/cart_address')->setData($billing)->save();
        Mage::getModel('checkout/cart_address')->setData($shipping)->save();
        header("Location: " . Mage::getBaseUrl() . "checkout/shipping/index");
        exit();
    }

}
?>