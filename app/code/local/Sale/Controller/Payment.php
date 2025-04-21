<?php
class Sale_Controller_Payment
{
    public function paymentAction()
    {
        $cartModel = Mage::getSingleton("checkout/session")->getCart();
        $rawTotal = (float) $cartModel->getTotalAmount();

        if (!$cartModel->getCartId() || $rawTotal <= 0) {
            Mage::getSingleton('core/message')->addMessage(
                'warning',
                'Your cart is empty or has a zero total. Please add items before checking out with PayPal.'
            );
            header("Location: " . Mage::getBaseUrl() . "checkout/cart/index");
            exit();
        }

        $usdTotal = number_format(max(0.01, round($rawTotal * 0.001, 2)), 2, '.', '');
        $paypal = new Paypal_Init();

        $orderPayload = [
            'intent' => 'CAPTURE',
            'purchase_units' => [
                [
                    'reference_id' => 'CART-' . $cartModel->getCartId(),
                    'description' => 'Payment for NovaBuy Cart #' . $cartModel->getCartId(),
                    'amount' => [
                        'currency_code' => 'USD',
                        'value' => $usdTotal,
                    ],
                ],
            ],
            'application_context' => [
                'brand_name' => 'NovaBuy',
                'landing_page' => 'LOGIN',
                'user_action' => 'PAY_NOW',
                'return_url' => Mage::getBaseUrl() . 'sale/payment/success/',
                'cancel_url' => Mage::getBaseUrl() . 'sale/payment/cancle/',
            ],
        ];

        $response = $paypal->requestV2('POST', '/v2/checkout/orders', $orderPayload);

        if (!empty($response['ok']) && !empty($response['body']['links'])) {
            foreach ($response['body']['links'] as $link) {
                if (isset($link['rel'], $link['href']) && ($link['rel'] === 'approve' || $link['rel'] === 'payer-action')) {
                    header("Location: " . $link['href']);
                    exit();
                }
            }
        }

        $detail = !empty($response['message']) ? $response['message'] : 'Unable to initialize PayPal checkout.';
        Mage::getSingleton('core/message')->addMessage(
            'error',
            'PayPal Sandbox error: ' . $detail . ' You can choose Cash on Delivery or configure your PayPal Sandbox credentials in app/etc/local.php.'
        );
        header("Location: " . Mage::getBaseUrl() . "checkout/shipping/index");
        exit();
    }

    public function cancleAction()
    {
        Mage::getSingleton('core/message')->addMessage('warning', 'Payment was cancelled.');
        header("Location: " . Mage::getBaseUrl() . "checkout/cart/index");
        exit();
    }

    public function successAction()
    {
        $paypal = new Paypal_Init();

        // PayPal Orders v2 return flow (?token=<ORDER_ID>&PayerID=...)
        if (!empty($_GET['token']) && empty($_GET['paymentId'])) {
            $orderId = trim((string) $_GET['token']);
            $capture = $paypal->requestV2('POST', '/v2/checkout/orders/' . rawurlencode($orderId) . '/capture');

            $captureId = $capture['body']['purchase_units'][0]['payments']['captures'][0]['id'] ?? null;
            $status = $capture['body']['status'] ?? '';

            if (!empty($capture['ok']) && ($status === 'COMPLETED' || !empty($captureId))) {
                $txId = $captureId ? $captureId : $orderId;
                header("Location: " . Mage::getBaseUrl() . "checkout/order/placeorder/?Transaction_id=" . urlencode($txId));
                exit();
            }

            $detail = !empty($capture['message']) ? $capture['message'] : 'PayPal order capture failed.';
            Mage::getSingleton('core/message')->addMessage('error', 'PayPal capture failed: ' . $detail);
            header("Location: " . Mage::getBaseUrl() . "checkout/cart/index");
            exit();
        }

        // Fallback for legacy v1 return query (?paymentId=...&PayerID=...)
        if (!isset($_GET['paymentId'], $_GET['PayerID'])) {
            Mage::getSingleton('core/message')->addMessage('error', 'Invalid PayPal confirmation parameters.');
            header("Location: " . Mage::getBaseUrl() . "checkout/cart/index");
            exit();
        }

        $apiContext = $paypal->getApiContext();
        $paymentId = $_GET['paymentId'];
        $payerId = $_GET['PayerID'];

        $payment = PayPal\Api\Payment::get($paymentId, $apiContext);
        $execution = new PayPal\Api\PaymentExecution();
        $execution->setPayerId($payerId);

        try {
            $payment->execute($execution, $apiContext);
        } catch (Exception $ex) {
            Mage::getSingleton('core/message')->addMessage('error', 'Payment execution failed: ' . $ex->getMessage());
            header("Location: " . Mage::getBaseUrl() . "checkout/cart/index");
            exit();
        }

        header("Location: " . Mage::getBaseUrl() . "checkout/order/placeorder/?Transaction_id=" . urlencode($payment->getId()));
        exit();
    }

