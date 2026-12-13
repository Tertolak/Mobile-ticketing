<?php
require __DIR__ . '/config.php';

function mapBooking(array $row): array
{
    return [
        'orderCode'     => $row['booking_code'],
        'userName'      => $row['customer_name'],
        'paymentMethod' => $row['payment_method'],
        'bankName'      => $row['bank_name'] ?? null,
        'vaOrQrCode'    => $row['invoice_number'],
        'totalAmount'   => (int)$row['total_amount'],
        'items'         => json_decode($row['items_json'] ?? '[]', true) ?: [],
        'status'        => $row['status'],
        'createdAt'     => $row['created_at'],
    ];
}

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

if ($method === 'GET') {
    $userName = trim((string)($_GET['user'] ?? ''));

    if ($userName !== '') {
        $stmt = $pdo->prepare(
            'SELECT * FROM bookings WHERE customer_name = :name ORDER BY id DESC'
        );
        $stmt->execute(['name' => $userName]);
    } else {
        $stmt = $pdo->query('SELECT * FROM bookings ORDER BY id DESC');
    }

    respond([
        'success' => true,
        'orders'  => array_map('mapBooking', $stmt->fetchAll()),
    ]);
}

if ($method === 'POST') {
    $d = input();

    $customerName  = trim((string)($d['customerName'] ?? ''));
    $paymentMethod = (string)($d['paymentMethod'] ?? 'QR');
    $bankName      = $paymentMethod === 'VA'
        ? (string)($d['bankName'] ?? 'BCA')
        : null;
    $items = $d['items'] ?? [];

    if ($customerName === '' || !is_array($items) || count($items) === 0) {
        respond(['success' => false, 'message' => 'Data pesanan belum lengkap.'], 422);
    }

    $totalAmount = 0;
    foreach ($items as $item) {
        $totalAmount += (int)($item['totalPrice'] ?? 0);
    }

    $orderCode = 'PSL-' . random_int(1000, 9999)
        . '-' . substr((string)round(microtime(true) * 1000), -5);

    $isQr = $paymentMethod === 'QR';
    $suffix = str_pad((string)random_int(0, 99999999), 8, '0', STR_PAD_LEFT);

    $vaOrQrCode = $isQr
        ? 'QR-REDEEM-' . $orderCode
        : (($bankName === 'BNI' ? '8810 0851 ' : '8277 0851 ') . $suffix);

    $status = $isQr ? 'Paid / Ready Redeem' : 'Waiting Transfer';

    $stmt = $pdo->prepare(
        'INSERT INTO bookings
            (booking_code, invoice_number, customer_name, payment_method,
             bank_name, total_amount, items_json, status)
         VALUES
            (:code, :invoice, :name, :method,
             :bank, :total, :items, :status)'
    );

    $stmt->execute([
        'code'    => $orderCode,
        'invoice' => $vaOrQrCode,
        'name'    => $customerName,
        'method'  => $paymentMethod,
        'bank'    => $bankName,
        'total'   => $totalAmount,
        'items'   => json_encode($items, JSON_UNESCAPED_UNICODE),
        'status'  => $status,
    ]);

    respond([
        'success' => true,
        'order' => [
            'orderCode'     => $orderCode,
            'userName'      => $customerName,
            'paymentMethod' => $paymentMethod,
            'bankName'      => $bankName,
            'vaOrQrCode'    => $vaOrQrCode,
            'totalAmount'   => $totalAmount,
            'items'         => $items,
            'status'        => $status,
        ],
    ], 201);
}

if ($method === 'PATCH') {
    $d = input();

    $code   = trim((string)($d['orderCode'] ?? ($_GET['code'] ?? '')));
    $status = trim((string)($d['status'] ?? ''));

    if ($code === '' || $status === '') {
        respond(['success' => false, 'message' => 'Kode order dan status wajib diisi.'], 422);
    }

    $stmt = $pdo->prepare(
        'UPDATE bookings SET status = :status WHERE booking_code = :code'
    );
    $stmt->execute(['status' => $status, 'code' => $code]);

    respond(['success' => true, 'updated' => $stmt->rowCount() > 0]);
}

respond(['success' => false, 'message' => 'Method tidak didukung.'], 405);