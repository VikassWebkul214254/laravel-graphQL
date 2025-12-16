<?php

namespace App\GraphQL\Mutations;

use Webkul\Product\Models\ProductReview;

class AddReview
{
    public function __invoke($_, array $args)
    {
        ProductReview::create([
            'product_id'  => $args['product_id'],
            'rating'      => $args['rating'],
            'comment'     => $args['comment'],
            'status'      => 'pending',
            'customer_id' => $args['customer_id'],
        ]);

        return true;
    }
}