    public function refundAction()
    {
        $orderId = Mage::getModel('core/request')->getQuery('order_id');
        $paymentModel = Mage::getModel('sale/order_payment')->load($orderId, 'order_id');

        if ($paymentModel->getPaymentMethod() == 'Paypal') {
            $refundUsd = max(0.01, round(((float) $paymentModel->getAmount()) * 0.001, 2));
            $status = $this->refund($paymentModel->getTransactionId(), $refundUsd);
            if ($status) {
                $paymentModel->setStatus('refund')->save();
                Mage::getSingleton('core/message')->addMessage('success', 'Refund processed successfully!');
            } else {
                Mage::getSingleton('core/message')->addMessage('error', 'PayPal refund failed. Check sandbox transaction or credentials.');
            }
        } else {
            if ($paymentModel->setStatus('refund')->save()) {
                Mage::getSingleton('core/message')->addMessage('success', 'Refund processed successfully!');
            } else {
                Mage::getSingleton('core/message')->addMessage('error', 'Refund unsuccessful!');
            }
        }
        header('Location: ' . Mage::getBaseUrl() . 'checkout/order/yourOrder');
        exit();
    }

    public function refund($transactionId, $refundAmount)
    {
        if (empty($transactionId)) {
            return 0;
        }

        $paypal = new Paypal_Init();

        // Legacy v1 PayPal payment IDs start with PAY- or PAYID-
        if (strpos($transactionId, 'PAY-') === 0 || strpos($transactionId, 'PAYID-') === 0) {
            return $this->_refundLegacyV1($paypal->getApiContext(), $transactionId, $refundAmount);
        }

        $refundPayload = [
            'amount' => [
                'value' => number_format((float) $refundAmount, 2, '.', ''),
                'currency_code' => 'USD',
            ],
            'note_to_payer' => 'Refund from NovaBuy',
        ];

        $response = $paypal->requestV2(
            'POST',
            '/v2/payments/captures/' . rawurlencode($transactionId) . '/refund',
            $refundPayload,
            ['PayPal-Request-Id: ' . uniqid('nv-refund-', true)]
        );

        return !empty($response['ok']) ? 1 : 0;
    }

    protected function _refundLegacyV1($apiContext, $paymentId, $refundAmount)
    {
        try {
            $payment = \PayPal\Api\Payment::get($paymentId, $apiContext);
            $transactions = $payment->getTransactions();
            if (empty($transactions)) {
                return 0;
            }
            $relatedResources = $transactions[0]->getRelatedResources();
            if (empty($relatedResources)) {
                return 0;
            }
            $sale = $relatedResources[0]->getSale();
            if (!$sale) {
                return 0;
            }

            $refund = new \PayPal\Api\Refund();
            $amount = new \PayPal\Api\Amount();
            $amount->setCurrency('USD')->setTotal(number_format((float) $refundAmount, 2, '.', ''));
            $refund->setAmount($amount);

            $sale->refund($refund, $apiContext);
            return 1;
        } catch (Exception $ex) {
            return 0;
        }
    }
}
