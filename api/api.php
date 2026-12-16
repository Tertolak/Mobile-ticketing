<?php
// Satu pintu untuk aplikasi Flutter: login, register, dan create_booking.
// Aplikasi mengirim JSON berisi "action", lalu file ini menulis/membaca MariaDB.
require __DIR__ . '/config.php';

$data   = input();
$action = (string)($data['action'] ?? '');

// Aplikasi hanya membaca "success" dan "message", jadi selalu HTTP 200.
function fail(string $message): void
{
    respond(['success' => false, 'message' => $message]);
}

try {
    if ($action === 'login') {
        $username = trim((string)($data['username'] ?? ''));
        $password = (string)($data['password'] ?? '');

        if ($username === '' || $password === '') {
            fail('Username dan password wajib diisi.');
        }

        // boleh login pakai username atau email
        $stmt = $pdo->prepare(
            'SELECT id, name, username, email, password, role
             FROM user
             WHERE username = :u OR email = :u
             LIMIT 1'
        );
        $stmt->execute(['u' => $username]);
        $user = $stmt->fetch();

        if (!$user || $user['password'] !== $password) {
            fail('Username atau password salah.');
        }

        respond([
            'success' => true,
            'user' => [
                'id'       => $user['id'],
                'name'     => $user['name'],
                'username' => $user['username'],
                'email'    => $user['email'] ?? ($user['username'] . '@passly.id'),
                'role'     => $user['role'],
            ],
        ]);
    }

    if ($action === 'register') {
        $username = trim((string)($data['username'] ?? ''));
        $email    = trim((string)($data['email'] ?? ''));
        $password = (string)($data['password'] ?? '');

        if ($username === '' || $email === '' || $password === '') {
            fail('Username, email, dan password wajib diisi.');
        }

        $cek = $pdo->prepare('SELECT id FROM user WHERE username = :u OR email = :e LIMIT 1');
        $cek->execute(['u' => $username, 'e' => $email]);
        if ($cek->fetch()) {
            fail('Username atau email sudah terdaftar.');
        }

        $id = 'USR-' . (int) round(microtime(true) * 1000);

        $stmt = $pdo->prepare(
            'INSERT INTO user (id, name, username, email, password, role)
             VALUES (:id, :name, :username, :email, :password, :role)'
        );
        $stmt->execute([
            'id'       => $id,
            'name'     => $username,
            'username' => $username,
            'email'    => $email,
            'password' => $password,
            'role'     => 'user',
        ]);

        respond([
            'success' => true,
            'user' => [
                'id'       => $id,
                'name'     => $username,
                'username' => $username,
                'email'    => $email,
                'role'     => 'user',
            ],
        ]);
    }

    if ($action === 'create_booking') {
        $code     = trim((string)($data['booking_code'] ?? ''));
        $invoice  = trim((string)($data['invoice_number'] ?? ''));
        $customer = trim((string)($data['customer_name'] ?? ''));
        $method   = trim((string)($data['payment_method'] ?? ''));
        $total    = (int)($data['total_amount'] ?? 0);
        $items    = (string)($data['items_json'] ?? '');
        $status   = trim((string)($data['status'] ?? 'CONFIRMED'));

        if ($code === '' || $invoice === '' || $customer === '' || $method === '') {
            fail('Data booking belum lengkap.');
        }
        if (json_decode($items) === null) {
            fail('items_json bukan JSON yang valid.');
        }

        $stmt = $pdo->prepare(
            'INSERT INTO bookings
                (booking_code, invoice_number, customer_name, payment_method,
                 total_amount, items_json, status)
             VALUES
                (:code, :invoice, :customer, :method, :total, :items, :status)'
        );
        $stmt->execute([
            'code'     => $code,
            'invoice'  => $invoice,
            'customer' => $customer,
            'method'   => $method,
            'total'    => $total,
            'items'    => $items,
            'status'   => $status,
        ]);

        respond(['success' => true, 'booking_code' => $code]);
    }

    fail('Action tidak dikenal: ' . $action);
} catch (PDOException $e) {
    if ($e->getCode() === '23000') {
        fail('Data sudah ada (kode booking atau username dobel).');
    }
    fail('Database error: ' . $e->getMessage());
}
