<?php
require __DIR__ . '/config.php';

$data = input();
$name     = trim((string)($data['name'] ?? ''));
$username = trim((string)($data['username'] ?? ''));
$password = (string)($data['password'] ?? '');

if ($name === '' || $username === '' || $password === '') {
    respond(['success' => false, 'message' => 'Nama, email/username, dan password wajib diisi.'], 422);
}

$check = $pdo->prepare('SELECT id FROM user WHERE username = :username LIMIT 1');
$check->execute(['username' => $username]);
if ($check->fetch()) {
    respond(['success' => false, 'message' => 'Email/username sudah terdaftar.'], 409);
}

$id = 'USR-' . (int) round(microtime(true) * 1000);

$stmt = $pdo->prepare(
    'INSERT INTO user (id, name, username, password, role)
     VALUES (:id, :name, :username, :password, :role)'
);
$stmt->execute([
    'id'       => $id,
    'name'     => $name,
    'username' => $username,
    'password' => $password,
    'role'     => 'user',
]);

respond([
    'success' => true,
    'user' => [
        'id'       => $id,
        'name'     => $name,
        'username' => $username,
        'role'     => 'user',
    ],
], 201);