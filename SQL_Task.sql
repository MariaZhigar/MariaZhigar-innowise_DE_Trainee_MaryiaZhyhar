-- 1. Output the number of movies in each category, sorted descending.
SELECT 
    c.name AS category_name,
    COUNT(fc.film_id) AS movie_count
FROM 
	category AS c
LEFT JOIN 
	film_category AS fc 
	ON c.category_id = fc.category_id
GROUP BY
	c.category_id
ORDER BY 
	movie_count DESC;


-- 2. Output the 10 actors whose movies rented the most, sorted in descending order.
SELECT 
    a.actor_id,
    a.first_name,
    a.last_name,
    COUNT(r.rental_id) AS total_rentals
FROM 
	actor AS a
JOIN 
	film_actor AS fa 
	ON a.actor_id = fa.actor_id
JOIN 
	inventory AS i 
	ON fa.film_id = i.film_id
JOIN 
	rental AS r 
	ON i.inventory_id = r.inventory_id -- конкретный взятый напрокат диск
GROUP BY 
	a.actor_id
ORDER BY 
	total_rentals DESC
LIMIT 10;


-- 3. Output the category of movies on which the most money was spent.
SELECT 
    c.name AS category_name,
    SUM(p.amount) AS total_spent
FROM 
	category AS c
JOIN 
	film_category AS fc 
	ON c.category_id = fc.category_id
JOIN 
	inventory AS i 
	ON fc.film_id = i.film_id
JOIN 
	rental AS r 
	ON i.inventory_id = r.inventory_id
JOIN 
	payment AS p 
	ON r.rental_id = p.rental_id
GROUP BY
	c.category_id
ORDER BY 
	total_spent DESC
LIMIT 1;


-- 4. Print the names of movies that are not in the inventory. Write a query without using the IN operator.
SELECT 
    f.title	
FROM 
	film AS f
LEFT JOIN 
	inventory AS i 
	ON f.film_id = i.film_id
WHERE 
	i.inventory_id IS NULL;


-- 5. Output the top 3 actors who have appeared the most in movies in the “Children” category.
-- If several actors have the same number of movies, output all of them.
WITH RankedActors AS (
    SELECT 
        a.actor_id,
        a.first_name,
        a.last_name,
        COUNT(f.film_id) AS children_movie_count,
        DENSE_RANK() OVER (ORDER BY COUNT(f.film_id) DESC) AS rnk
    FROM 
    	actor AS a
    JOIN 
    	film_actor AS fa 
    	ON a.actor_id = fa.actor_id
    JOIN 
    	film AS f 
    	ON fa.film_id = f.film_id
    JOIN 
    	film_category AS fc 
    	ON f.film_id = fc.film_id
    JOIN 
    	category AS c 
    	ON fc.category_id = c.category_id
    WHERE 
    	c.name = 'Children'
    GROUP BY
    	a.actor_id
)
SELECT 
    actor_id,
    first_name,
    last_name,
    children_movie_count
FROM 
	RankedActors
WHERE 
	rnk <= 3
ORDER BY 
	children_movie_count DESC, last_name, first_name;


-- 6. Output cities with the number of active and inactive customers (active - customer.active = 1).
-- Sort by the number of inactive customers in descending order.
SELECT 
    ci.city,
    SUM(CASE WHEN cu.active = 1 THEN 1 ELSE 0 END) AS active_customers,
    SUM(CASE WHEN cu.active = 0 THEN 1 ELSE 0 END) AS inactive_customers
FROM 
	city AS ci
JOIN 
	address AS a 
	ON ci.city_id = a.city_id
JOIN 
	customer AS cu 
	ON a.address_id = cu.address_id
GROUP BY 
	ci.city_id
ORDER BY 
	inactive_customers DESC;


-- 7. Output the category of movies that have the highest number of total rental hours in the city
-- (customer.address_id in this city) and that start with the letter “a”.
-- Do the same for cities that have a “-” in them. Write everything in one query.
-- 1. Самая популярная категория в городах на букву "A"
(
    SELECT 
        'Starts with A' AS city_group,
        c.name AS category_name,
        SUM(EXTRACT(EPOCH FROM (r.return_date - r.rental_date)) / 3600) AS total_hours -- EXTRACT(EPOCH FROM ...) — переводит этот интервал в секунды
    FROM 
    	city AS ci
    JOIN 
    	address AS a 
    	ON ci.city_id = a.city_id
    JOIN 
    	customer AS cu 
    	ON a.address_id = cu.address_id
    JOIN 
    	rental AS r 
    	ON cu.customer_id = r.customer_id
    JOIN
    	inventory AS i 
    	ON r.inventory_id = i.inventory_id
    JOIN 
    	film_category AS fc 
    	ON i.film_id = fc.film_id
    JOIN 
    	category AS c 
    	ON fc.category_id = c.category_id
    WHERE 
    	r.return_date IS NOT NULL
      	AND ci.city LIKE 'A%' -- % означает любые символы после неё
    GROUP BY 
    	c.name
    ORDER BY 
    	total_hours DESC
    LIMIT 1
)

UNION ALL

-- 2. Самая популярная категория в городах с дефисом "-"
(
    SELECT 
        'Contains -' AS city_group,
        c.name AS category_name,
        SUM(EXTRACT(EPOCH FROM (r.return_date - r.rental_date)) / 3600) AS total_hours
    FROM 
    	city AS ci
    JOIN 
    	address AS a 
    	ON ci.city_id = a.city_id
    JOIN 
    	customer AS cu 
    	ON a.address_id = cu.address_id
    JOIN 
    	rental AS r 
    	ON cu.customer_id = r.customer_id
    JOIN 
    	inventory AS i 
    	ON r.inventory_id = i.inventory_id
    JOIN 
    	film_category AS fc 
    	ON i.film_id = fc.film_id
    JOIN 
    	category c ON 
    	fc.category_id = c.category_id
    WHERE 
    	r.return_date IS NOT NULL
     	 AND ci.city LIKE '%-%'
    GROUP BY 
    	c.name
    ORDER BY 
    	total_hours DESC
    LIMIT 1
);