import sqlite3
from sqlite3 import Error
from datetime import date


# ============================================================================
# Connection
# ============================================================================

def openConnection(_dbFile):
    print("++++++++++++++++++++++++++++++++++")
    print("Open database: ", _dbFile)

    conn = None
    try:
        conn = sqlite3.connect(_dbFile)
        conn.execute("PRAGMA foreign_keys = ON")
        print("success")
    except Error as e:
        print(e)

    print("++++++++++++++++++++++++++++++++++")

    return conn


def closeConnection(_conn, _dbFile):
    print("++++++++++++++++++++++++++++++++++")
    print("Close database: ", _dbFile)

    try:
        _conn.close()
        print("success")
    except Error as e:
        print(e)

    print("++++++++++++++++++++++++++++++++++")


# ============================================================================
# Helpers: reading input and printing results
# ============================================================================

def getText(prompt):
    while True:
        value = input(prompt).strip()
        if value != "":
            return value
        print("Please enter a value.")


def getInt(prompt, low, high):
    while True:
        try:
            value = int(input(prompt))
            if low <= value <= high:
                return value
        except ValueError:
            pass
        print("Please enter a whole number from", low, "to", high)


def getFloat(prompt, low, high):
    while True:
        try:
            value = float(input(prompt))
            if low <= value <= high:
                return value
        except ValueError:
            pass
        print("Please enter a number from", low, "to", high)


def printResults(_cursor):
    """Print the rows of a SELECT as a table, using the column names as headers."""
    headers = [col[0] for col in _cursor.description]
    rows = _cursor.fetchall()

    # Round decimals and turn None into "" so every value prints cleanly
    cells = []
    for row in rows:
        line = []
        for value in row:
            if value is None:
                line.append("")
            elif isinstance(value, float):
                line.append(str(round(value, 2)))
            else:
                line.append(str(value))
        cells.append(line)

    widths = []
    for i in range(len(headers)):
        width = len(headers[i])
        for line in cells:
            width = max(width, len(line[i]))
        widths.append(min(width, 45))

    print("  ".join(headers[i].ljust(widths[i]) for i in range(len(headers))))
    print("  ".join("-" * widths[i] for i in range(len(headers))))
    for line in cells:
        print("  ".join(line[i][:45].ljust(widths[i]) for i in range(len(headers))))
    print(len(rows), "row(s)")


def runWrite(_conn, _sql, _params):
    """Run an INSERT / UPDATE / DELETE. Commit if it works, roll back if it fails."""
    try:
        cur = _conn.execute(_sql, _params)
        _conn.commit()
        print("Success:", cur.rowcount, "row(s) changed")
        return cur
    except Error as e:
        _conn.rollback()
        print("Not saved:", e)
        return None


# ============================================================================
# Lookup helpers: the user types a name, we find the id
# ============================================================================

def chooseOne(_rows, _what):
    """Given rows of (id, label), return the chosen row.
    One match is picked automatically; several matches are listed to choose from."""
    if len(_rows) == 0:
        print("No", _what, "found with that name.")
        return None
    if len(_rows) == 1:
        print("->", _rows[0][1])
        return _rows[0]

    print("Several", _what + "s", "match:")
    for i in range(len(_rows)):
        print("  {:>2}. {}".format(i + 1, _rows[i][1]))
    choice = getInt("Which one (number): ", 1, len(_rows))
    return _rows[choice - 1]


def findPerson(_conn, _prompt="Actor or director name (or part of it): "):
    """Search Person by name. Returns (person_id, name) or None."""
    name = getText(_prompt)
    rows = _conn.execute("""
        SELECT person_id, name
        FROM Person
        WHERE name LIKE ?
        ORDER BY name
    """, ("%" + name + "%",)).fetchall()
    return chooseOne(rows, "person")


def findMovie(_conn, _prompt="Movie title (or part of it): "):
    """Search Movies by title. Returns (movie_id, title) or None."""
    title = getText(_prompt)
    rows = _conn.execute("""
        SELECT movie_id, title
        FROM Movies
        WHERE title LIKE ?
        ORDER BY title
    """, ("%" + title + "%",)).fetchall()
    return chooseOne(rows, "movie")


