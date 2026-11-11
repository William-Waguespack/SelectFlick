-- ============================================================================
-- CSE 111 Fall 2026: Project Checkpoint 2 Script
-- Project Title: Select Flick
-- Team Members: Luc Le, William Waguespack
-- File: Checkpoint2-script.sql
-- ============================================================================


-- ============================================================================
-- SCHEMA MODIFICATIONS SINCE CHECKPOINT 1
-- ============================================================================
--
-- Modifications:
-- 1. No modifications made to the Checkpoint 1 schema.
--
-- ============================================================================


-- ============================================================================
-- MEMBER CONTRIBUTIONS SUMMARY (GROUPED AT THE TOP)
-- ============================================================================
-- Identify the member contributions to each query or modification statement
-- below. Each statement must sum to 100% across the 2 team members.
--
-- SECTION 1: SIMPLE STATEMENTS
-- Statement 01: Luc: 50%, William: 50%
-- Statement 02: Luc: 50%, William: 50%
-- Statement 03: Luc: 50%, William: 50%
-- Statement 04: Luc: 50%, William: 50%
-- Statement 05: Luc: 50%, William: 50%
-- Statement 06: Luc: 50%, William: 50%
-- Statement 07: Luc: 50%, William: 50%
-- Statement 08: Luc: 50%, William: 50%
-- Statement 09: Luc: 50%, William: 50%
-- Statement 10: Luc: 50%, William: 50%
--
-- SECTION 2: INTERMEDIATE STATEMENTS
-- Statement 11: Luc: 50%, William: 50%
-- Statement 12: Luc: 50%, William: 50%
-- Statement 13: Luc: 50%, William: 50%
-- Statement 14: Luc: 50%, William: 50%
-- Statement 15: Luc: 50%, William: 50%
-- Statement 16: Luc: 50%, William: 50%
-- Statement 17: Luc: 50%, William: 50%
-- Statement 18: Luc: 50%, William: 50%
-- Statement 19: Luc: 50%, William: 50%
-- Statement 20: Luc: 50%, William: 50%
-- Statement 21: Luc: 50%, William: 50%
--
-- SECTION 3: COMPLEX STATEMENTS
-- Statement 22: Luc: 50%, William: 50%
-- Statement 23: Luc: 50%, William: 50%
-- Statement 24: Luc: 50%, William: 50%
-- Statement 25: Luc: 50%, William: 50%
-- Statement 26: Luc: 50%, William: 50%
-- Statement 27: Luc: 50%, William: 50%
-- Statement 28: Luc: 50%, William: 50%
-- Statement 29: Luc: 50%, William: 50%
-- Statement 30: Luc: 50%, William: 50%
-- Statement 31: Luc: 50%, William: 50%
-- Statement 32: Luc: 50%, William: 50%
-- ============================================================================
-- Ensure SQLite foreign key constraints are enforced
PRAGMA foreign_keys = ON;
-- Set output format for readability during evaluation
.headers on
.mode column
-- ============================================================================
-- SECTION 1: SIMPLE STATEMENTS (Roughly 10 Statements)
-- Focus: Single-table projections/filters, simple inserts/updates/deletes,
-- basic sorting, simple aggregate functions, and pattern matching.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Statement 01: Best Critic Review Filter
-- Explanation: Get the title and the rating of the movie(s) with the best critic rating.
-- ----------------------------------------------------------------------------

/*
Select m1.title, m1.avg_critic_rating 
From Movies m1
Where m1.avg_critic_rating = (Select Max(m2.avg_critic_rating) FROM Movies m2);
*/

-- ----------------------------------------------------------------------------
-- Statement 02: Long Movie Filter
-- Explanation: Find every movie longer than 120 minutes, ordered from longest to shortest runtime.
-- ----------------------------------------------------------------------------

/*
Select title, runtime
From Movies
Where runtime > 120
Order by runtime DESC;
*/

-- ----------------------------------------------------------------------------
-- Statement 03: Top 3 Movies by Public Review
-- Explanation: Find the top 3 movies with the highest average public rating.
-- ----------------------------------------------------------------------------

/*
Select title, avg_pub_rating 
From Movies
Order by avg_pub_rating DESC LIMIT 3;
*/

-- ----------------------------------------------------------------------------
-- Statement 04: Best Overall Critic and Public Review filter
-- Explanation: Find the best movie, combining both critic and public rating.
-- ----------------------------------------------------------------------------

