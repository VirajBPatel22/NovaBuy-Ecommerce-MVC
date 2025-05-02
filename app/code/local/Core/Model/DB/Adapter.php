<?php
class Core_Model_DB_Adapter
{
    protected $_config = [
        "hostname" => "localhost",
        "dbname" => "ccc",
        "username" => "root",
        "password" => "",
        "port" => 3306,
        "ssl" => false,
        "ssl_ca" => ""
    ];
    public $connect = null;
    public function connect()
    {
        if ($this->connect == null) {
            $localFile = Mage::getBaseDir() . '/app/etc/local.php';
            $local = is_file($localFile) ? (array) require $localFile : [];

            $host = getenv('DB_HOST') ?: ($local['db_host'] ?? $this->_config["hostname"]);
            $db   = getenv('DB_NAME') ?: ($local['db_name'] ?? $this->_config["dbname"]);
            $user = getenv('DB_USER') ?: ($local['db_user'] ?? $this->_config["username"]);
            $passEnv = getenv('DB_PASS');
            $pass = ($passEnv !== false) ? $passEnv : ($local['db_pass'] ?? $this->_config["password"]);
            $port = (int) (getenv('DB_PORT') ?: ($local['db_port'] ?? $this->_config["port"]));

            $sslEnv = getenv('DB_SSL');
            $sslRaw = ($sslEnv !== false && $sslEnv !== '') ? $sslEnv : ($local['db_ssl'] ?? $this->_config["ssl"]);
            $sslNormalized = strtolower((string) $sslRaw);
            $skipSslVerify = in_array($sslNormalized, ['skip-verify', 'no-verify', 'insecure'], true);
            $useSsl = $skipSslVerify || ($sslRaw === true || $sslRaw === 1 || $sslRaw === '1' || $sslNormalized === 'true' || $sslNormalized === 'required');
            $caVal = trim((string) (getenv('DB_SSL_CA') ?: ($local['db_ssl_ca'] ?? $this->_config["ssl_ca"])));

            $conn = mysqli_init();
            $flags = 0;
            if ($useSsl) {
                $defaultCa = '/etc/ssl/certs/ca-certificates.crt';
                $resolvedCa = null;
                if ($caVal !== '' && strpos($caVal, '-----BEGIN CERTIFICATE-----') !== false) {
                    $tmpCa = rtrim(sys_get_temp_dir(), DIRECTORY_SEPARATOR) . DIRECTORY_SEPARATOR . 'novabuy-db-ca.pem';
                    if (!is_file($tmpCa) || file_get_contents($tmpCa) !== $caVal) {
                        @file_put_contents($tmpCa, $caVal);
                    }
                    $resolvedCa = is_file($tmpCa) ? $tmpCa : null;
                } elseif ($caVal !== '' && is_file($caVal)) {
                    $resolvedCa = $caVal;
                } elseif (is_file($defaultCa)) {
                    $resolvedCa = $defaultCa;
                }
                mysqli_ssl_set($conn, null, null, $resolvedCa, null, null);
                $flags = defined('MYSQLI_CLIENT_SSL') ? MYSQLI_CLIENT_SSL : 0;
                if ($skipSslVerify && defined('MYSQLI_CLIENT_SSL_DONT_VERIFY_SERVER_CERT')) {
                    $flags |= MYSQLI_CLIENT_SSL_DONT_VERIFY_SERVER_CERT;
                }
            }

            mysqli_real_connect($conn, $host, $user, $pass, $db, $port, null, $flags);
            $this->connect = $conn;
            mysqli_query($this->connect, "SET SESSION sql_mode = ''");
        }
        return $this->connect;
    }
    public function featchAll($query)
    {
        
        $result = mysqli_query($this->connect(), $query);

        $data = [];
        while ($row = $result->fetch_assoc()) {
            $data[] = $row;
        }
        return $data;
    }
    public function fetchCol($query, $columnName)
    {
        $result = mysqli_query($this->connect(), $query);
        $data = [];
        while ($row = $result->fetch_assoc()) {
            $data[] = $row[$columnName];
        }
        return $data;
    }
    public function feachRow($query)
    {        
        $result = mysqli_query($this->connect(), $query);

        while ($row = $result->fetch_assoc()) {
            
            return $row;
        }
    }
    public function insert($query)
    {
        
        $result = mysqli_query($this->connect(), $query);
        
        while ($result) {
            return mysqli_insert_id($this->connect());
        }
        return false;
    }
    public function query($query)
    {
        $result = mysqli_query($this->connect(), $query);
        return $result;
    }
}
