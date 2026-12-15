-- Built with case scripts 24.0.5
-- create user cp4baid
-- CREATE ROLE cp4baid WITH INHERIT LOGIN ENCRYPTED PASSWORD 'mypassword';

-- please modify location follow your requirement
create tablespace gcddb1_tbs owner cp4baid location '/pgsqldata/gcddb1';
grant create on tablespace gcddb1_tbs to cp4baid;

-- create database gcddb1
create database gcddb1 owner cp4baid tablespace gcddb1_tbs template template0 encoding UTF8 ;
-- Connect to your database and create schema
\c gcddb1;
CREATE SCHEMA IF NOT EXISTS cp4baid AUTHORIZATION cp4baid;
GRANT ALL ON schema cp4baid to cp4baid;

-- create a schema for gcddb1 and set the default
-- connect to the respective database before executing the below commands
SET ROLE cp4baid;
ALTER DATABASE gcddb1 SET search_path TO cp4baid;
revoke connect on database gcddb1 from public;