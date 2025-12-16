<?php

namespace App\GraphQL\Queries;

use Webkul\Product\Models\Product;

class ProductQuery
{
    public function __invoke()
    {
        return Product::all();
    }
}
