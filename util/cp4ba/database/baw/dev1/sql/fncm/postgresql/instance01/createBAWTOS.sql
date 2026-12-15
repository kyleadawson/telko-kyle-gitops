-- Built with case scripts 24.0.5
-- create user cp4baid
-- CREATE ROLE cp4baid WITH INHERIT LOGIN ENCRYPTED PASSWORD 'mypassword';

-- please modify location follow your requirement
create tablespace bawtos_tbs owner cp4baid location '/pgsqldata/bawtos';




grant create on tablespace bawtos_tbs to cp4baid;





-- create database bawtos
create database bawtos owner cp4baid tablespace bawtos_tbs template template0 encoding UTF8 ;

-- Connect to your database and create schema
\c bawtos;

CREATE SCHEMA IF NOT EXISTS cp4baid AUTHORIZATION cp4baid;
GRANT ALL ON schema cp4baid to cp4baid;

-- create a schema for bawtos and set the default
-- connect to the respective database before executing the below commands
SET ROLE cp4baid;
ALTER DATABASE bawtos SET search_path TO cp4baid;
revoke connect on database bawtos from public;                                               