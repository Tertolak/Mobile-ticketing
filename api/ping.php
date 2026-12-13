<?php
require __DIR__ . '/config.php';

respond([
    'success' => true,
    'message' => 'API jalan dan database terhubung',
    'server'  => $pdo->query('SELECT VERSION()')->fetchColumn(),
]);