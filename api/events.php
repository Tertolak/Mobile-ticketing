<?php
require __DIR__ . '/config.php';

function normalizeSubCategory(string $value): string
{
    $value = strtolower(trim($value));
    return match ($value) {
        'f1'                      => 'f1',
        'bioskop'                 => 'bioskop',
        'konser'                  => 'konser',
        'sepak bola', 'fifa'      => 'fifa',
        'tenis', 'tennis', 'wimbledon' => 'tennis',
        default                   => $value,
    };
}

function tiersFromJson(?string $json, int $price): array
{
    if ($json === null || $json === '') {
        return [];
    }

    $decoded = json_decode($json, true);
    if (!is_array($decoded)) {
        return [];
    }

    if (array_is_list($decoded)) {
        return array_map(static function ($tier) use ($price): array {
            return [
                'name'        => (string)($tier['name'] ?? 'Regular'),
                'description' => (string)($tier['description'] ?? ''),
                'price'       => (int)($tier['price'] ?? $price),
            ];
        }, $decoded);
    }

    $result = [];
    foreach ($decoded as $name => $tierPrice) {
        $result[] = [
            'name'        => (string)$name,
            'description' => '',
            'price'       => (int)$tierPrice,
        ];
    }
    return $result;
}

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

if ($method === 'GET') {
    $rows = $pdo->query('SELECT * FROM events ORDER BY title ASC')->fetchAll();

    $events = array_map(static function (array $row): array {
        $price = (int)$row['price'];

        return [
            'id'          => $row['id'],
            'title'       => $row['title'],
            'category'    => $row['category'],
            'subCategory' => normalizeSubCategory($row['sub_category']),
            'location'    => $row['location'],
            'date'        => $row['date_label'],
            'posterPath'  => $row['poster_path'] ?? '',
            'basePrice'   => $price,
            'duration'    => $row['duration'] ?? null,
            'rating'      => $row['rating'] ?? null,
            'tiers'       => tiersFromJson($row['packages_json'] ?? null, $price),
        ];
    }, $rows);

    respond(['success' => true, 'events' => $events]);
}

if ($method === 'POST') {
    $d = input();

    $title       = trim((string)($d['title'] ?? ''));
    $category    = trim((string)($d['category'] ?? ''));
    $subCategory = normalizeSubCategory((string)($d['subCategory'] ?? ''));
    $location    = trim((string)($d['location'] ?? ''));
    $date        = trim((string)($d['date'] ?? ''));
    $price       = (int)($d['basePrice'] ?? 0);

    if ($title === '' || $category === '' || $subCategory === '' ||
        $location === '' || $date === '' || $price <= 0) {
        respond(['success' => false, 'message' => 'Data event belum lengkap.'], 422);
    }

    $id = trim((string)($d['id'] ?? ''));
    if ($id === '') {
        $id = 'evt-' . (int) round(microtime(true) * 1000);
    }

    $tiers = $d['tiers'] ?? [];
    if (!is_array($tiers) || count($tiers) === 0) {
        $tiers = [
            ['name' => 'Standard Pass', 'description' => 'Tiket reguler sesuai jadwal', 'price' => $price],
            ['name' => 'VIP Pass', 'description' => 'Akses prioritas & posisi terbaik', 'price' => (int)round($price * 1.8)],
        ];
    }

    $stmt = $pdo->prepare(
        'INSERT INTO events
            (id, title, category, sub_category, venue, location, date_label, price,
             showtimes_json, packages_json, poster_path, duration, rating)
         VALUES
            (:id, :title, :category, :sub_category, :venue, :location, :date_label, :price,
             NULL, :packages_json, :poster_path, :duration, :rating)'
    );

    $stmt->execute([
        'id'            => $id,
        'title'         => $title,
        'category'      => $category,
        'sub_category'  => $subCategory,
        'venue'         => $location,
        'location'      => $location,
        'date_label'    => $date,
        'price'         => $price,
        'packages_json' => json_encode($tiers, JSON_UNESCAPED_UNICODE),
        'poster_path'   => (string)($d['posterPath'] ?? ''),
        'duration'      => $d['duration'] ?? null,
        'rating'        => $d['rating'] ?? null,
    ]);

    respond([
        'success' => true,
        'event' => [
            'id'          => $id,
            'title'       => $title,
            'category'    => $category,
            'subCategory' => $subCategory,
            'location'    => $location,
            'date'        => $date,
            'posterPath'  => (string)($d['posterPath'] ?? ''),
            'basePrice'   => $price,
            'duration'    => $d['duration'] ?? null,
            'rating'      => $d['rating'] ?? null,
            'tiers'       => $tiers,
        ],
    ], 201);
}

if ($method === 'DELETE') {
    $id = trim((string)($_GET['id'] ?? ''));
    if ($id === '') {
        respond(['success' => false, 'message' => 'ID event wajib diisi.'], 422);
    }

    $stmt = $pdo->prepare('DELETE FROM events WHERE id = :id');
    $stmt->execute(['id' => $id]);

    respond(['success' => true, 'deleted' => $stmt->rowCount() > 0]);
}

respond(['success' => false, 'message' => 'Method tidak didukung.'], 405);