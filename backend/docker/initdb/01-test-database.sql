-- Runs once, on first init of the db volume. Separate database so tests never touch dev data.
CREATE DATABASE studyfuel_test OWNER studyfuel;
