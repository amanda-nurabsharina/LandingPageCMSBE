<?php
$host = getenv('DB_HOST') ?: '127.0.0.1';
$port = getenv('DB_PORT') ?: '3306';
$user = getenv('DB_USERNAME') ?: 'root';
$pass = getenv('DB_PASSWORD') ?: '';
$db   = getenv('DB_DATABASE') ?: 'forge';

echo "Waiting for database connection to $host:$port (Database: $db, User: $user)...\n";
$maxRetries = 60; // Wait up to 2 minutes (MySQL initialization can take time on 1GB VPS)

for ($i = 1; $i <= $maxRetries; $i++) {
    try {
        $pdo = new PDO("mysql:host=$host;port=$port;dbname=$db", $user, $pass, [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_TIMEOUT => 3
        ]);
        echo "Database connection established successfully!\n";
        exit(0);
    } catch (PDOException $e) {
        echo "[$i/$maxRetries] Connection failed: " . $e->getMessage() . "\n";
        sleep(2);
    }
}

echo "Database connection timeout after $maxRetries attempts!\n";
exit(1);
