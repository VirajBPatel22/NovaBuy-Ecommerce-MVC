<?php

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

if (is_file(Mage::getBaseDir() . '/vendor/autoload.php')) {
    require_once Mage::getBaseDir() . '/vendor/autoload.php';
}

class Customer_Controller_Account extends Core_Controller_Customer_Action

{
    protected $_allowedActions = ['login',
        'registration',
        'forget', 
        'forgetpassword', 
        'registerCustomer',
        'validate',
        'verifyotp',
        'verify',
        'createpassword',
        'newPassword'
    ];
    public function loginAction()
    {
        $layout =  Mage::getBlock('core/layout');
        $view = $layout->createBlock('Customer/Account_Login')
            ->setTemplate('customer/account/login.phtml');
        $layout->getChild('content')->addChild('login', $view);
        $layout->toHtml();
    }
    public function registrationAction()
    {
        $layout =  Mage::getBlock('core/layout');
        $view = $layout->createBlock('Customer/Account_Registration')
            ->setTemplate('customer/account/registration.phtml');
        $layout->getChild('content')
            ->addChild('registration', $view);
        $layout->toHtml();
    }
    public function registerCustomerAction()
    {
        $customer = Mage::getModel("core/request")->getParam("customer");
        $emaileexists = Mage::getModel('customer/account')->getCollection()
            ->addFieldToFilter('email', ['=' => $customer['email']])
            ->getdata();
        if ($emaileexists) {
            header("Location: " . Mage::getBaseUrl() . "customer/account/login");
            exit();
        } else {
            $customer = Mage::getSingleton("customer/session")
                ->getCustomer()
                ->setData($customer)
                ->Save();

            header("Location: " . Mage::getBaseUrl() . "customer/account/login");
            exit();
        }
    }

    public function validateAction()
    {
        $request = Mage::getModel('core/request')
            ->getParams();
        $customerModel = Mage::getModel('customer/account')
            ->load($request['customer']['email'], 'email');
        if (is_null($customerModel->getData())) {
            header("Location: " . Mage::getBaseUrl() . "customer/account/login");
            exit();
        } else if ($customerModel->getPassword() != $request['customer']['password']) {
            header("Location: " . Mage::getBaseUrl() . "customer/account/login");
            exit();
        } else {
            $session = Mage::getModel('core/session')
                ->set('customer_id', $customerModel->getCustomerId());
            header("Location: " . Mage::getBaseUrl());
            exit();

        }
    }
    public function logoutAction()
    {
        Mage::getSingleton('core/session')
            ->remove('customer_id');
        header("Location: " . Mage::getBaseUrl());
        exit();
    }
    public function forgetpasswordAction()
    {
        $layout =  Mage::getBlock('core/layout');
        $view = $layout->createBlock('Customer/Account_Forgetpassword')
            ->setTemplate('customer/account/forgetpassword.phtml');
        $layout->getChild('content')
            ->addChild('forgetpassword', $view);
        $layout->toHtml();
    }

