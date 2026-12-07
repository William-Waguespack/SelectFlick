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
-- 1. user_type: changed from BOOLEAN DEFAULT 0 to TEXT NOT NULL DEFAULT
--    'PUBLIC' with CHECK (user_type IN ('PUBLIC', 'CRITIC', 'ADMIN')).
-- 2. review_text: changed from VARCHAR(1000) to TEXT
-- 3. Added DROP TABLE IF EXISTS statements at the beginning of the schema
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
-- SECTION 1: SIMPLE STATEMENTS (Statements 1 to 10)
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Statement 01: Best Critic Review Filter
-- Explanation: Get the title and the rating of the movie(s) with the best critic rating.
-- ----------------------------------------------------------------------------
Select m1.title, m1.avg_critic_rating 
From Movies m1
Where m1.avg_critic_rating = (Select Max(m2.avg_critic_rating) FROM Movies m2);
-- ----------------------------------------------------------------------------
-- Statement 02: Long Movie Filter
-- Explanation: Find every movie longer than 120 minutes, ordered from longest to shortest runtime.
-- ----------------------------------------------------------------------------
Select title, runtime
From Movies
Where runtime > 120
Order by runtime DESC;
-- ----------------------------------------------------------------------------
-- Statement 03: Top 3 Movies by Public Review
-- Explanation: Find the top 3 movies with the highest average public rating.
-- ----------------------------------------------------------------------------
Select title, avg_pub_rating 
From Movies
Order by avg_pub_rating DESC LIMIT 3;
-- ----------------------------------------------------------------------------
-- Statement 04: Best Overall Critic and Public Review filter
-- Explanation: Find the best movie, combining both critic and public rating.
-- ----------------------------------------------------------------------------
Select m1.title, (m1.avg_critic_rating + m1.avg_pub_rating)/2
From Movies m1
Where (m1.avg_critic_rating + m1.avg_pub_rating)/2 = (Select Max((m2.avg_critic_rating + m2.avg_pub_rating)/2) FROM Movies m2);
-- ----------------------------------------------------------------------------
-- Statement 05: Register New User
-- Explanation: Insert a new general audience account into Users.tbl.
-- ----------------------------------------------------------------------------
Insert into User (user_id, username, email, user_type)
values (14, 'cool_cucumber', 'cool@example.com', 'PUBLIC');
-- ----------------------------------------------------------------------------
-- Statement 06: Register New Movie
-- Explanation: Insert a new movie into the catalog, include its title, release date, runtime, and description.
-- ----------------------------------------------------------------------------
Delete From Movies
Where movie_id = 21; 