def findUser(_conn, _prompt="Username (or part of it): "):
    """Search User by username. Returns (user_id, label) or None."""
    username = getText(_prompt)
    rows = _conn.execute("""
        SELECT user_id, username || ' (' || user_type || ')'
        FROM User
        WHERE username LIKE ?
        ORDER BY username
    """, ("%" + username + "%",)).fetchall()
    return chooseOne(rows, "user")


# ============================================================================
# SECTION 1: SIMPLE STATEMENTS (1-10)
# ============================================================================

def stmt01_bestCriticRating(_conn, _user):
    """Statement 01: movie(s) with the best critic rating."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 01: Best Critic Review Filter")

    cur = _conn.execute("""
        Select m1.title, m1.avg_critic_rating
        From Movies m1
        Where m1.avg_critic_rating = (Select Max(m2.avg_critic_rating) FROM Movies m2)
    """)
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt02_longMovies(_conn, _user):
    """Statement 02: movies longer than N minutes."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 02: Long Movie Filter")

    minutes = getInt("Show movies longer than how many minutes: ", 0, 600)

    cur = _conn.execute("""
        Select title, runtime
        From Movies
        Where runtime > ?
        Order by runtime DESC
    """, (minutes,))
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt03_topPublicRating(_conn, _user):
    """Statement 03: top N movies by public rating."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 03: Top Movies by Public Review")

    n = getInt("How many movies: ", 1, 100)

    cur = _conn.execute("""
        Select title, avg_pub_rating
        From Movies
        Order by avg_pub_rating DESC LIMIT ?
    """, (n,))
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt04_bestOverall(_conn, _user):
    """Statement 04: best movie combining critic and public rating."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 04: Best Overall Critic and Public Review")

    cur = _conn.execute("""
        Select m1.title, (m1.avg_critic_rating + m1.avg_pub_rating)/2
        From Movies m1
        Where (m1.avg_critic_rating + m1.avg_pub_rating)/2 =
              (Select Max((m2.avg_critic_rating + m2.avg_pub_rating)/2) FROM Movies m2)
    """)
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt05_registerUser(_conn, _user):
    """Statement 05: INSERT a new user. user_id is passed as None so SQLite
    assigns the next id automatically.
    Signing up from the login screen (_user is None) always creates a PUBLIC
    account; only an admin can create CRITIC or ADMIN accounts."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 05: Register New User")

    username = getText("Username: ")
    email = getText("Email: ")
    if _user is not None and _user[2] == "ADMIN":
        userType = input("Type (PUBLIC, CRITIC, ADMIN) [PUBLIC]: ").strip().upper() or "PUBLIC"
        if userType not in ("PUBLIC", "CRITIC", "ADMIN"):
            print("Type must be PUBLIC, CRITIC or ADMIN.")
            return
    else:
        userType = "PUBLIC"

    cur = runWrite(_conn, """
        Insert into User (user_id, username, email, user_type)
        values (?, ?, ?, ?)
    """, (None, username, email, userType))
    if cur is not None:
        print("Account created for", username, "(" + userType + "). You can now log in.")

    print("++++++++++++++++++++++++++++++++++")


def stmt06_registerMovie(_conn, _user):
    """Statement 06: INSERT a new movie (movie_id assigned automatically)."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 06: Register New Movie")

    title = getText("Title: ")
    releaseDate = getText("Release date (YYYY-MM-DD): ")
    try:
        date.fromisoformat(releaseDate)
    except ValueError:
        print("Date must look like 2026-05-15.")
        return
    runtime = getInt("Runtime in minutes: ", 1, 600)
    description = input("Description: ").strip()

    cur = runWrite(_conn, """
        Insert into Movies (movie_id, title, release_date, runtime, description)
        VALUES (?, ?, ?, ?, ?)
    """, (None, title, releaseDate, runtime, description))
    if cur is not None:
        print("New movie id:", cur.lastrowid)

    print("++++++++++++++++++++++++++++++++++")