/*
Select m1.title, (m1.avg_critic_rating + m1.avg_pub_rating)/2
From Movies m1
Where (m1.avg_critic_rating + m1.avg_pub_rating)/2 = (Select Max((m2.avg_critic_rating + m2.avg_pub_rating)/2) FROM Movies m2);
*/

-- ----------------------------------------------------------------------------
-- Statement 05: Register New User
-- Explanation: Insert a new general audience account into Users.tbl.
-- ----------------------------------------------------------------------------

/*
Insert into User (user_id, username, email, user_type)
values (14, 'cool_cucumber', 'cool@example.com', 'PUBLIC');
*/

-- ----------------------------------------------------------------------------
-- Statement 06: Register New Movie
-- Explanation: Insert a new movie into the catalog, include its title, release date, runtime, and description.
-- ----------------------------------------------------------------------------

/*
Insert into Movies (movie_id, title, release_date, runtime, description)
values (21, 'Obsession', '2026-05-15', 108, 
'After breaking the mysterious One Wish Willow to win the heart of his crush,  
a hopeless romantic finds himself getting exactly what he asked for but soon 
discovers that some desires come at a dark, sinister price.');
*/

-- ----------------------------------------------------------------------------
-- Statement 07: 3 Cheapest Streaming Service Filter
-- Explanation: List 3 streaming services that are the lowest in price per month.
-- ----------------------------------------------------------------------------

/*
Select service_name, monthly_price
From streaming_service
Order By monthly_price ASC LIMIT 3;
*/

-- ----------------------------------------------------------------------------
-- Statement 08: Remove User Account
-- Explanation: Delete an account from the users table.
-- ----------------------------------------------------------------------------
/*
Delete From User
Where user_id = 14;
*/

-- ----------------------------------------------------------------------------
-- Statement 09: Count total number of combined users
-- Explanation: Find the total amount of general audience, admin, and critic users.
-- ----------------------------------------------------------------------------
-- [Insert SQL Statement 09 Here];
-- ----------------------------------------------------------------------------

/*
Select user_type, Count(*)
From User
Group By user_type;
*/

-- ----------------------------------------------------------------------------
-- Statement 10: Movie Title Matching
-- Explanation: Search the catalog for titles that contain "Spider-Man"
-- ----------------------------------------------------------------------------
-- [Insert SQL Statement 10 Here];

/*
Select movie_id, title
From movies
where title like '%Spider-Man%'
order by title;
*/

-- ============================================================================
-- SECTION 2: INTERMEDIATE STATEMENTS (Roughly 10 Statements)
-- Focus: Multi-table inner joins, left outer joins, aggregation with GROUP BY
-- and HAVING, scalar subqueries, table aliasing, and conditional updates.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Statement 11: Most Negative User Filter
-- Explanation: Find the user who, on average, gives the lowest rating
-- ----------------------------------------------------------------------------

/*
Select username, AVG(R.rating) as Average_Rating
From User u, Review r
Where u.user_id = r.user_id
Group By username
ORDER BY Average_Rating ASC Limit 1;
*/
-- ----------------------------------------------------------------------------
-- Statement 12: Ranking genres by average rating (multi-table inner joins)
-- Explanation: Order genres by general audience and critic rating lowest to highest.
-- ----------------------------------------------------------------------------

/*
Select genre_name, AVG((avg_critic_rating + avg_pub_rating)/2) as Average_Rating
From Genre g
Join Categorizes c ON g.genre_id = c.genre_id
Join Movies m ON m.movie_id = c.movie_id
Where m.avg_critic_rating <> -1 and m.avg_pub_rating <> -1
GROUP BY genre_name
order by Average_Rating DESC;
*/

-- ----------------------------------------------------------------------------
-- Statement 13: Genre with no movie (left outer join)
-- Explanation: Find the genre that contains no movie
-- ----------------------------------------------------------------------------

/*
Select genre_name
from Genre g
left outer Join Categorizes c ON g.genre_id = c.genre_id 
where c.movie_id IS NULL;
*/

-- ----------------------------------------------------------------------------
-- Statement 14: Highest rated director with 2+ movies (group by and having)
-- Explanation: Find the director with the highest average movies who have at least made 2 movies
-- ----------------------------------------------------------------------------

