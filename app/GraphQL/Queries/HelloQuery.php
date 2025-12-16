<?php

namespace App\GraphQL\Queries;

class HelloQuery
{
    public function __invoke()
    {
        return "Hello Bagisto GraphQL 🚀";
    }
}