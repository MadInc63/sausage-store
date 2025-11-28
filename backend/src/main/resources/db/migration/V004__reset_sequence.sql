SELECT setval('product_id_seq', COALESCE((SELECT MAX(id) FROM product), 1), true);
SELECT setval('orders_id_seq', COALESCE((SELECT MAX(id) FROM orders), 1), true);
