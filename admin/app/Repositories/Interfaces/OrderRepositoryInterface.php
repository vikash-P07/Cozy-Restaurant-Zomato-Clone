<?php

namespace App\Repositories\Interfaces;

interface OrderRepositoryInterface
{
    public function findById(int $id);
    public function getActiveOrdersForUser(int $userId);
    public function createOrder(array $data);
    public function updateStatus(int $orderId, string $status);
}
