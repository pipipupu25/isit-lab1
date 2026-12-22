<?php
declare(strict_types=1);
// Перенос заявок из схемы lab8 в отдельном учебном экземпляре PostgreSQL.
define('BASE_PATH', dirname(__DIR__));
define('APP_PATH', BASE_PATH . '/app');
require APP_PATH . '/autoload.php';
require APP_PATH . '/helpers.php';

$pdo = App\Core\Database::connection();
if (!$pdo->query("SELECT to_regclass('lab8.repairs')")->fetchColumn()) {
    fwrite(STDERR, "В этой базе нет схемы lab8. Сначала восстановите учебную копию схемы из №8.\n");
    exit(2);
}
$pdo->beginTransaction();
try {
    $pdo->exec((string) file_get_contents(BASE_PATH . '/sql/import-lab8.sql'));
    $pdo->commit();
} catch (Throwable $e) {
    $pdo->rollBack();
    fwrite(STDERR, "Импорт не выполнился: " . $e->getMessage() . PHP_EOL);
    exit(1);
}
echo 'Импорт заявок из №8 выполнен.' . PHP_EOL;