Insert into Movies (movie_id, title, release_date, runtime, description)
VALUES (21, 'Obsession', '2026-05-15', 108, 
'After breaking the mysterious One Wish Willow to win the heart of his crush,  
a hopeless romantic finds himself getting exactly what he asked for but soon 
discovers that some desires come at a dark, sinister price.'); 
-- ----------------------------------------------------------------------------
-- Statement 07: 3 Cheapest Streaming Service Filter
-- Explanation: List 3 streaming services that are the lowest in price per month.
-- ----------------------------------------------------------------------------
Select service_name, monthly_price
From streaming_service
Order By monthly_price ASC LIMIT 3;
-- ----------------------------------------------------------------------------
-- Statement 08: Remove User Account
-- Explanation: Delete an account from the users table.
-- ----------------------------------------------------------------------------
Delete From User
Where user_id = 14;
-- ----------------------------------------------------------------------------
-- Statement 09: Count total number of combined users
-- Explanation: Find the total amount of general audience, admin, and critic users.
-- ----------------------------------------------------------------------------
Select user_type, Count(*)
From User
Group By user_type;
-- ----------------------------------------------------------------------------
-- Statement 10: Movie Title Matching
-- Explanation: Search the catalog for titles that contain "Spider-Man"
-- ----------------------------------------------------------------------------
Select movie_id, title
From movies
where title like '%Spider-Man%'
order by title;
-- ============================================================================
-- SECTION 2: INTERMEDIATE STATEMENTS (Statements 11 to 20)
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Statement 11: Most Negative User Filter
-- Explanation: Find the user who, on average, gives the lowest rating
-- ----------------------------------------------------------------------------
Select username, AVG(R.rating) as Average_Rating
From User u, Review r
Where u.user_id = r.user_id
Group By username
ORDER BY Average_Rating ASC Limit 1;
-- ----------------------------------------------------------------------------
-- Statement 12: Ranking genres by average rating (multi-table inner joins)
-- Explanation: Order genres by general audience and critic rating lowest to highest.
-- ----------------------------------------------------------------------------
Select genre_name, AVG((avg_critic_rating + avg_pub_rating)/2) as Average_Rating
From Genre g
Join Categorizes c ON g.genre_id = c.genre_id
Join Movies m ON m.movie_id = c.movie_id
Where m.avg_critic_rating <> -1 and m.avg_pub_rating <> -1
GROUP BY genre_name
order by Average_Rating DESC;
-- ----------------------------------------------------------------------------
-- Statement 13: Genre with no movie (left outer join)
-- Explanation: Find the genre that contains no movie
-- ----------------------------------------------------------------------------
Select genre_name
from Genre g
left outer Join Categorizes c ON g.genre_id = c.genre_id 
where c.movie_id IS NULL;
-- ----------------------------------------------------------------------------
-- Statement 14: Highest rated director with 2+ movies (group by and having)
-- Explanation: Find the director with the highest average movies who have at least made 2 movies
-- ----------------------------------------------------------------------------
Select p.name, d.avg_critic_score, COUNT(ds.movie_id) as Movie_Count
FROM Person p
Join Director d On d.person_id = p.person_id
Join Directs ds ON ds.director_id = d.person_id
Group By p.name
Having Movie_Count >= 2
Order By d.avg_critic_score DESC;
-- ----------------------------------------------------------------------------
-- Statement 15: Actors in Best Movie(s)
-- Explanation: List actors who have been in the best movies, listing the name as well.
-- ----------------------------------------------------------------------------
SELECT p.name, m.title
From Person p
Join Actor a ON a.person_id = p.person_id
Join Stars_In si ON a.person_id = si.actor_id
Join Movies m ON m.movie_id = si.movie_id
WHERE m.avg_critic_rating = (SELECT MAX(avg_critic_rating) From Movies);
-- ----------------------------------------------------------------------------
-- Statement 16: Movies Released on the same day (table aliasing)
-- Explanation: Find movies that were released on the same day, giving name and release date.
-- ----------------------------------------------------------------------------
Select m1.title as movie_1, m2.title as movie_2, m1.release_date
from movies m1
join movies m2 on m1.release_date = m2.release_date and m1.movie_id < m2.movie_id;
-- ----------------------------------------------------------------------------
-- Statement 17: Increasing Streaming service value (conditional update)
-- Explanation: Find the streaming service with the most movies and increase the price by 1. 
-- ----------------------------------------------------------------------------
Update streaming_service
Set monthly_price = monthly_price + 1
Where service_id = (SELECT service_id From Available 
                    group by service_id
                    order by COUNT(movie_id) desc LIMIT 1);
-- ----------------------------------------------------------------------------
-- Statement 18: Actor in Most Amount of movies
-- Explanation: Find the actor(s) who star(s) in the most amount of movies.
-- ----------------------------------------------------------------------------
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
-- ----------------------------------------------------------------------------
-- Statement 19: Above Average Movies (scaler subquery)
-- Explanation: Find movies whos public rating is higher than the average rating across the whole catalog of movies
-- ----------------------------------------------------------------------------
select title, avg_pub_rating
from movies
where avg_pub_rating > (select AVG(avg_pub_rating) from movies)
order by avg_pub_rating desc;
-- ----------------------------------------------------------------------------
-- Statement 20: Pairs of actors in the same movie
-- Explanation: List every pair of actors who appear together in the same movie, including title and names.
-- ----------------------------------------------------------------------------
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
-- ============================================================================
-- SECTION 3: COMPLEX STATEMENTS (Statements 21 to 30)
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Statement 21: Calculating Average for Every Movie, Director, and Actor (multi-condition triggers)
-- Explanation: Compute every critic and public review averages for Movie, Director, and Actor from the Review table.
-- ----------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_AfterReviewInsert;

CREATE TRIGGER trg_AfterReviewInsert
AFTER INSERT ON Review
FOR EACH ROW
WHEN NEW.movie_id IS NOT NULL AND NEW.rating <> -1.0
BEGIN

    -- Update Movie averages
    UPDATE Movies
    SET
        avg_critic_rating = COALESCE((
            SELECT AVG(Review.rating)
            FROM Review
            JOIN User ON Review.user_id = User.user_id
            WHERE Review.movie_id = NEW.movie_id
              AND User.user_type = 'CRITIC'
              AND Review.rating <> -1.0
        ), -1.0),

        avg_pub_rating = COALESCE((
            SELECT AVG(Review.rating)
            FROM Review
            JOIN User ON Review.user_id = User.user_id
            WHERE Review.movie_id = NEW.movie_id
              AND User.user_type = 'PUBLIC'
              AND Review.rating <> -1.0
        ), -1.0)

    WHERE movie_id = NEW.movie_id;


    -- Update Actor averages
    UPDATE Actor
    SET
        avg_critic_score = COALESCE((
            SELECT AVG(Review.rating)
            FROM Review
            JOIN User ON Review.user_id = User.user_id
            WHERE Review.movie_id IN (
                SELECT movie_id
                FROM Stars_In
                WHERE actor_id = Actor.person_id
            )
              AND User.user_type = 'CRITIC'
              AND Review.rating <> -1.0
        ), -1.0),

        avg_pub_score = COALESCE((
            SELECT AVG(Review.rating)
            FROM Review
            JOIN User ON Review.user_id = User.user_id
            WHERE Review.movie_id IN (
                SELECT movie_id
                FROM Stars_In
                WHERE actor_id = Actor.person_id
            )
              AND User.user_type = 'PUBLIC'
              AND Review.rating <> -1.0
        ), -1.0)

    WHERE person_id IN (
        SELECT actor_id
        FROM Stars_In
        WHERE movie_id = NEW.movie_id
    );


    -- Update Director averages
    UPDATE Director
    SET
        avg_critic_score = COALESCE((
            SELECT AVG(Review.rating)
            FROM Review
            JOIN User ON Review.user_id = User.user_id
            WHERE Review.movie_id IN (
                SELECT movie_id
                FROM Directs
                WHERE director_id = Director.person_id
            )
              AND User.user_type = 'CRITIC'
              AND Review.rating <> -1.0
        ), -1.0),

        avg_pub_score = COALESCE((
            SELECT AVG(Review.rating)
            FROM Review
            JOIN User ON Review.user_id = User.user_id
            WHERE Review.movie_id IN (
                SELECT movie_id
                FROM Directs
                WHERE director_id = Director.person_id
            )
              AND User.user_type = 'PUBLIC'
              AND Review.rating <> -1.0
        ), -1.0)

    WHERE person_id IN (
        SELECT director_id
        FROM Directs
        WHERE movie_id = NEW.movie_id
    );
END;


DROP TRIGGER IF EXISTS trg_AfterReviewDelete;

CREATE TRIGGER trg_AfterReviewDelete
AFTER DELETE ON Review
FOR EACH ROW
WHEN OLD.movie_id IS NOT NULL
BEGIN

    -- Update Movie averages
    UPDATE Movies
    SET
        avg_critic_rating = COALESCE((
            SELECT AVG(Review.rating)
            FROM Review
            JOIN User ON Review.user_id = User.user_id
            WHERE Review.movie_id = OLD.movie_id
              AND User.user_type = 'CRITIC'
              AND Review.rating <> -1.0
        ), -1.0),

        avg_pub_rating = COALESCE((
            SELECT AVG(Review.rating)
            FROM Review
            JOIN User ON Review.user_id = User.user_id
            WHERE Review.movie_id = OLD.movie_id
              AND User.user_type = 'PUBLIC'
              AND Review.rating <> -1.0
        ), -1.0)

    WHERE movie_id = OLD.movie_id;


    -- Update Actor averages
    UPDATE Actor
    SET
        avg_critic_score = COALESCE((
            SELECT AVG(Review.rating)
            FROM Review
            JOIN User ON Review.user_id = User.user_id
            WHERE Review.movie_id IN (
                SELECT movie_id
                FROM Stars_In
                WHERE actor_id = Actor.person_id
            )
              AND User.user_type = 'CRITIC'
              AND Review.rating <> -1.0
        ), -1.0),

        avg_pub_score = COALESCE((
            SELECT AVG(Review.rating)
            FROM Review
            JOIN User ON Review.user_id = User.user_id
            WHERE Review.movie_id IN (
                SELECT movie_id
                FROM Stars_In
                WHERE actor_id = Actor.person_id
            )
              AND User.user_type = 'PUBLIC'
              AND Review.rating <> -1.0
        ), -1.0)

    WHERE person_id IN (
        SELECT actor_id
        FROM Stars_In
        WHERE movie_id = OLD.movie_id
    );


    -- Update Director averages
    UPDATE Director
    SET
        avg_critic_score = COALESCE((
            SELECT AVG(Review.rating)
            FROM Review
            JOIN User ON Review.user_id = User.user_id
            WHERE Review.movie_id IN (
                SELECT movie_id
                FROM Directs
                WHERE director_id = Director.person_id
            )
              AND User.user_type = 'CRITIC'
              AND Review.rating <> -1.0
        ), -1.0),

        avg_pub_score = COALESCE((
            SELECT AVG(Review.rating)
            FROM Review
            JOIN User ON Review.user_id = User.user_id
            WHERE Review.movie_id IN (
                SELECT movie_id
                FROM Directs
                WHERE director_id = Director.person_id
            )
              AND User.user_type = 'PUBLIC'
              AND Review.rating <> -1.0
        ), -1.0)

    WHERE person_id IN (
        SELECT director_id
        FROM Directs
        WHERE movie_id = OLD.movie_id
    );
END;


CREATE TRIGGER trg_BeforeUserDelete
BEFORE DELETE ON User
FOR EACH ROW
BEGIN
    DELETE FROM Review WHERE user_id = OLD.user_id;
END;

Delete From Review
Where review_id = 95;

INSERT INTO Review(review_id, movie_id, user_id, rating, review_date)
VALUES(95, 17, 7, 10, '2026-11-14');
-- ----------------------------------------------------------------------------
-- Statement 22: Find the Streaming services with great movies (Correlated subqueries - Exist)
-- Explanation: Return streaming services that have at least one move that is a 9 or above critic rating
-- ----------------------------------------------------------------------------
Select S.service_name
From streaming_service S
Where Exists(
    SELECT 1
    FROM Available A
    Join Movies M on A.movie_id = M.movie_id
    Where S.service_id = A.service_id and M.avg_critic_rating >= 9
);
-- ----------------------------------------------------------------------------
-- Statement 23: Colleague Finder (union)
-- Explanation: Find all available people who have worked with Christopher Nolan
-- ----------------------------------------------------------------------------
SELECT DISTINCT
    P.person_id,
    P.name
FROM Person P
WHERE P.person_id IN (
    SELECT SI.actor_id
    FROM Stars_In SI
    WHERE SI.movie_id IN (
        SELECT movie_id
        FROM Stars_In
        WHERE actor_id = 1
        UNION
        SELECT movie_id
        FROM Directs
        WHERE director_id = 1
    )

    UNION

    SELECT D.director_id
    FROM Directs D
    WHERE D.movie_id IN (
        SELECT movie_id
        FROM Stars_In
        WHERE actor_id = 1
        UNION
        SELECT movie_id
        FROM Directs
        WHERE director_id = 1
    )
)
AND P.person_id <> 1;
-- ----------------------------------------------------------------------------
-- Statement 24: Joining Genre and Movie (VIEW creation)
-- Explanation: Find all aspects of genre and movie and join their tables 
-- ----------------------------------------------------------------------------
Drop View IF EXISTS Movies_By_Genre;

Create View Movies_By_Genre AS
SELECT
    G.genre_id,
    G.genre_name,
    G.description as genre_description,
    M.movie_id,
    M.title,
    M.release_date,
    M.runtime,
    M.description as movie_description,
    M.avg_critic_rating,
    M.avg_pub_rating
From Genre G
Join Categorizes C ON C.genre_id = G.genre_id
Join Movies M ON C.movie_id = M.movie_id;
-- ----------------------------------------------------------------------------
-- Statement 25: Public Rating Genre Browser (VIEW use)
-- Explanation: Use Movies_By_Genre View to Seach Movies and Ratings by Genre
-- ----------------------------------------------------------------------------
SELECT genre_name, title, movie_description, avg_pub_rating
FROM Movies_By_Genre
WHERE genre_name = 'Drama'
ORDER BY avg_pub_rating;
-- ----------------------------------------------------------------------------
-- Statement 26: Multi-genre actor filter (Intersect)
-- Explanation: Find all of the actors who worked on A Sci-Fi and Drama Movie
--              using the Movies_By_Genre view
-- ----------------------------------------------------------------------------
SELECT P.name
FROM Person P
JOIN Actor A ON A.person_id = P.person_id
JOIN Stars_IN SI ON SI.actor_id = P.person_id
JOIN Movies_By_Genre MBG ON SI.movie_id = MBG.movie_id
Where MBG.genre_name = 'Sci-Fi'

Intersect

SELECT P.name
FROM Person P
JOIN Actor A ON A.person_id = P.person_id
JOIN Stars_IN SI ON SI.actor_id = P.person_id
JOIN Movies_By_Genre MBG ON SI.movie_id = MBG.movie_id
Where MBG.genre_name = 'Drama';
-- ----------------------------------------------------------------------------
-- Statement 27: Services with no horror movies (except)
-- Explanation: Find streaming services without any horror movies in their catalog.
-- ----------------------------------------------------------------------------
Select service_name
From streaming_service
Except
select s.service_name
From streaming_service s
Join Available a ON s.service_id = a.service_id
Join Categorizes c ON a.movie_id = c.movie_id
Join Genre g on c.genre_id = g.genre_id
Where g.genre_name = 'Horror';
-- ----------------------------------------------------------------------------
-- Statement 28: Streaming Service value (WITH / CTE)
-- Explanation: Use WITH to create a temporary table to calculate the price per movie.
-- ----------------------------------------------------------------------------
WITH SS_COUNT AS (
SELECT
ss.service_id,
ss.service_name,
COUNT(*) as Movie_Count,
ss.monthly_price
FROM Available A
Join streaming_service ss ON ss.service_id = A.service_id
GROUP BY ss.service_id
)

SELECT
ss.service_name,
(ss.Movie_Count / ss.monthly_price) as Price_Per_Movie
FROM SS_COUNT ss
ORDER BY Price_Per_Movie ASC;
-- ----------------------------------------------------------------------------
-- Statement 29: Movie Recommendations (NOT EXISTS)
-- Explanation: Return movies the user has not reviewed yet, in order from newest to oldest
-- ----------------------------------------------------------------------------
SELECT ROW_NUMBER() OVER (ORDER BY M.release_date ASC) AS row_num, M.title
FROM Movies M
Where NOT EXISTS (SELECT movie_id FROM Review
                            Where user_id = 1 AND 
                            Review.movie_id = M.movie_id);
-- ----------------------------------------------------------------------------
-- Statement 30: Cross-Tab Rating Stats
-- Explanation: Do a pivot summary of reviews, tallying how many ratings each user gave in excellent, great, good, and below 7.
-- ----------------------------------------------------------------------------
SELECT
U.user_id,
U.username,
CASE WHEN U.user_type = 'CRITIC' THEN 'Critic' ELSE 'Public' END AS reviewer_type,
COUNT(CASE WHEN R.rating >= 9 THEN 1 END) AS excellent_9_10,
COUNT(CASE WHEN R.rating >= 8 AND R.rating < 9 THEN 1 END) AS great_8,
COUNT(CASE WHEN R.rating >= 7 AND R.rating < 8 THEN 1 END) AS good_7,
COUNT(CASE WHEN R.rating >= 0 AND R.rating < 7 THEN 1 END) AS below_7,
COUNT(R.review_id) AS total_reviews
FROM User U
LEFT JOIN Review R ON U.user_id = R.user_id AND R.rating <> -1
GROUP BY U.user_id, U.username, reviewer_type
ORDER BY total_reviews DESC;
