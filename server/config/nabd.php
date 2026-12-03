<?php

return [
    // A fictional contact interval for the classroom exercise.
    'interval_days' => (int) env('NABD_INTERVAL_DAYS', 90),
    'areas' => [
        'Campus' => [32.091, 20.068],
        'City centre' => [32.116, 20.064],
        'Harbour' => [32.133, 20.054],
        'Outskirts' => [32.300, 20.270],
    ],
    'hospitals' => [
        'central' => ['name' => 'Central Hospital', 'address' => 'Training wing, Gate 2', 'point' => [32.116, 20.064]],
        'harbour' => ['name' => 'Harbour Blood Bank', 'address' => 'Demo reception, Gate 1', 'point' => [32.133, 20.054]],
    ],
];
