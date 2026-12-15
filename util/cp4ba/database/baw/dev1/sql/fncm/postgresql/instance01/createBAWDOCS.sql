-- Built with case scripts 24.0.5
-- create user cp4baid
-- CREATE ROLE cp4baid WITH INHERIT LOGIN ENCRYPTED PASSWORD 'mypassword';

-- please modify location follow your requirement
create tablespace bawdocs_tbs owner cp4baid location '/pgsqldata/bawdocs';




grant create on tablespace bawdocs_tbs to cp4baid;





-- create database bawdocs
create database bawdocs owner cp4baid tablespace bawdocs_tbs template template0 encoding UTF8 ;

-- Connect to your database and create schema
\c bawdocs;

CREATE SCHEMA IF NOT EXISTS cp4baid AUTHORIZATION cp4baid;
GRANT ALL ON schema cp4baid to cp4baid;

-- create a schema for bawdocs and set the default
-- connect to the respective database before executing the below commands
SET ROLE cp4baid;
ALTER DATABASE bawdocs SET search_path TO cp4baid;
revoke connect on database bawdocs from public;