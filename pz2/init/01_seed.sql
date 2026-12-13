CREATE TABLE IF NOT EXISTS items (
    id   SERIAL PRIMARY KEY,
    name TEXT NOT NULL
);
INSERT INTO items (name) VALUES ('first item'), ('second item'), ('Баранов А.П. БСБО-23-25');
