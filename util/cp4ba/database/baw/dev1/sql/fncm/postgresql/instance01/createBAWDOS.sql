-- Built with case scripts 24.0.5
-- create user cp4baid
-- CREATE ROLE cp4baid WITH INHERIT LOGIN ENCRYPTED PASSWORD 'mypassword';

-- please modify location follow your requirement
create tablespace bawdos_tbs owner cp4baid location '/pgsqldata/bawdos';




grant create on tablespace bawdos_tbs to cp4baid;





-- create database bawdos
create database bawdos owner cp4baid tablespace bawdos_tbs template template0 encoding UTF8 ;

-- Connect to your database and create schema
\c bawdos;

CREATE SCHEMA IF NOT EXISTS cp4baid AUTHORIZATION cp4baid;
GRANT ALL ON schema cp4baid to cp4baid;

-- create a schema for bawdos and set the default
-- connect to the respective database before executing the below commands
SET ROLE cp4baid;
ALTER DATABASE bawdos SET search_path TO cp4baid;
revoke connect on database bawdos from public;