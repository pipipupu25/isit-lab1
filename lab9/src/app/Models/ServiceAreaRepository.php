<?php
// app/Models/ServiceAreaRepository.php — модель проектов (таблица service_areas).

declare(strict_types=1);

namespace App\Models;

final class ServiceAreaRepository extends PgRepository
{
    protected string $table = 'service_areas';
    protected string $columns = 'id, title, description';
}
