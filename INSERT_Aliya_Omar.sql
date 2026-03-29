-- Favorite film: Interstellar

BEGIN;

WITH new_film AS (
    INSERT INTO film (
        title,
        description,
        release_year,
        language_id,
        rental_duration,
        rental_rate,
        length,
        replacement_cost,
        rating,
        special_features
    )
    VALUES (
        'Interstellar',
        'A team of explorers travels through a wormhole in space in an attempt to ensure humanity''s survival.',
        2014,
        (SELECT language_id FROM language WHERE name = 'English' LIMIT 1),
        14,
        4.99,
        169,
        19.99,
        'PG-13',
        ARRAY['Trailers','Behind the Scenes']
    )
    RETURNING film_id
),
actor_1 AS (
    INSERT INTO actor (first_name, last_name)
    VALUES ('Matthew', 'McConaughey')
    RETURNING actor_id
),
actor_2 AS (
    INSERT INTO actor (first_name, last_name)
    VALUES ('Anne', 'Hathaway')
    RETURNING actor_id
),
actor_3 AS (
    INSERT INTO actor (first_name, last_name)
    VALUES ('Jessica', 'Chastain')
    RETURNING actor_id
),
actor_4 AS (
    INSERT INTO actor (first_name, last_name)
    VALUES ('Michael', 'Caine')
    RETURNING actor_id
)

INSERT INTO film_actor (actor_id, film_id)
SELECT actor_id, (SELECT film_id FROM new_film) FROM actor_1
UNION ALL
SELECT actor_id, (SELECT film_id FROM new_film) FROM actor_2
UNION ALL
SELECT actor_id, (SELECT film_id FROM new_film) FROM actor_3
UNION ALL
SELECT actor_id, (SELECT film_id FROM new_film) FROM actor_4;


WITH inserted_film AS (
    SELECT film_id
    FROM film
    WHERE title = 'Interstellar'
    ORDER BY film_id DESC
    LIMIT 1
)
INSERT INTO inventory (film_id, store_id)
SELECT film_id, 1 FROM inserted_film
UNION ALL
SELECT film_id, 1 FROM inserted_film
UNION ALL
SELECT film_id, 2 FROM inserted_film;

COMMIT;


-- Optional checks
SELECT film_id, title, rental_duration, rental_rate, rating
FROM film
WHERE title = 'Interstellar'
ORDER BY film_id DESC;

SELECT a.actor_id, a.first_name, a.last_name, fa.film_id
FROM actor a
JOIN film_actor fa ON fa.actor_id = a.actor_id
JOIN film f ON f.film_id = fa.film_id
WHERE f.title = 'Interstellar'
ORDER BY a.actor_id;

SELECT inventory_id, film_id, store_id
FROM inventory
WHERE film_id = (
    SELECT film_id
    FROM film
    WHERE title = 'Interstellar'
    ORDER BY film_id DESC
    LIMIT 1
)
ORDER BY inventory_id;