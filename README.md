# Bagisto GraphQL Guide

This document explains how to install, configure, and use GraphQL in Bagisto. Bagisto ships with the Lighthouse GraphQL server, giving you a flexible API for storefronts, admin tools, and integrations.

## Overview
- **Server**: [`nuwave/lighthouse`](https://lighthouse-php.com)
- **Endpoint**: `POST /graphql`
- **Schema**: Located in your application; resolvers and types live under `app/GraphQL/`

## Prerequisites
- PHP and Composer installed (as required by Bagisto)
- Bagisto application installed and running

## Installation
Bagisto already includes Lighthouse as a dependency. If you need to re-publish configuration or the default schema:

```bash
# Publish Lighthouse config
php artisan vendor:publish --provider="Nuwave\Lighthouse\LighthouseServiceProvider"

# Publish Lighthouse default schema (optional)
php artisan vendor:publish --tag=lighthouse-schema

# Clear and rebuild caches
php artisan optimize:clear
```

The main GraphQL HTTP endpoint will be available at `/graphql`.

## Configuration
GraphQL settings are managed via `config/lighthouse.php`. Common options:
- **Route prefix**: Change the HTTP endpoint path.
- **Schema path**: Point Lighthouse to your schema file(s).
- **Security**: Enable/disable introspection, set validation rules.

After changes, run:

```bash
php artisan optimize:clear
```

## Playground (optional)
To interactively explore your schema, install the Playground package:

```bash
composer require --dev mll-lab/graphql-playground
php artisan vendor:publish --tag=graphql-playground
php artisan optimize:clear
```

Depending on configuration, you can access it at `/graphql-playground` and target `/graphql` as the endpoint.

## Making Requests
GraphQL uses a single POST endpoint. Example with `curl`:

```bash
curl -X POST http://localhost/graphql \
  -H "Content-Type: application/json" \
  -d '{
    "query": "query { __typename }"
  }'
```

Example with `fetch` in JavaScript:

```js
await fetch('/graphql', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ query: '{ __typename }' }),
});
```

## Authentication
Some queries/mutations require authentication (e.g., customer account or admin operations). Use an access token and include it in the `Authorization` header:

```bash
curl -X POST http://localhost/graphql \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <your-access-token>" \
  -d '{ "query": "{ viewer { id name } }" }'
```

Token issuance depends on your app’s auth setup (e.g., Sanctum). Obtain a token through your existing login flow and reuse for GraphQL.

## Example Operations
The exact fields depend on your schema. Typical commerce examples:

Query a list of products:

```graphql
query Products {
  products(first: 10) {
    data {
      id
      name
      sku
      price
    }
    paginatorInfo {
      total
      hasMorePages
    }
  }
}
```

Query a category by ID:

```graphql
query Category($id: ID!) {
  category(id: $id) {
    id
    name
    slug
    products(first: 5) { data { id name } }
  }
}
```

Add an item to cart (example mutation):

```graphql
mutation AddToCart($input: AddToCartInput!) {
  addToCart(input: $input) {
    cartId
    items { productId qty }
  }
}
```

Note: Names of queries/mutations (`products`, `category`, `addToCart`, input types) vary by your schema. Inspect your schema to confirm.

## Extending the Schema
Place your schema and resolvers under `app/GraphQL/` to keep changes alongside your application code.

Typical structure:
- `app/GraphQL/schema.graphql` — root schema and type definitions
- `app/GraphQL/Resolvers/*` — classes that resolve fields and mutations
- `app/GraphQL/Types/*` — custom scalar/types (if needed)

Register any custom directives or namespaces in `config/lighthouse.php` so Lighthouse can discover your resolvers.

### Minimal Resolver Example (PHP)

```php
<?php

namespace App\GraphQL\Resolvers;

class ProductResolver
{
    public function list($root, array $args)
    {
        // Return products; integrate with your repositories/models
        return \App\Models\Product::query()
            ->when(isset($args['search']), fn($q) => $q->where('name', 'like', "%{$args['search']}%"))
            ->limit($args['first'] ?? 10)
            ->get();
    }
}
```

Schema snippet referencing the resolver:

```graphql
type Product {
  id: ID!
  name: String!
  sku: String!
  price: Float!
}

type Query {
  products(first: Int = 10, search: String): [Product!]!
    @field(resolver: "App\\GraphQL\\Resolvers\\ProductResolver@list")
}
```

## Common Commands
- `php artisan optimize:clear` — clear caches after schema/config changes
- `php artisan lighthouse:validate-schema` — validate your schema (if available)
- `php artisan vendor:publish --provider="Nuwave\Lighthouse\LighthouseServiceProvider"` — publish config

## Move Config File
If your `lighthouse.php` is under `app/GraphQL/config/`, move it to Laravel's `config/` directory:

```bash
# from project root
bash app/GraphQL/move_lighthouse_config.sh
```

This script moves `app/GraphQL/config/lighthouse.php` to `config/lighthouse.php` and clears caches.

## Troubleshooting
- **404/405 at /graphql**: Check `config/lighthouse.php` route settings and web server config.
- **Unauthorized**: Ensure you send `Authorization: Bearer <token>` for protected operations.
- **Field not found**: Confirm the schema defines the field and the resolver is discoverable.
- **Caching issues**: Run `php artisan optimize:clear` after changes.

## Notes
- The exact schema provided by Bagisto can differ by version and customization.
- Use Playground or introspection to explore available fields and adjust queries accordingly.

Happy querying!