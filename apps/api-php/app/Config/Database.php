<?php

namespace Config;

use CodeIgniter\Database\Config;

class Database extends Config
{
    public function __construct()
    {
        parent::__construct();
        if (getenv('PULSO_INTEGRATION') === '1') {
            if (ENVIRONMENT === 'production') {
                throw new \RuntimeException('Integration tests cannot run in production');
            }
            $this->default['database'] = 'pulso_test';
        }
        if (filter_var(getenv('PULSO_DB_SSL') ?: '', FILTER_VALIDATE_BOOLEAN)) {
            $ca = getenv('PULSO_DB_SSL_CA') ?: '/etc/ssl/certs/ca-certificates.crt';
            $verify = getenv('PULSO_DB_SSL_VERIFY');
            $encrypt = [
                'ssl_verify' =>
                    $verify === false ? true : filter_var($verify, FILTER_VALIDATE_BOOLEAN),
            ];
            if (is_file($ca)) {
                $encrypt['ssl_ca'] = $ca;
            }
            $this->default['encrypt'] = $encrypt;
        }
    }
    public string $filesPath = APPPATH . 'Database' . DIRECTORY_SEPARATOR;
    public string $defaultGroup = 'default';

    public array $default = [
        'DSN'      => '',
        'hostname' => 'localhost',
        'username' => '',
        'password' => '',
        'database' => '',
        'DBDriver' => 'MySQLi',
        'DBPrefix' => '',
        'pConnect' => false,
        'DBDebug'  => true,
        'charset'  => 'utf8mb4',
        'DBCollat' => 'utf8mb4_unicode_ci',
        'swapPre'  => '',
        'encrypt'  => false,
        'compress' => false,
        'strictOn' => true,
        'failover' => [],
        'port'     => 3306,
    ];

    public array $tests = [
        'DSN'      => '',
        'hostname' => '127.0.0.1',
        'username' => '',
        'password' => '',
        'database' => ':memory:',
        'DBDriver' => 'SQLite3',
        'DBPrefix' => 'db_',
        'pConnect' => false,
        'DBDebug'  => true,
        'charset'  => 'utf8',
        'DBCollat' => 'utf8_general_ci',
        'swapPre'  => '',
        'encrypt'  => false,
        'compress' => false,
        'strictOn' => false,
        'failover' => [],
        'port'     => 3306,
        'foreignKeys' => true,
        'busyTimeout' => 1000,
    ];
}