def stmt07_cheapestServices(_conn, _user):
    """Statement 07: the N cheapest streaming services."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 07: Cheapest Streaming Services")

    n = getInt("How many services: ", 1, 100)

    cur = _conn.execute("""
        Select service_name, monthly_price
        From streaming_service
        Order By monthly_price ASC LIMIT ?
    """, (n,))
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt08_removeUser(_conn, _user):
    """Statement 08: DELETE a user, found by username."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 08: Remove User Account")

    target = findUser(_conn, "Username to delete (or part of it): ")
    if target is None:
        return
    if target[0] == _user[0]:
        print("You cannot delete the account you are logged in with.")
        return
    if input("Delete " + target[1] + "? (y/n): ").strip().lower() != "y":
        return

    runWrite(_conn, """
        Delete From User
        Where user_id = ?
    """, (target[0],))

    print("++++++++++++++++++++++++++++++++++")


def stmt09_countUsers(_conn, _user):
    """Statement 09: number of users of each type."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 09: Count Users by Type")

    cur = _conn.execute("""
        Select user_type, Count(*)
        From User
        Group By user_type
    """)
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt10_titleSearch(_conn, _user):
    """Statement 10: search titles."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 10: Movie Title Matching")

    keyword = getText("Title contains: ")

    cur = _conn.execute("""
        Select movie_id, title, avg_critic_rating, avg_pub_rating
        From movies
        where title like ?
        order by title
    """, ("%" + keyword + "%",))
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


# ============================================================================
# SECTION 2: INTERMEDIATE STATEMENTS (11-20)
# ============================================================================

def stmt11_mostNegativeUser(_conn, _user):
    """Statement 11: users with the lowest average rating."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 11: Most Negative Users")

    n = getInt("How many users: ", 1, 100)

    cur = _conn.execute("""
        Select username, AVG(R.rating) as Average_Rating
        From User u, Review r
        Where u.user_id = r.user_id
        Group By username
        ORDER BY Average_Rating ASC Limit ?
    """, (n,))
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt12_genreRanking(_conn, _user):
    """Statement 12: genres ranked by average rating (multi-table joins)."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 12: Ranking Genres by Average Rating")

    cur = _conn.execute("""
        Select genre_name, AVG((avg_critic_rating + avg_pub_rating)/2) as Average_Rating
        From Genre g
        Join Categorizes c ON g.genre_id = c.genre_id
        Join Movies m ON m.movie_id = c.movie_id
        Where m.avg_critic_rating <> -1 and m.avg_pub_rating <> -1
        GROUP BY genre_name
        order by Average_Rating DESC
    """)
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt13_emptyGenres(_conn, _user):
    """Statement 13: genres with no movies (left outer join)."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 13: Genres With No Movies")

    cur = _conn.execute("""
        Select genre_name
        from Genre g
        left outer Join Categorizes c ON g.genre_id = c.genre_id
        where c.movie_id IS NULL
    """)
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt14_topDirectors(_conn, _user):
    """Statement 14: directors with at least N movies."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 14: Highest Rated Directors (group by / having)")

    minMovies = getInt("Minimum number of movies: ", 1, 100)

    cur = _conn.execute("""
        Select p.name, d.avg_critic_score, COUNT(ds.movie_id) as Movie_Count
        FROM Person p
        Join Director d On d.person_id = p.person_id
        Join Directs ds ON ds.director_id = d.person_id
        Group By p.name
        Having Movie_Count >= ?
        Order By d.avg_critic_score DESC
    """, (minMovies,))
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt15_actorsInBestMovie(_conn, _user):
    """Statement 15: actors in the best-rated movie(s)."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 15: Actors in Best Movie(s)")

    cur = _conn.execute("""
        SELECT p.name, m.title
        From Person p
        Join Actor a ON a.person_id = p.person_id
        Join Stars_In si ON a.person_id = si.actor_id
        Join Movies m ON m.movie_id = si.movie_id
        WHERE m.avg_critic_rating = (SELECT MAX(avg_critic_rating) From Movies)
    """)
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt16_sameDayReleases(_conn, _user):
    """Statement 16: movies released on the same day (table aliasing / self join)."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 16: Movies Released on the Same Day")

    cur = _conn.execute("""
        Select m1.title as movie_1, m2.title as movie_2, m1.release_date
        from movies m1
        join movies m2 on m1.release_date = m2.release_date and m1.movie_id < m2.movie_id
    """)
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt17_raiseTopServicePrice(_conn, _user):
    """Statement 17: raise the price of the service with the most movies."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 17: Increase Streaming Service Price (conditional update)")

    amount = getFloat("Raise the price by $: ", -100, 100)

    runWrite(_conn, """
        Update streaming_service
        Set monthly_price = monthly_price + ?
        Where service_id = (SELECT service_id From Available
                            group by service_id
                            order by COUNT(movie_id) desc LIMIT 1)
    """, (amount,))

    print("++++++++++++++++++++++++++++++++++")


def stmt18_busiestActor(_conn, _user):
    """Statement 18: actor(s) in the most movies."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 18: Actor in Most Movies")

    cur = _conn.execute("""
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
        )
    """)
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt19_aboveAverage(_conn, _user):
    """Statement 19: movies rated above the catalog average (scalar subquery)."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 19: Above Average Movies")

    cur = _conn.execute("""
        select title, avg_pub_rating
        from movies
        where avg_pub_rating > (select AVG(avg_pub_rating) from movies)
        order by avg_pub_rating desc
    """)
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt20_actorPairs(_conn, _user):
    """Statement 20: every pair of actors who appear in the same movie."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 20: Pairs of Actors in the Same Movie")

    cur = _conn.execute("""
        Select title, p1.name, p2.name
        From Person p1
        Join Actor a1 on p1.person_id = a1.person_id
        Join Stars_In si1 on si1.actor_id = p1.person_id
        Cross Join Person p2
        Join Actor a2 on p2.person_id = a2.person_id
        Join Stars_In si2 on si2.actor_id = p2.person_id
        Join Movies m on m.movie_id = si1.movie_id and m.movie_id = si2.movie_id
        where p1.person_id < p2.person_id
        order by title, p1.name, p2.name
    """)
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