/*
Select p.name, d.avg_critic_score, COUNT(ds.movie_id) as Movie_Count
FROM Person p
Join Director d On d.person_id = p.person_id
Join Directs ds ON ds.director_id = d.person_id
Group By p.name
Having Movie_Count >= 2
Order By d.avg_critic_score DESC;
*/

-- ----------------------------------------------------------------------------
-- Statement 15: Actors in Best Movie(s)
-- Explanation: List actors who have been in the best movies, listing the name as well.
-- ----------------------------------------------------------------------------

/*
SELECT p.name, m.title
From Person p
Join Actor a ON a.person_id = p.person_id
Join Stars_In si ON a.person_id = si.actor_id
Join Movies m ON m.movie_id = si.movie_id
WHERE m.avg_critic_rating = (SELECT MAX(avg_critic_rating) From Movies);
*/

-- ----------------------------------------------------------------------------
-- Statement 16: Movies Released on the same day (table aliasing)
-- Explanation: Find movies that were released on the same day, giving name and release date.
-- ----------------------------------------------------------------------------

/*
Select m1.title as movie_1, m2.title as movie_2, m1.release_date
from movies m1
join movies m2 on m1.release_date = m2.release_date and m1.movie_id < m2.movie_id;
*/

-- ----------------------------------------------------------------------------
-- Statement 17: Increasing Streaming service value (conditional update)
-- Explanation: Find the streaming service with the most movies and increase the price by 1. 
-- ----------------------------------------------------------------------------
/*
Update streaming_service
Set monthly_price = monthly_price + 1
Where service_id = (SELECT service_id From Available 
                    group by service_id
                    order by COUNT(movie_id) desc LIMIT 1);
*/

-- ----------------------------------------------------------------------------
-- Statement 18: Actor in Most Amount of movies
-- Explanation: Find the actor(s) who star(s) in the most amount of movies.
-- ----------------------------------------------------------------------------

/*
SELECT p.name, COUNT(*) AS MovieCount
FROM Person p
JOIN Actor a ON a.person_id = p.person_id
JOIN Stars_In si ON si.actor_id = a.person_id
JOIN Movies m ON m.movie_id = si.movie_id
GROUP BY p.person_id, p.name
HAVING COUNT(*) = (
    SELECT MAX(MovieCount)
    FROM (
        SELECT COUNT(*) AS MovieCount
        FROM Stars_In
        GROUP BY actor_id
    )
);
*/

-- ----------------------------------------------------------------------------
-- Statement 19: Above Average Movies (scaler subquery)
-- Explanation: Find movies whos public rating is higher than the average rating across the whole catalog of movies
-- ----------------------------------------------------------------------------

/*
select title, avg_pub_rating
from movies
where avg_pub_rating > (select AVG(avg_pub_rating) from movies)
order by avg_pub_rating desc;
*/

-- ----------------------------------------------------------------------------
-- Statement 20: Pairs of actors in the same movie
-- Explanation: List every pair of actors who appear together in the same movie, including title and names.
-- ----------------------------------------------------------------------------

/*
Select title, p1.name, p2.name
From Person p1
Join Actor a1 on p1.person_id = a1.person_id
Join Stars_In si1 on si1.actor_id = p1.person_id
Cross Join Person p2
Join Actor a2 on p2.person_id = a2.person_id
Join Stars_In si2 on si2.actor_id = p2.person_id
Join Movies m on m.movie_id = si1.movie_id and m.movie_id = si2.movie_id
where p1.person_id < p2.person_id
order by title, p1.name, p2.name;
*/
-- ============================================================================
-- SECTION 3: COMPLEX STATEMENTS (Roughly 10 Statements)
-- Focus: Correlated subqueries (EXISTS/NOT EXISTS), set operations
-- (UNION, INTERSECT, EXCEPT), Common Table Expressions (WITH / CTEs),
-- window functions (ROW_NUMBER, DENSE_RANK), VIEW creation/querying,
-- multi-condition triggers, and complex analytics.
-- ============================================================================
-- ----------------------------------------------------------------------------
-- Statement 22: [Brief Title]
-- Explanation: [1 to 2 sentences explaining the complex query/trigger logic].
-- ----------------------------------------------------------------------------
-- [Insert SQL Statement 22 Here];
-- [Continue Statements 23 through 32...]