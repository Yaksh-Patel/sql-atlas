CREATE TABLE products (
    product_id int PRIMARY KEY,
    name       text NOT NULL,
    kind       text NOT NULL,
    list_price numeric(10,2)
);

CREATE TABLE bundle_components (
    bundle_id    int NOT NULL REFERENCES products (product_id),
    component_id int NOT NULL REFERENCES products (product_id),
    quantity     int NOT NULL,
    PRIMARY KEY (bundle_id, component_id)
);
