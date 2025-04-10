<?php
class Checkout_Block_Address_Index extends Core_Block_Layout{
    public function billinginfo(){
        $cartModel = Mage::getSingleton('checkout/session')
                    ->getCart();
                
        $addressModel = Mage::getModel('checkout/cart_address')
            ->getCollection()
            ->addFieldToFilter('cart_id',$cartModel->getCartId())
            ->addFieldToFilter('typeofaddress','billing');
        return $addressModel;
    }
    public function shippinginfo(){
        $cartModel = Mage::getSingleton('checkout/session')
                    ->getCart();
        $addressModel = Mage::getModel('checkout/cart_address')
            ->getCollection()
            ->addFieldToFilter('cart_id',$cartModel->getCartId())
            ->addFieldToFilter('typeofaddress','shipping');
            // ->getdata();

        return $addressModel;
    }
    public function getEmail(){
        $cartEmail = trim((string) Mage::getSingleton('checkout/session')
                    ->getCart()
                    ->getEmail());
        if ($cartEmail !== '') {
            return $cartEmail;
        }
        $customer = $this->getLoggedInCustomer();
        return $customer ? trim((string) $customer->getEmail()) : '';
    }

    protected $_customerLoaded = false;
    protected $_loggedInCustomer = null;
    protected $_customerAddresses = null;

    public function getLoggedInCustomer()
    {
        if (!$this->_customerLoaded) {
            $this->_customerLoaded = true;
            $customerId = Mage::getSingleton('core/session')->get('customer_id');
            if (!empty($customerId)) {
                $customer = Mage::getModel('customer/account')->load((int) $customerId);
                if ($customer && $customer->getCustomerId()) {
                    $this->_loggedInCustomer = $customer;
                }
            }
        }
        return $this->_loggedInCustomer;
    }

    public function isCustomerLoggedIn()
    {
        return $this->getLoggedInCustomer() !== null;
    }

    protected function _getCustomerAddresses()
    {
        if ($this->_customerAddresses !== null) {
            return $this->_customerAddresses;
        }
        $customer = $this->getLoggedInCustomer();
        if (!$customer) {
            $this->_customerAddresses = [];
            return $this->_customerAddresses;
        }
        $addresses = $customer->getAddressCollection()->getdata();
        $this->_customerAddresses = is_array($addresses) ? $addresses : [];
        return $this->_customerAddresses;
    }

    protected function _pickCustomerAddress($preferredType = null)
    {
        $addresses = $this->_getCustomerAddresses();
        if (empty($addresses)) {
            return null;
        }
        $preferredLower = $preferredType ? strtolower($preferredType) : '';

        if ($preferredLower !== '') {
            foreach ($addresses as $addr) {
                if ((int) $addr->getDefaultAddress() === 1 && strtolower((string) $addr->getAddressType()) === $preferredLower) {
                    return $addr;
                }
            }
        }
        foreach ($addresses as $addr) {
            if ((int) $addr->getDefaultAddress() === 1) {
                return $addr;
            }
        }
        if ($preferredLower !== '') {
            foreach ($addresses as $addr) {
                if (strtolower((string) $addr->getAddressType()) === $preferredLower) {
                    return $addr;
                }
            }
        }
        return $addresses[0];
    }

    protected function _buildCartAddressFromCustomer($preferredType)
    {
        $prefilled = Mage::getModel('checkout/cart_address');
        $customer = $this->getLoggedInCustomer();
        if (!$customer) {
            return $prefilled;
        }

        $addr = $this->_pickCustomerAddress($preferredType);
        $phone = $customer->getPhone();
        if (empty($phone) && $addr) {
            $phone = $addr->getPhoneNumber();
        }

        $data = [
            'fname' => $customer->getFirstName(),
            'lname' => $customer->getLastName(),
            'phone' => $phone,
        ];

        if ($addr) {
            $data['street'] = $addr->getStreet();
            $data['city'] = $addr->getCity();
            $data['region'] = $addr->getState();
            $data['country'] = $addr->getCountry();
            $data['zipcode'] = $addr->getZipCode();
        }

        $prefilled->setData($data);
        return $prefilled;
    }

    protected function _sanitizeAddressModel($address)
    {
        $data = $address->getData();
        if (!is_array($data)) {
            return $address;
        }
        $fields = ['fname', 'lname', 'phone', 'street', 'city', 'region', 'country', 'zipcode'];
        foreach ($fields as $field) {
            if (array_key_exists($field, $data)) {
                $data[$field] = trim((string) $data[$field]);
            }
        }
        $address->setData($data);
        return $address;
    }

    public function getBillingAddress()
    {
        $cartAddress = $this->billinginfo()->getfirstItem();
        if ($cartAddress && $cartAddress->getAddressId()) {
            return $this->_sanitizeAddressModel($cartAddress);
        }
        return $this->_sanitizeAddressModel($this->_buildCartAddressFromCustomer('billing'));
    }

    public function getShippingAddress()
    {
        $cartAddress = $this->shippinginfo()->getfirstItem();
        if ($cartAddress && $cartAddress->getAddressId()) {
            return $this->_sanitizeAddressModel($cartAddress);
        }
        return $this->_sanitizeAddressModel($this->_buildCartAddressFromCustomer('shipping'));
    }

    }
?>