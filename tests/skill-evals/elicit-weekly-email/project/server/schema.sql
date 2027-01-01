CREATE TABLE teams (id SERIAL PRIMARY KEY, name TEXT, lead_id INT);
CREATE TABLE tasks (id SERIAL PRIMARY KEY, team_id INT, title TEXT, due_on DATE, closed_at TIMESTAMPTZ);
