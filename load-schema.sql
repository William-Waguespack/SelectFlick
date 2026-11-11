
.mode csv
.separator "|"

BEGIN TRANSACTION;

.import data/Actor.tbl Actor

.import data/Available.tbl Available

.import data/Categorizes.tbl Categorizes

.import data/Director.tbl Director

.import data/Directs.tbl Directs

.import data/Genre.tbl Genre

.import data/Movies.tbl Movies

.import data/Person.tbl Person

.import data/Review.tbl Review

.import data/Stars_In.tbl Stars_In

.import data/Streaming_Service.tbl streaming_service

.import data/Users.tbl User

UPDATE Movies   SET avg_critic_rating = -1.0 WHERE avg_critic_rating = '';
UPDATE Movies   SET avg_pub_rating    = -1.0 WHERE avg_pub_rating    = '';
UPDATE Actor    SET avg_critic_score  = -1.0 WHERE avg_critic_score  = '';
UPDATE Actor    SET avg_pub_score     = -1.0 WHERE avg_pub_score     = '';
UPDATE Director SET avg_critic_score  = -1.0 WHERE avg_critic_score  = '';
UPDATE Director SET avg_pub_score     = -1.0 WHERE avg_pub_score     = '';
UPDATE Review   SET review_text       = NULL WHERE review_text       = '';

COMMIT;
