<?php
/**
 * Local Configuration Template
 * Copy this file to app/etc/local.php and fill in your local credentials.
 * app/etc/local.php is ignored by Git so secrets stay out of version control.
 */
return [
    'smtp_host' => 'smtp.gmail.com',
    'smtp_port' => 587,
    'smtp_username' => 'your-email@gmail.com',
    'smtp_password' => 'your-gmail-app-password',
    'smtp_from_email' => 'your-email@gmail.com',
    'smtp_from_name' => 'NovaBuy Support',
    'paypal_client_id' => 'your-paypal-sandbox-client-id',
    'paypal_client_secret' => 'your-paypal-sandbox-client-secret',
    'paypal_mode' => 'sandbox',
];
