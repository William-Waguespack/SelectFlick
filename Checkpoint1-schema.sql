DROP TABLE IF EXISTS Movies;
DROP TABLE IF EXISTS User;
DROP TABLE IF EXISTS Genre;
DROP TABLE IF EXISTS Person;
DROP TABLE IF EXISTS Actor;
DROP TABLE IF EXISTS Director;
DROP TABLE IF EXISTS streaming_service;
DROP TABLE IF EXISTS Review;
DROP TABLE IF EXISTS Stars_In;
DROP TABLE IF EXISTS Directs;
DROP TABLE IF EXISTS Categorizes;
DROP TABLE IF EXISTS Available;

--Movie
CREATE TABLE Movies (
movie_id INTEGER PRIMARY KEY,
title VARCHAR(100) NOT NULL,
release_date date NOT NULL,
runtime integer NOT NULL,
description TEXT,
avg_critic_rating decimal DEFAULT -1.0,
avg_pub_rating decimal DEFAULT -1.0
);
--Authors & Contribution: Luc Le: 50%, William Waguespack: 50%


--User
CREATE TABLE User(
user_id INTEGER PRIMARY KEY,
username VARCHAR(100) NOT NULL,
email VARCHAR(100) NOT NULL,
user_type TEXT NOT NULL DEFAULT 'PUBLIC'
              CHECK (user_type IN ('PUBLIC', 'CRITIC', 'ADMIN'))
);
--Authors & Contribution: Luc Le: 50%, William Waguespack: 50%

--Genre
CREATE TABLE Genre(
genre_id INTEGER PRIMARY KEY,
genre_name VARCHAR(50) NOT NULL,
description TEXT
);
--Authors & Contribution: Luc Le: 50%, William Waguespack: 50%

--Person
CREATE TABLE Person(
person_id INTEGER PRIMARY KEY,
name VARCHAR(100) NOT NULL
);
--Authors & Contribution: Luc Le: 50%, William Waguespack: 50%

--Actor
CREATE TABLE Actor(
person_id INTEGER PRIMARY KEY,
avg_critic_score decimal DEFAULT -1.0,
avg_pub_score decimal DEFAULT -1.0
);
--Authors & Contribution: Luc Le: 50%, William Waguespack: 50%

--Director
CREATE TABLE Director(
person_id INTEGER PRIMARY KEY,
avg_critic_score decimal DEFAULT -1.0,
avg_pub_score decimal DEFAULT -1.0
);
--Authors & Contribution: Luc Le: 50%, William Waguespack: 50%

--Streaming Service
CREATE TABLE streaming_service(
service_id INTEGER PRIMARY KEY,
service_name VARCHAR(100) NOT NULL,
monthly_price decimal DEFAULT 0.0
);
--Authors & Contribution: Luc Le: 50%, William Waguespack: 50%

--Review
CREATE TABLE Review(
review_id INTEGER PRIMARY KEY,
movie_id INTEGER,
user_id INTEGER,
rating decimal DEFAULT -1.0,
review_date date NOT NULL,
review_text TEXT
);
--Authors & Contribution: Luc Le: 50%, William Waguespack: 50%

--Stars In
CREATE TABLE Stars_In(
movie_id INTEGER,
actor_id INTEGER
);
--Authors & Contribution: Luc Le: 50%, William Waguespack: 50%

--Directs
CREATE TABLE Directs(
movie_id INTEGER,
director_id INTEGER
);
--Authors & Contribution: Luc Le: 50%, William Waguespack: 50%

--Categorizes
CREATE TABLE Categorizes(
movie_id INTEGER,
genre_id INTEGER
);
--Authors & Contribution: Luc Le: 50%, William Waguespack: 50%

--Available
CREATE TABLE Available(
movie_id INTEGER,
service_id INTEGER
);
--Authors & Contribution: Luc Le: 50%, William Waguespack: 50%
