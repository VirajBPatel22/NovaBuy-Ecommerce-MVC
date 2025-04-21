<?php
class Paypal_Init
{
    /**
     * PayPal REST API Credentials loaded from environment variables or app/etc/local.php.
     * Copy app/etc/local.example.php to app/etc/local.php for local Sandbox checkout.
     */
    protected $_localConfig = null;

    public function __construct()
    {
    }

    protected function _getConfig($envKey, $localKey, $default = '')
    {
        $envVal = getenv($envKey);
        if ($envVal !== false && $envVal !== '') {
            return $envVal;
        }
        if ($this->_localConfig === null) {
            $localFile = dirname(__DIR__, 2) . '/app/etc/local.php';
            $this->_localConfig = is_file($localFile) ? (array) require $localFile : [];
        }
        return isset($this->_localConfig[$localKey]) && $this->_localConfig[$localKey] !== ''
            ? $this->_localConfig[$localKey]
            : $default;
    }

    public function getClientId()
    {
        return $this->_getConfig('PAYPAL_CLIENT_ID', 'paypal_client_id');
    }

    public function getClientSecret()
    {
        return $this->_getConfig('PAYPAL_CLIENT_SECRET', 'paypal_client_secret');
    }

    public function getMode()
    {
        return $this->_getConfig('PAYPAL_MODE', 'paypal_mode', 'sandbox');
    }

    public function getApiBaseUrl()
    {
        return ($this->getMode() === 'live')
            ? 'https://api-m.paypal.com'
            : 'https://api-m.sandbox.paypal.com';
    }

    public function getApiContext()
    {
        $paypal = new Paypal\Rest\ApiContext(
            new PayPal\Auth\OAuthTokenCredential(
                $this->getClientId(),
                $this->getClientSecret()
            )
        );

        $logPath = rtrim(sys_get_temp_dir(), DIRECTORY_SEPARATOR) . DIRECTORY_SEPARATOR . 'novabuy-paypal.log';
        $paypal->setConfig([
            'mode' => $this->getMode(),
            'http.ConnectionTimeOut' => 30,
            'log.LogEnabled' => false,
            'log.FileName' => $logPath,
            'log.LogLevel' => 'ERROR',
        ]);
        return $paypal;
    }

    protected function _execCurl($url, array $headers, $postFields = null, $basicAuth = null)
    {
        if (!function_exists('curl_init')) {
            return [
                'status' => 0,
                'body' => null,
                'error' => 'PHP cURL extension is not enabled.',
            ];
        }

        $run = function ($caPath = null) use ($url, $headers, $postFields, $basicAuth) {
            $ch = curl_init($url);
            curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
            curl_setopt($ch, CURLOPT_CONNECTTIMEOUT, 15);
            curl_setopt($ch, CURLOPT_TIMEOUT, 30);
            curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
            if ($basicAuth !== null) {
                curl_setopt($ch, CURLOPT_USERPWD, $basicAuth);
            }
            if ($postFields !== null) {
                curl_setopt($ch, CURLOPT_POST, true);
                curl_setopt($ch, CURLOPT_POSTFIELDS, $postFields);
            }
            if ($caPath !== null && file_exists($caPath)) {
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
            $caFile = file_exists(__DIR__ . '/Core/cacert.pem')
                ? __DIR__ . '/Core/cacert.pem'
                : dirname(__DIR__) . '/PayPal/Core/cacert.pem';
            list($raw, $errno, $err, $status) = $run($caFile);
        }

        if ($errno) {
            return [
                'status' => 0,
                'body' => null,
                'error' => 'cURL error (' . $errno . '): ' . $err,
            ];
        }

        $decoded = is_string($raw) ? json_decode($raw, true) : null;
        return [
            'status' => $status,
            'body' => is_array($decoded) ? $decoded : ['raw' => $raw],
            'error' => null,
        ];
    }

    public function getAccessToken()
    {
        $res = $this->_execCurl(
            $this->getApiBaseUrl() . '/v1/oauth2/token',
            ['Accept: application/json', 'Accept-Language: en_US', 'Content-Type: application/x-www-form-urlencoded'],
            'grant_type=client_credentials',
            $this->getClientId() . ':' . $this->getClientSecret()
        );

        if ($res['error']) {
            return ['ok' => false, 'message' => $res['error']];
        }
        if ($res['status'] >= 200 && $res['status'] < 300 && !empty($res['body']['access_token'])) {
            return ['ok' => true, 'access_token' => $res['body']['access_token']];
        }

        return [
            'ok' => false,
            'status' => $res['status'],
            'message' => $this->extractErrorMessage($res['body'], $res['status'], 'OAuth authentication failed'),
        ];
    }

    public function requestV2($method, $endpointPath, array $payload = null, array $extraHeaders = [])
    {
        $auth = $this->getAccessToken();
        if (empty($auth['ok'])) {
            return [
                'ok' => false,
                'status' => isset($auth['status']) ? $auth['status'] : 0,
                'body' => null,
                'message' => $auth['message'],
            ];
        }

        $headers = array_merge([
            'Content-Type: application/json',
            'Authorization: Bearer ' . $auth['access_token'],
            'Prefer: return=representation',
        ], $extraHeaders);

        $jsonPayload = null;
        if (strtoupper($method) === 'POST') {
            $jsonPayload = ($payload === null) ? '{}' : json_encode($payload);
        }

        $res = $this->_execCurl(
            $this->getApiBaseUrl() . $endpointPath,
            $headers,
            $jsonPayload
        );

        if ($res['error']) {
            return ['ok' => false, 'status' => 0, 'body' => null, 'message' => $res['error']];
        }

        $ok = ($res['status'] >= 200 && $res['status'] < 300);
        return [
            'ok' => $ok,
            'status' => $res['status'],
            'body' => $res['body'],
            'message' => $ok ? '' : $this->extractErrorMessage($res['body'], $res['status'], 'PayPal request failed'),
        ];
    }

    public function extractErrorMessage($body, $status, $fallback)
    {
        if (is_array($body)) {
            if (!empty($body['details'][0]['description'])) {
                return $body['details'][0]['description'] . (!empty($body['details'][0]['issue']) ? ' (' . $body['details'][0]['issue'] . ')' : '');
            }
            if (!empty($body['error_description'])) {
                return $body['error_description'];
            }
            if (!empty($body['message'])) {
                return $body['message'];
            }
        }
        return $fallback . ($status ? ' (HTTP ' . $status . ')' : '');
    }
}

