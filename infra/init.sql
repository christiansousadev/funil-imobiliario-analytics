\getenv meta_pwd METABASE_DB_PASSWORD
\getenv leitor_pwd LEITOR_PASSWORD
CREATE ROLE metadata_app LOGIN PASSWORD :'meta_pwd';
CREATE DATABASE metadados OWNER metadata_app;
CREATE ROLE leitor_painel LOGIN PASSWORD :'leitor_pwd';
CREATE SCHEMA painel;
GRANT USAGE ON SCHEMA painel TO leitor_painel;
ALTER DEFAULT PRIVILEGES IN SCHEMA painel GRANT SELECT ON TABLES TO leitor_painel;
