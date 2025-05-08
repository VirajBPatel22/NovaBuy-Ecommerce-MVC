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

    protected function _getLocalConfig()
    {
        $localConfigFile = Mage::getBaseDir() . '/app/etc/local.php';
        return is_file($localConfigFile) ? (array) require $localConfigFile : [];
    }

    protected function _getMailerConfig($envKey, array $localConfig, $localKey, $default = '')
    {
        $envVal = getenv($envKey);
        if ($envVal !== false && $envVal !== '') {
            return trim((string) $envVal);
        }
        return isset($localConfig[$localKey]) && $localConfig[$localKey] !== ''
            ? trim((string) $localConfig[$localKey])
            : $default;
    }

    protected function _postJsonWithCurl($url, array $headers, array $payload)
    {
        if (!function_exists('curl_init')) {
            return ['ok' => false, 'message' => 'PHP cURL extension is not available.'];
        }
        $run = function ($caPath = null) use ($url, $headers, $payload) {
            $ch = curl_init($url);
            curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
            curl_setopt($ch, CURLOPT_CONNECTTIMEOUT, 10);
            curl_setopt($ch, CURLOPT_TIMEOUT, 20);
            curl_setopt($ch, CURLOPT_POST, true);
            curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
            curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($payload));
            if ($caPath !== null && is_file($caPath)) {
                curl_setopt($ch, CURLOPT_CAINFO, $caPath);
            }
            $raw = curl_exec($ch);
            $errno = curl_errno($ch);
            $err = curl_error($ch);
            $status = (int) curl_getinfo($ch, CURLINFO_HTTP_CODE);
            curl_close($ch);
            return [$raw, $errno, $err, $status];
        };

        list($raw, $errno, $err, $status) = $run(null);
        if ($errno === 60) {
            $caFile = '/etc/ssl/certs/ca-certificates.crt';
            if (!is_file($caFile)) {
                $caFile = Mage::getBaseDir() . '/lib/PayPal/Core/cacert.pem';
            }
            list($raw, $errno, $err, $status) = $run($caFile);
        }

        if ($errno) {
            return ['ok' => false, 'message' => 'Email API connection failed: ' . $err];
        }
        if ($status >= 200 && $status < 300) {
            return ['ok' => true, 'message' => ''];
        }
        $decoded = is_string($raw) ? json_decode($raw, true) : null;
        $apiMsg = is_array($decoded) && !empty($decoded['message']) ? $decoded['message'] : ('HTTP ' . $status);
        return ['ok' => false, 'message' => 'Email provider error: ' . $apiMsg];
    }

    protected function _sendOtpEmail($toEmail, $otp)
    {
        $localConfig = $this->_getLocalConfig();
        $fromEmail = $this->_getMailerConfig('SMTP_FROM_EMAIL', $localConfig, 'smtp_from_email');
        $fromName = $this->_getMailerConfig('SMTP_FROM_NAME', $localConfig, 'smtp_from_name', 'NovaBuy Support');
        $smtpUser = $this->_getMailerConfig('SMTP_USER', $localConfig, 'smtp_username');
        if ($fromEmail === '' && $smtpUser !== '') {
            $fromEmail = $smtpUser;
        }

        $subject = 'Your NovaBuy Verification Code (OTP)';
        $body = "Dear Customer,\n\nYour One-Time Password (OTP) is: {$otp}\n\nThis code is valid for 10 minutes. Please do not share it with anyone.";

        // 1. Brevo HTTPS API (works on Render Free tier where outbound SMTP ports are blocked)
        $brevoKey = $this->_getMailerConfig('BREVO_API_KEY', $localConfig, 'brevo_api_key');
        if ($brevoKey !== '') {
            if ($fromEmail === '') {
                return ['ok' => false, 'message' => 'Set SMTP_FROM_EMAIL to your verified Brevo sender email address.'];
            }
            return $this->_postJsonWithCurl(
                'https://api.brevo.com/v3/smtp/email',
                ['Accept: application/json', 'Content-Type: application/json', 'api-key: ' . $brevoKey],
                [
                    'sender' => ['name' => $fromName, 'email' => $fromEmail],
                    'to' => [['email' => $toEmail]],
                    'subject' => $subject,
                    'textContent' => $body,
                ]
            );
        }

        // 2. Resend HTTPS API (works on Render Free tier over port 443)
        $resendKey = $this->_getMailerConfig('RESEND_API_KEY', $localConfig, 'resend_api_key');
        if ($resendKey !== '') {
            $senderAddr = $fromEmail !== '' ? $fromEmail : 'onboarding@resend.dev';
            return $this->_postJsonWithCurl(
                'https://api.resend.com/emails',
                ['Accept: application/json', 'Content-Type: application/json', 'Authorization: Bearer ' . $resendKey],
                [
                    'from' => $fromName . ' <' . $senderAddr . '>',
                    'to' => [$toEmail],
                    'subject' => $subject,
                    'text' => $body,
                ]
            );
        }

        // 3. Standard SMTP via PHPMailer (local XAMPP / non-restricted hosts)
        $smtpHost = $this->_getMailerConfig('SMTP_HOST', $localConfig, 'smtp_host', 'smtp.gmail.com');
        $smtpPort = (int) $this->_getMailerConfig('SMTP_PORT', $localConfig, 'smtp_port', '587');
        $smtpPass = $this->_getMailerConfig('SMTP_PASS', $localConfig, 'smtp_password');

        if ($smtpUser === '' || $smtpPass === '') {
            return [
                'ok' => false,
                'message' => 'Email delivery is not configured. On Render Free tier, set BREVO_API_KEY (or RESEND_API_KEY) and SMTP_FROM_EMAIL.',
            ];
        }

        try {
            $mail = new PHPMailer(true);
            $mail->isSMTP();
            $mail->Host = $smtpHost;
            $mail->SMTPAuth = true;
            $mail->Username = $smtpUser;
            $mail->Password = $smtpPass;
            $mail->SMTPSecure = ($smtpPort === 465) ? PHPMailer::ENCRYPTION_SMTPS : PHPMailer::ENCRYPTION_STARTTLS;
            $mail->Port = $smtpPort;
            $mail->Timeout = 12;

            $mail->setFrom($fromEmail !== '' ? $fromEmail : $smtpUser, $fromName);
            $mail->addAddress($toEmail);
            $mail->Subject = $subject;
            $mail->Body = $body;
            $mail->send();
            return ['ok' => true, 'message' => ''];
        } catch (Exception $e) {
            return [
                'ok' => false,
                'message' => 'Unable to send OTP email via SMTP (' . $smtpHost . ':' . $smtpPort . '). On Render Free tier, use BREVO_API_KEY over HTTPS instead of SMTP.',
            ];
        }
    }

    public function forgetAction()
    {
        $request = Mage::getModel('core/request');
        $email = trim((string) $request->getParam('email'));

        $customer = Mage::getModel('customer/account')
            ->getCollection()
            ->addFieldToFilter('email', ['=' => $email])
            ->getdata();

        if (empty($customer)) {
            Mage::getSingleton('core/message')->addMessage('error', 'No customer account was found for that email address.');
            header("Location: " . Mage::getBaseUrl() . "customer/account/forgetpassword");
            exit();
        }

        $otp = random_int(1000, 9999);
        $sendResult = $this->_sendOtpEmail($email, $otp);
        if (!empty($sendResult['ok'])) {
            $session = Mage::getSingleton('core/session');
            $session->set('otp', $otp);
            $session->set('otp_time', time());
            $session->set('email', $email);
            Mage::getSingleton('core/message')->addMessage('success', 'A 4-digit verification code has been sent to your email.');
            header("Location: " . Mage::getBaseUrl() . "customer/account/verifyotp");
            exit();
        }

        Mage::getSingleton('core/message')->addMessage('error', $sendResult['message']);
        header("Location: " . Mage::getBaseUrl() . "customer/account/forgetpassword");
        exit();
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
        $enteredOtp = trim((string) $request->getParam('otp'));


        if (empty($enteredOtp)) {
            Mage::getSingleton('core/message')->addMessage('error', 'Please enter the 4-digit verification code.');
            header("Location: " . Mage::getBaseUrl() . "customer/account/verifyotp");
            exit();
        }

        $session = Mage::getSingleton('core/session');
        $storedOtp = $session->get('otp');
        $otpTime = $session->get('otp_time');
        $email = $session->get('email');

        if (empty($storedOtp) || empty($otpTime) || empty($email)) {
            Mage::getSingleton('core/message')->addMessage('error', 'Your verification session expired. Please request a new code.');
            header("Location: " . Mage::getBaseUrl() . "customer/account/forgetpassword");
            exit();
        }

        if (time() - $otpTime > 600) {
            Mage::getSingleton('core/message')->addMessage('error', 'Your verification code has expired. Please request a new code.');
            header("Location: " . Mage::getBaseUrl() . "customer/account/forgetpassword");
            exit();
        }

        if ($enteredOtp == $storedOtp) {
            header("Location: " . Mage::getBaseUrl() . "customer/account/createpassword");
            exit();
        } else {
            Mage::getSingleton('core/message')->addMessage('error', 'Invalid verification code. Please check your email and try again.');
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
