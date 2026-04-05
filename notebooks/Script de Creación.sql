-- =========================================================================
-- 0. LIMPIEZA PREVIA (Drop tables)
-- Borra las tablas si ya existen para evitar errores al crearlas de nuevo.
-- CASCADE asegura que también se borren las relaciones (Foreign Keys) que dependan de ellas.
-- =========================================================================

DROP TABLE IF EXISTS shots CASCADE;
DROP TABLE IF EXISTS appearances CASCADE;
DROP TABLE IF EXISTS teamstats CASCADE;
DROP TABLE IF EXISTS games CASCADE;
DROP TABLE IF EXISTS results CASCADE;
DROP TABLE IF EXISTS teams CASCADE;
DROP TABLE IF EXISTS players CASCADE;
DROP TABLE IF EXISTS leagues CASCADE;

-- =========================================================================
-- 1. TABLAS DIMENSIONALES (CATÁLOGOS)
-- =========================================================================

CREATE TABLE leagues (
    "leagueID" INT PRIMARY KEY,
    "name" VARCHAR(100),
    "understatNotation" VARCHAR(50)
);

CREATE TABLE players (
    "playerID" INT PRIMARY KEY,
    "name" VARCHAR(150)
);

CREATE TABLE teams (
    "teamID" INT PRIMARY KEY,
    "name" VARCHAR(100)
);

CREATE TABLE results (
    "resultID" INT PRIMARY KEY,
    "date" DATE,
    "home_team" VARCHAR(100),
    "away_team" VARCHAR(100),
    "home_score" INT,
    "away_score" INT,
    "tournament" VARCHAR(100),
    "city" VARCHAR(100),
    "country" VARCHAR(100),
    "neutral" BOOLEAN,
    "year" INT,
    "month" INT,
    "day_of_week" INT
);

-- =========================================================================
-- 2. TABLAS DE HECHOS (TRANSACCIONALES)
-- =========================================================================

CREATE TABLE games (
    "gameID" INT PRIMARY KEY,
    "leagueID" INT REFERENCES leagues("leagueID"),
    "season" INT,
    "date" TIMESTAMP,
    "homeTeamID" INT, 
    "awayTeamID" INT, 
    "homeGoals" INT,
    "awayGoals" INT,
    "homeProbability" NUMERIC,
    "drawProbability" NUMERIC,
    "awayProbability" NUMERIC,
    "homeGoalsHalfTime" INT,
    "awayGoalsHalfTime" INT,
    "year" INT,
    "month" INT,
    "day_of_week" INT
);

CREATE TABLE teamstats (
    "gameID" INT REFERENCES games("gameID"),
    "teamID" INT REFERENCES teams("teamID"),
    "season" INT,
    "date" TIMESTAMP,
    "location" VARCHAR(10),
    "goals" INT,
    "xGoals" NUMERIC,
    "shots" INT,
    "shotsOnTarget" INT,
    "deep" INT,
    "ppda" NUMERIC,
    "fouls" INT,
    "corners" INT,
    "yellowCards" NUMERIC, 
    "redCards" INT,
    "result" VARCHAR(5),
    "year" INT,
    "month" INT,
    "day_of_week" INT,
    PRIMARY KEY ("gameID", "teamID")
);

CREATE TABLE appearances (
    "gameID" INT REFERENCES games("gameID"),
    "playerID" INT REFERENCES players("playerID"),
    "goals" INT,
    "ownGoals" INT,
    "shots" INT,
    "xGoals" NUMERIC,
    "xGoalsChain" NUMERIC,
    "xGoalsBuildup" NUMERIC,
    "assists" INT,
    "keyPasses" INT,
    "xAssists" NUMERIC,
    "position" VARCHAR(50),
    "positionOrder" INT,
    "yellowCard" INT,
    "redCard" INT,
    "time" INT,
    "substituteIn" INT,
    "substituteOut" INT,
    "leagueID" INT, 
    PRIMARY KEY ("gameID", "playerID")
);

CREATE TABLE shots (
    "gameID" INT REFERENCES games("gameID"),
    "shooterID" INT REFERENCES players("playerID"),
    "assisterID" INT, 
    "minute" INT,
    "situation" VARCHAR(50),
    "lastAction" VARCHAR(50),
    "shotType" VARCHAR(50),
    "shotResult" VARCHAR(50),
    "xGoal" NUMERIC,
    "positionX" NUMERIC,
    "positionY" NUMERIC
);