# ============================================================================
# SECTION 3: COMPLEX STATEMENTS (21-30)
# ============================================================================

def stmt21_postReview(_conn, _user):
    """Statement 21: INSERT a review as the logged-in user. The trigger
    trg_AfterReviewInsert (from Statement 21, stored in the database) then
    recalculates the averages: CRITIC reviews update avg_critic_rating and
    PUBLIC reviews update avg_pub_rating."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 21: Post a Review (fires trg_AfterReviewInsert)")

    movie = findMovie(_conn)
    if movie is None:
        return

    already = _conn.execute("""
        SELECT COUNT(*) FROM Review WHERE user_id = ? AND movie_id = ?
    """, (_user[0], movie[0])).fetchone()[0]
    if already > 0:
        print("You have already reviewed", movie[1] + ".")
        return

    rating = getFloat("Rating (0-10): ", 0, 10)

    #written review:
    reviewText = input("Please write your review (or press Enter to skip): ").strip()
    if reviewText == "":
        reviewText = None 

    reviewDate = date.today().isoformat()

    runWrite(_conn, """
        INSERT INTO Review(review_id, movie_id, user_id, rating, review_text, review_date)
        VALUES(?, ?, ?, ?, ?, ?)
    """, (None, movie[0], _user[0], rating, reviewText,reviewDate))

    row = _conn.execute("""
        SELECT avg_critic_rating, avg_pub_rating FROM Movies WHERE movie_id = ?
    """, (movie[0],)).fetchone()
    critic = "n/a" if row[0] == -1 else round(row[0], 2)
    public = "n/a" if row[1] == -1 else round(row[1], 2)
    print("Trigger updated", movie[1] + ": critic average", critic, "| public average", public)

    print("++++++++++++++++++++++++++++++++++")


def stmt22_servicesWithGreatMovies(_conn, _user):
    """Statement 22: services with at least one movie rated >= N."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 22: Streaming Services With Great Movies (EXISTS)")

    minRating = getFloat("Minimum critic rating (0-10): ", 0, 10)

    cur = _conn.execute("""
        Select S.service_name
        From streaming_service S
        Where Exists(
            SELECT 1
            FROM Available A
            Join Movies M on A.movie_id = M.movie_id
            Where S.service_id = A.service_id and M.avg_critic_rating >= ?
        )
    """, (minRating,))
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt23_colleagueFinder(_conn, _user):
    """Statement 23: everyone who worked with a person, found by name."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 23: Colleague Finder (UNION)")

    person = findPerson(_conn)
    if person is None:
        return
    personId = person[0]
    print("People who worked with", person[1] + ":")

    cur = _conn.execute("""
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
                WHERE actor_id = ?
                UNION
                SELECT movie_id
                FROM Directs
                WHERE director_id = ?
            )

            UNION

            SELECT D.director_id
            FROM Directs D
            WHERE D.movie_id IN (
                SELECT movie_id
                FROM Stars_In
                WHERE actor_id = ?
                UNION
                SELECT movie_id
                FROM Directs
                WHERE director_id = ?
            )
        )
        AND P.person_id <> ?
    """, (personId, personId, personId, personId, personId))
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt24_createView(_conn, _user):
    """Statement 24: (re)create the Movies_By_Genre view."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 24: Create the Movies_By_Genre View")

    try:
        _conn.execute("Drop View IF EXISTS Movies_By_Genre")
        _conn.execute("""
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
            Join Movies M ON C.movie_id = M.movie_id
        """)
        _conn.commit()
        print("View Movies_By_Genre created")
    except Error as e:
        _conn.rollback()
        print(e)

    print("++++++++++++++++++++++++++++++++++")


