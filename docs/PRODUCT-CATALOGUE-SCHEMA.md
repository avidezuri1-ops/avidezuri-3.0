# AVIDEZURI 3.0 product catalogue

The storefront reads `data/products.json`. It intentionally starts with an empty products array. Do not copy AVIDEZURI 2.0 product data, prices, availability or delivery rules into 3.0 without the owner's explicit confirmation.

## Product record

```json
{
  "id": "stable-product-id",
  "slug": "fragrance-slug",
  "name": "Confirmed product name",
  "category": "Eau de Parfum",
  "description": "Approved product description",
  "notes": ["Top note", "Heart note", "Base note"],
  "image": "/images/products/approved-image.webp",
  "active": true,
  "price": 0,
  "variants": [
    { "sizeMl": 30, "price": 0, "sku": "SKU-30" }
  ]
}
```

Only add verified product names, descriptions, images, sizes, prices and stock status. Price and variant structure will be normalized before the checkout/database milestone.

## Data contract

- `schemaVersion`: integer schema version.
- `currency`: ISO-style currency code; currently set to PKR as the intended market currency, not a product price claim.
- `products`: array of product records.
- `active=false`: product is hidden from the public catalogue.
- Product identifiers and slugs must be unique.

The JSON file is a temporary content source for the frontend foundation. The production source of truth will move to the isolated AVIDEZURI 3.0 database and admin workflow in a later milestone.
