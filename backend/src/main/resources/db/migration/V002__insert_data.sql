INSERT INTO product (
    id,
    name,
    picture_url,
    price
)
VALUES (
    1,
    'Сливочная',
    'https://res.cloudinary.com/sugrobov/image/upload/v1623323635/repos/sausages/6.jpg',
    320.00
);

INSERT INTO product (
    id,
    name,
    picture_url,
    price
)
VALUES (
    2,
    'Особая',
    'https://res.cloudinary.com/sugrobov/image/upload/v1623323635/repos/sausages/5.jpg',
    179.00
);

INSERT INTO product (
    id,
    name,
    picture_url,
    price
)
VALUES (
    3,
    'Молочная',
    'https://res.cloudinary.com/sugrobov/image/upload/v1623323635/repos/sausages/4.jpg',
    225.00
);

INSERT INTO product (
    id,
    name,
    picture_url,
    price
)
VALUES (
    4,
    'Нюренбергская',
    'https://res.cloudinary.com/sugrobov/image/upload/v1623323635/repos/sausages/3.jpg',
    315.00
);

INSERT INTO product (
    id,
    name,
    picture_url,
    price
)
VALUES (
    5,
    'Мюнхенская',
    'https://res.cloudinary.com/sugrobov/image/upload/v1623323635/repos/sausages/2.jpg',
    330.00
);

INSERT INTO product (
    id,
    name,
    picture_url,
    price
)
VALUES (
    6,
    'Русская',
    'https://res.cloudinary.com/sugrobov/image/upload/v1623323635/repos/sausages/1.jpg',
    189.00
);

INSERT INTO orders (
    id,
    status,
    date_created
)
SELECT
    i,
    (ARRAY['pending', 'shipped', 'cancelled'])[FLOOR(RANDOM() * 3 + 1)],
    CAST((NOW() - (RANDOM() * (INTERVAL '90 days'))) AS DATE)
FROM generate_series(1, 10000000) AS s(i);

INSERT INTO order_product (
    quantity,
    order_id,
    product_id
)
SELECT
    FLOOR(1 + RANDOM() * 50)::INT,
    i,
    1 + FLOOR(RANDOM() * 6)::INT % 6
FROM generate_series(1, 10000000) AS s(i);
