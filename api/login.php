<?php
require __DIR__ . '/config.php';

$data = input();
$username = trim((string)($data['username'] ?? ''));
$password = (string)($data['password'] ?? '');
$role     = (string)($data['role'] ?? 'user');

if ($username === '' || $password === '') {
    respond(['success' => false, 'message' => 'Username dan password wajib diisi.'], 422);
}

$stmt = $pdo->prepare(
    'SELECT id, name, username, password, role
     FROM user
     WHERE username = :username AND role = :role
     LIMIT 1'
);
$stmt->execute(['username' => $username, 'role' => $role]);
$user = $stmt->fetch();

if (!$user || $user['password'] !== $password) {
    respond(['success' => false, 'message' => 'Username atau password salah.'], 401);
}

respond([
    'success' => true,
    'user' => [
        'id'       => $user['id'],
        'name'     => $user['name'],
        'username' => $user['username'],
        'role'     => $user['role'],
    ],
]);