def stmt25_genreBrowser(_conn, _user):
    """Statement 25: browse a genre using the view."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 25: Public Rating Genre Browser (VIEW)")

    genre = getText("Genre (e.g. Drama, Sci-Fi, Horror): ")

    cur = _conn.execute("""
        SELECT genre_name, title, movie_description, avg_pub_rating
        FROM Movies_By_Genre
        WHERE genre_name = ?
        ORDER BY avg_pub_rating
    """, (genre,))
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt26_twoGenreActors(_conn, _user):
    """Statement 26: actors in both of two genres."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 26: Multi-Genre Actor Filter (INTERSECT)")

    genre1 = getText("First genre: ")
    genre2 = getText("Second genre: ")

    cur = _conn.execute("""
        SELECT P.name
        FROM Person P
        JOIN Actor A ON A.person_id = P.person_id
        JOIN Stars_IN SI ON SI.actor_id = P.person_id
        JOIN Movies_By_Genre MBG ON SI.movie_id = MBG.movie_id
        Where MBG.genre_name = ?

        Intersect

        SELECT P.name
        FROM Person P
        JOIN Actor A ON A.person_id = P.person_id
        JOIN Stars_IN SI ON SI.actor_id = P.person_id
        JOIN Movies_By_Genre MBG ON SI.movie_id = MBG.movie_id
        Where MBG.genre_name = ?
    """, (genre1, genre2))
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt27_servicesWithoutGenre(_conn, _user):
    """Statement 27: services with no movies of a genre."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 27: Services Without a Genre (EXCEPT)")

    genre = getText("Genre: ")

    cur = _conn.execute("""
        Select service_name
        From streaming_service
        Except
        select s.service_name
        From streaming_service s
        Join Available a ON s.service_id = a.service_id
        Join Categorizes c ON a.movie_id = c.movie_id
        Join Genre g on c.genre_id = g.genre_id
        Where g.genre_name = ?
    """, (genre,))
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt28_serviceValue(_conn, _user):
    """Statement 28: streaming service value (WITH / CTE)."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 28: Streaming Service Value (CTE)")

    cur = _conn.execute("""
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
        ORDER BY Price_Per_Movie ASC
    """)
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt29_recommendations(_conn, _user):
    """Statement 29: movies the user has not reviewed yet."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 29: Movie Recommendations (NOT EXISTS)")

    # Public users and critics see their own list; an admin picks any user.
    if _user[2] == "ADMIN":
        target = findUser(_conn)
        if target is None:
            return
        userId = target[0]
    else:
        userId = _user[0]

    cur = _conn.execute("""
        SELECT ROW_NUMBER() OVER (ORDER BY M.release_date ASC) AS row_num, M.title
        FROM Movies M
        Where NOT EXISTS (SELECT movie_id FROM Review
                          Where user_id = ? AND
                          Review.movie_id = M.movie_id)
    """, (userId,))
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def stmt30_ratingStats(_conn, _user):
    """Statement 30: cross tab of how many ratings each user gave in each range."""
    print("++++++++++++++++++++++++++++++++++")
    print("Statement 30: Cross Tab Rating Stats")

    cur = _conn.execute("""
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
        ORDER BY total_reviews DESC
    """)
    printResults(cur)

    print("++++++++++++++++++++++++++++++++++")


def showReviews(_conn, _movie):
    """Print every review of a movie, numbered. Returns the review rows."""
    rows = _conn.execute("""
        SELECT R.review_id, U.username, U.user_type, R.rating, R.review_date, R.review_text
        FROM Review R
        JOIN User U ON U.user_id = R.user_id
        WHERE R.movie_id = ?
        ORDER BY R.review_date DESC
    """, (_movie[0],)).fetchall()

    averages = _conn.execute("""
        SELECT avg_critic_rating, avg_pub_rating
        FROM Movies
        WHERE movie_id = ?
    """, (_movie[0],)).fetchone()
    critic = "n/a" if averages[0] == -1 else round(averages[0], 2)
    public = "n/a" if averages[1] == -1 else round(averages[1], 2)

    print()
    print(_movie[1], "| critic average:", critic, "| public average:", public)
    if len(rows) == 0:
        print("No reviews yet.")
        return rows

    header = "{:>3}  {:<16} {:<7} {:>6}  {:<11} {}"
    print(header.format("#", "user", "type", "rating", "date", "review"))
    for i in range(len(rows)):
        row = rows[i]
        print(header.format(i + 1, row[1], row[2], row[3], row[4], row[5] or ""))
    print(len(rows), "review(s)")
    return rows


def viewMovieReviews(_conn, _user):
    """View all reviews for a movie, found by title (every user type)."""
    print("++++++++++++++++++++++++++++++++++")
    print("View a Movie's Reviews")

    movie = findMovie(_conn)
    if movie is not None:
        showReviews(_conn, movie)

    print("++++++++++++++++++++++++++++++++++")


def deleteReview(_conn, _user):
    """ADMIN only: pick a movie, pick one of its reviews, and DELETE it.
    trg_AfterReviewDelete then recalculates the movie, actor and director averages."""
    print("++++++++++++++++++++++++++++++++++")
    print("Delete a Review (fires trg_AfterReviewDelete)")

    movie = findMovie(_conn)
    if movie is None:
        return
    rows = showReviews(_conn, movie)
    if len(rows) == 0:
        return

    choice = getInt("Review # to delete (0 to cancel): ", 0, len(rows))
    if choice == 0:
        return
    review = rows[choice - 1]
    if input("Delete " + review[1] + "'s " + str(review[3]) + "/10 review? (y/n): ").strip().lower() != "y":
        return

    runWrite(_conn, """
        DELETE FROM Review
        WHERE review_id = ?
    """, (review[0],))

    print("Updated reviews:")
    showReviews(_conn, movie)

    print("++++++++++++++++++++++++++++++++++")



# ============================================================================
# Login / logout and the three role menus
# ============================================================================

def login(_conn):
    """Log in by username. Returns (user_id, username, user_type) or None."""
    print("++++++++++++++++++++++++++++++++++")
    print("Log in")

    username = getText("Username: ")
    user = _conn.execute("""
        SELECT user_id, username, user_type
        FROM User
        WHERE username = ? COLLATE NOCASE
    """, (username,)).fetchone()

    if user is None:
        print("No account with that username.")
    else:
        print("Welcome,", user[1], "(" + user[2] + ")")

    print("++++++++++++++++++++++++++++++++++")
    return user


def logout(_user):
    print("++++++++++++++++++++++++++++++++++")
    print("Logged out", _user[1])
    print("++++++++++++++++++++++++++++++++++")


# Each menu is a list of (label, function). Every function is one Checkpoint 2 statement.

PUBLIC_MENU = [
    ("Search movies by title",                  stmt10_titleSearch),
    ("View a movie's reviews",                  viewMovieReviews),
    ("Top movies by public rating",             stmt03_topPublicRating),
    ("Best overall movie",                      stmt04_bestOverall),
    ("Above average movies",                    stmt19_aboveAverage),
    ("Movies longer than N minutes",            stmt02_longMovies),
    ("Browse a genre",                          stmt25_genreBrowser),
    ("Actors who worked in two genres",         stmt26_twoGenreActors),
    ("Find who worked with an actor/director",  stmt23_colleagueFinder),
    ("Cheapest streaming services",             stmt07_cheapestServices),
    ("Streaming service value",                 stmt28_serviceValue),
    ("Services with great movies",              stmt22_servicesWithGreatMovies),
    ("Services without a genre",                stmt27_servicesWithoutGenre),
    ("Post a review",                           stmt21_postReview),
    ("Movies I haven't reviewed yet",           stmt29_recommendations),
]

CRITIC_MENU = [
    ("Search movies by title",                  stmt10_titleSearch),
    ("View a movie's reviews",                  viewMovieReviews),
    ("Best critic rated movie",                 stmt01_bestCriticRating),
    ("Best overall movie",                      stmt04_bestOverall),
    ("Actors in the best movie(s)",             stmt15_actorsInBestMovie),
    ("Top directors with N+ movies",            stmt14_topDirectors),
    ("Actor in the most movies",                stmt18_busiestActor),
    ("Pairs of actors in the same movie",       stmt20_actorPairs),
    ("Find who worked with an actor/director",  stmt23_colleagueFinder),
    ("Rank genres by average rating",           stmt12_genreRanking),
    ("Browse a genre",                          stmt25_genreBrowser),
    ("Actors who worked in two genres",         stmt26_twoGenreActors),
    ("Movies released on the same day",         stmt16_sameDayReleases),
    ("Post a critic review",                    stmt21_postReview),
    ("Movies I haven't reviewed yet",           stmt29_recommendations),
]

ADMIN_MENU = [
    ("Search movies by title",                  stmt10_titleSearch),
    ("View a movie's reviews",                  viewMovieReviews),
    ("Delete a review",                         deleteReview),
    ("Register a new movie",                    stmt06_registerMovie),
    ("Create a user account (any type)",        stmt05_registerUser),
    ("Remove a user account",                   stmt08_removeUser),
    ("Count users by type",                     stmt09_countUsers),
    ("Most negative reviewers",                 stmt11_mostNegativeUser),
    ("Reviewer rating stats",                   stmt30_ratingStats),
    ("Movies a user hasn't reviewed",           stmt29_recommendations),
    ("Genres with no movies",                   stmt13_emptyGenres),
    ("Streaming service value",                 stmt28_serviceValue),
    ("Raise price of the biggest service",      stmt17_raiseTopServicePrice),
    ("Recreate the Movies_By_Genre view",       stmt24_createView),
]

MENUS = {"PUBLIC": PUBLIC_MENU, "CRITIC": CRITIC_MENU, "ADMIN": ADMIN_MENU}


def userMenu(_conn, _user):
    """Show the menu for the logged-in user's type until they log out."""
    menu = MENUS[_user[2]]

    while True:
        print()
        print("========== SELECT FLICK: {} MENU ({}) ==========".format(_user[2], _user[1]))
        for i in range(len(menu)):
            print("{:>2}. {}".format(i + 1, menu[i][0]))
        print(" 0. Log out")

        choice = input("Choose an option: ").strip()
        if choice == "0":
            logout(_user)
            return
        if not choice.isdigit() or not 1 <= int(choice) <= len(menu):
            print("Not a valid option.")
            continue
        menu[int(choice) - 1][1](_conn, _user)


def main():
    database = r"Checkpoint2-dbase.sqlite3"

    # create a database connection
    conn = openConnection(database)
    if conn is None:
        return

    while True:
        print()
        print("========== SELECT FLICK ==========")
        print(" 1. Log in")
        print(" 2. Create an account")
        print(" 0. Exit")
        choice = input("Choose an option: ").strip()

        if choice == "1":
            user = login(conn)
            if user is not None:
                userMenu(conn, user)
        elif choice == "2":
            stmt05_registerUser(conn, None)
        elif choice == "0":
            break
        else:
            print("Not a valid option.")

    closeConnection(conn, database)


if __name__ == '__main__':
    main()