-- Number of Movie titles with the word 'Spider'
SELECT 
	COUNT(*)
FROM movies
WHERE title LIKE '%Spider%';

-- All years before 1934 recorded different from Oscars Table
SELECT
	*
FROM oscars
WHERE year < 1934;
--  All years after 1934 recorded different from Oscars Table
SELECT
	*
FROM oscars
WHERE year >= 1934;

-- Award category with the heighest number of actor nominations.
WITH CategoryRankings AS (
    SELECT 
        o.award,
        COUNT(*) AS nomination_count,
        RANK() OVER (ORDER BY COUNT(*) DESC) AS rnk
    FROM oscars o
    INNER JOIN actors a 
        ON o.name = a.actor_name
    GROUP BY o.award
)
SELECT 
    award,
    nomination_count
FROM CategoryRankings
WHERE rnk = 1;

-- Female actors with names starting with letter 'N'
SELECT
	COUNT(*)
FROM actors 
WHERE gender = 1
	AND actor_name LIKE 'N%';

-- Number of characters played by Vin Diesel
SELECT
	a.actor_name,
	COUNT(*)
FROM actors AS a
JOIN casts AS c
	ON a.actor_id = c.actor_id
WHERE actor_name = 'Vin Diesel';
	
-- Genre for the movie 'The Royal Tenenbaums'
SELECT
	m.title,
    m.original_title,
    g.genre_name
FROM movies AS m
JOIN genremap AS p
	ON m.movie_id = p.movie_id
JOIN genres AS g
	ON p.movie_id = m.movie_id AND p.genre_id = g.genre_id
WHERE m.title = 'The Royal Tenenbaums';

-- Genre with on average the lowest movie popularity score
SELECT
	m.title,
    m.original_title,
    g.genre_name,
    AVG(m.popularity) AS Average_popularity
FROM movies AS m
JOIN genremap AS p
	ON m.movie_id = p.movie_id
JOIN genres AS g
	ON p.movie_id = m.movie_id AND p.genre_id = g.genre_id
GROUP BY m.title,
    m.original_title,
    g.genre_name
ORDER BY Average_popularity ;

-- Three production movies companies with the highest movie popularity score on average
SELECT
    pc.production_company_name,
   AVG( m.popularity) AS Average_company_popularity
FROM movies AS m
JOIN productioncompanymap AS pm
	ON m.movie_id = pm.movie_id
JOIN productioncompanies AS pc
	ON pm.production_company_id =pc.production_company_id
GROUP BY pc.production_company_name
ORDER BY Average_company_popularity DESC
LIMIT 3;

-- Actor who won the Oscar for 'Actor in a Leading Role' in 2015
SELECT
	o.year,
    a.actor_name,
    O.award,
    O.winner
FROM actors AS a
JOIN oscars AS o
	ON a.actor_name = o.name
WHERE o.year = 2015
	AND award = 'Actor in a Leading Role'
    AND o.winner = 1.0;

-- Movies that are both in 'Thriller' genre and contain the word 'love' anywhere
SELECT
	COUNT(m.title),
    g.genre_name
FROM movies AS m
JOIN genremap AS p
	ON m.movie_id = p.movie_id
JOIN genres AS g
	ON p.movie_id = m.movie_id AND p.genre_id = g.genre_id
WHERE genre_name LIKE 'Thriller'
	AND m.title LIKE '%love%'
GROUP BY g.genre_name;
-- Option B
SELECT DISTINCT 
    m.movie_id,
    m.title,
    m.overview,
    g.genre_name
FROM movies m
JOIN genremap gm ON m.movie_id = gm.movie_id
JOIN genres g ON gm.genre_id = g.genre_id
WHERE g.genre_name = 'Thriller'
  AND (
        LOWER(m.title) LIKE '%love%' 
      );
-- Number of Unique Awards
SELECT DISTINCT
	award
FROM tmdb.oscars;

-- Ten oldest movies
SELECT
	*,
    DATE(release_date) AS Release_Date
FROM movies
WHERE Release_Date IS NOT NULL
ORDER BY Release_Date 
LIMIT 10;

/* Movies with range of requirements - movies that were released between '2006-08-01' and '2009-10-01', 
that have popularity score of more than 40  and budget of less than 50, 000, 000 */
SELECT
	*,
    DATE(release_date) AS Release_Date
FROM movies
WHERE Release_Date IS NOT NULL
	AND Release_Date BETWEEN '2006-08-01' AND '2009-10-01'
	AND popularity > 40 
	AND budget < 50000000
ORDER BY Release_Date;

-- DStv --Alan Rickman week
CREATE VIEW Alan_Rickman_Movie_Summary AS
SELECT
	m.title,
    m.release_date,
    m.tagline,
    m.overview
FROM actors AS a
JOIN casts AS c
	ON a.actor_id = c.actor_id
JOIN movies AS m
	ON m.movie_id = c.movie_id
WHERE a.actor_name = 'Alan Rickman';