    public function forgetAction()
    {
        $request = Mage::getModel('core/request');
        $email = $request->getParam('email');

        $customer = Mage::getModel('customer/account')
            ->getCollection()
            ->addFieldToFilter('email', ['=' => $email])
            ->getdata();

        if (empty($customer)) {
            header("Location: " . Mage::getBaseUrl() . "customer/account/forgetpassword");
            exit();
        } else {
            $otp = rand(1000, 9999);
            $localConfigFile = Mage::getBaseDir() . '/app/etc/local.php';
            $localConfig = is_file($localConfigFile) ? (array) require $localConfigFile : [];
            $smtpHost = getenv('SMTP_HOST') ?: ($localConfig['smtp_host'] ?? 'smtp.gmail.com');
            $smtpPort = (int) (getenv('SMTP_PORT') ?: ($localConfig['smtp_port'] ?? 587));
            $smtpUser = getenv('SMTP_USER') ?: ($localConfig['smtp_username'] ?? '');
            $smtpPass = getenv('SMTP_PASS') ?: ($localConfig['smtp_password'] ?? '');
            $smtpFromEmail = getenv('SMTP_FROM_EMAIL') ?: ($localConfig['smtp_from_email'] ?? $smtpUser);
            $smtpFromName = getenv('SMTP_FROM_NAME') ?: ($localConfig['smtp_from_name'] ?? 'NovaBuy Support');

            if (empty($smtpUser) || empty($smtpPass)) {
                header("Location: " . Mage::getBaseUrl() . "customer/account/forgetpassword");
                exit();
            }

            try {
                $mail = new PHPMailer(true);
                $mail->isSMTP();
                $mail->Host = $smtpHost;
                $mail->SMTPAuth = true;
                $mail->Username = $smtpUser;
                $mail->Password = $smtpPass;
                $mail->SMTPSecure = PHPMailer::ENCRYPTION_STARTTLS;
                $mail->Port = $smtpPort;

                // Email Details
                $mail->setFrom($smtpFromEmail, $smtpFromName);
                $mail->addAddress($email);
                $mail->Subject = "Your One-Time Password (OTP)";
                $mail->Body = "Dear User,\n\nYour OTP is: $otp\n\nThis OTP is valid for 10 minutes. Do not share it.";
                $mail->send();

                // Store OTP in session
                $session = Mage::getSingleton('core/session');
                $session->set('otp', $otp);
                $session->set('otp_time', time());
                $session->set('email', $email);
                header("Location: " . Mage::getBaseUrl() . "customer/account/verifyotp");
                exit();
            } catch (Exception $e) {
                print("that was error");
            }
        }
    }
    public function verifyotpAction()
    {
        $layout =  Mage::getBlock('core/layout');
        $view = $layout->createBlock('Customer/Account_verifyotp')
            ->setTemplate('customer/account/verifyotp.phtml');
        $layout->getChild('content')
            ->addChild('verifyotp', $view);
        $layout->toHtml();
    }

    public function verifyAction()
    {
        $request = Mage::getModel('core/request');
        $enteredOtp = $request->getParam('otp');


        if (empty($enteredOtp)) {
            header("Location: " . Mage::getBaseUrl() . "customer/account/verifyotp");
            exit();
        }

        $session = Mage::getSingleton('core/session');
        $storedOtp = $session->get('otp');
        $otpTime = $session->get('otp_time');
        $email = $session->get('email');

        if (empty($storedOtp) || empty($otpTime) || empty($email)) {
            header("Location: " . Mage::getBaseUrl() . "customer/account/forgetpassword");
            exit();
        }

        if (time() - $otpTime > 600) {
            header("Location: " . Mage::getBaseUrl() . "customer/account/forgetpassword");
            exit();
        }

        if ($enteredOtp == $storedOtp) {
            header("Location: " . Mage::getBaseUrl() . "customer/account/createpassword");
            exit();
        } else {
            header("Location: " . Mage::getBaseUrl() . "customer/account/verifyotp");
            exit();
        }
    }
    public function createpasswordAction()
    {

        $layout =  Mage::getBlock('core/layout');
        $view = $layout->createBlock('Customer/Account_Createpassword')
            ->setTemplate('customer/account/createpassword.phtml');
        $layout->getChild('content')
            ->addChild('createpassword', $view);
        $layout->toHtml();
    }
    public function newPasswordAction()
    {
        $session = Mage::getSingleton('core/session');
        $request = Mage::getModel('core/request');
        $password = $request->getParam('password');
        $email = $session->get('email');
        if (empty($password) || empty($email)) {
            header("Location: " . Mage::getBaseUrl() . "customer/account/forgetpassword");
            exit();
        }

        try {
            $customerModel = Mage::getModel('customer/account')
                ->load($email, 'email');

            $customerData = $customerModel->getData();
            $customerData['password'] = $password;
            $setpassword = Mage::getModel('customer/account')
                ->setdata($customerData)
                ->save();

            $session->remove('otp');
            $session->remove('otp_time');
            $session->remove('email');

            header("Location: " . Mage::getBaseUrl() . "customer/account/login");
            exit();
        } catch (Exception $e) {
            header("Location: " . Mage::getBaseUrl() . "customer/account/forgetpassword");
            exit();
        }
    }
}
