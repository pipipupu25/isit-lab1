<?php
declare(strict_types=1);
define('BASE_PATH', dirname(__DIR__));
define('APP_PATH', BASE_PATH . '/app');
require APP_PATH . '/autoload.php';
require APP_PATH . '/helpers.php';
$pdo = App\Core\Database::connection();
$cases = [
    'заявка связывает клиента и исполнителя' => "SELECT count(*)=1 FROM repairs r JOIN clients c ON c.id=r.client_id JOIN executors e ON e.id=r.executor_id WHERE r.id=1",
    'заявка хранит место неисправности' => "SELECT asset_location='Кабинет 104' FROM repairs WHERE id=1",
    'заявка без назначения допустима' => "SELECT count(*)>0 FROM repairs WHERE executor_id IS NULL",
];
$bad = 0;
foreach ($cases as $name => $sql) {
    $ok = (bool) $pdo->query($sql)->fetchColumn();
    $bad += $ok ? 0 : 1;
    printf("%s %s\n", $ok ? 'PASS' : 'FAIL', $name);
}
printf("Итого: %d прошло, %d не прошло\n", count($cases)-$bad, $bad);
exit($bad === 0 ? 0 : 1);
