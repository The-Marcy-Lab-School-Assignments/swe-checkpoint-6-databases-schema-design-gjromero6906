-- schema.sql
-- Checkpoint: Schema Design
--
-- Scenario: A cooking platform where chefs publish recipes.
--   - Chefs have a name, hometown, and specialty cuisine.
--   - Each chef can author many recipes.
--   - Each recipe has a title, description, and cook time in minutes.
--   - Recipes use ingredients. An ingredient has a name and a unit (e.g. 'cups', 'grams').
--   - A single recipe uses many ingredients, and the same ingredient can appear
--     in many different recipes. The association also stores the quantity used.
--
-- Your task:
--   Part 1 — Design the schema. Write DROP, CREATE, and INSERT statements below.
--   Part 2 — Write SQL queries to answer the 5 questions at the bottom of this file.
--
-- Run your file to verify it works without errors:
--   Mac:     psql -f schema.sql
--   Windows: sudo -u postgres psql -f schema.sql
--
-- Run it a second time to confirm it still works cleanly.

-- ============================================================
-- Step 1: Create the database and connect to it
-- ============================================================

DROP DATABASE IF EXISTS cooking_db;

CREATE DATABASE cooking_db;

\c cooking_db

-- ============================================================
-- Step 2: Drop tables in reverse dependency order
-- (most dependent first, so foreign key constraints aren't violated)
-- ============================================================
DROP TABLE IF EXISTS quantity;

DROP TABLE IF EXISTS ingredients;

DROP TABLE IF EXISTS recipes;

DROP TABLE IF EXISTS chefs;

-- ============================================================
-- Step 3: Create tables in dependency order
-- (parent tables first, then tables that reference them)
--
-- Requirements:
--   [ ] Every table has a SERIAL PRIMARY KEY named after the table (e.g. chef_id)
--   [ ] All columns have appropriate data types
--   [ ] Foreign key columns use REFERENCES other_table(other_table_id)
--   [ ] The association table has UNIQUE (col1, col2) on its two foreign key columns
--   [ ] At least two columns across the schema have NOT NULL constraints
-- ============================================================
CREATE TABLE chefs (
    chef_id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    home_town TEXT NOT NULL,
    specialty TEXT NOT NULL
);

CREATE TABLE ingredients (
    ingredient_id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    unit TEXT NOT NULL
);

CREATE TABLE recipes (
    recipes_id SERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    cook_time INTEGER NOT NULL,
    owner INTEGER REFERENCES chefs (chef_id) ON DELETE CASCADE
);

CREATE TABLE quantity (
    quantity_id SERIAL PRIMARY KEY,
    recipes_id INTEGER REFERENCES recipes (recipes_id) ON DELETE CASCADE,
    ingredients_id INTEGER REFERENCES ingredients (ingredient_id) ON DELETE CASCADE,
    quantity INTEGER NOT NULL,
    UNIQUE (recipes_id, ingredients_id)
);
-- ============================================================
-- Step 4: Seed each table with at least 3 rows of realistic data
-- ============================================================
INSERT INTO
    chefs (name, home_town, specialty)
VALUES (
        'Sofia Reyes',
        'Mexico City, Mexico',
        'Mexican'
    ),
    (
        'James Park',
        'Seoul, South Korea',
        'Korean'
    ),
    (
        'Marcus Samuelsson',
        'Munich, Germany',
        'German'
    );

INSERT INTO
    recipes (
        title,
        description,
        cook_time,
        owner
    )
VALUES (
        'quesadilla',
        'a Mexican dish consisting of a tortilla',
        10,
        1
    ),
    (
        'Kimchi',
        'Fermented vegetables, usually napa cabbage, rich in probiotics and spice.',
        72,
        2
    ),
    (
        'Jollof Rice',
        'a popular West African one-pot dish made with rice, tomatoes, onions, and spices',
        4,
        3
    );

INSERT INTO
    ingredients (name, unit)
VALUES ('Cheese', 'ounces'),
    ('napa cabbage', 'whole'),
    ('beef chunks', 'cups'),
    ('galic', 'cloves');

INSERT INTO
    quantity (
        recipes_id,
        ingredients_id,
        quantity
    )
VALUES (1, 1, 3),
    (2, 2, 4),
    (3, 3, 2),
    (1, 4, 2),
    (2, 4, 1),
    (3, 4, 3);
-- ============================================================
-- Step 5: Write queries to answer each question below
-- ============================================================

-- Question 1:
-- What recipes has the chef named 'Marcus Samuelsson' authored?
-- Show the recipe title and cook time in minutes.
SELECT *
FROM recipes
    join chefs on chefs.chef_id = recipes.owner
WHERE
    chefs.name = 'Marcus Samuelsson';
-- Question 2:
-- What ingredients does the recipe titled 'Jollof Rice' use?
-- Show the ingredient name, unit, and quantity.
SELECT ingredients.name, ingredients.unit, quantity.quantity
FROM
    ingredients
    JOIN quantity ON quantity.ingredients_id = ingredients.ingredient_id
    JOIN recipes ON recipes.recipes_id = quantity.recipes_id
    join chefs on chefs.chef_id = recipes.owner
WHERE
    recipes.title = 'Jollof Rice';
-- Question 3:
-- How many recipes has each chef authored?
-- Show the chef's name and their recipe count.
-- Order by recipe count from highest to lowest.
SELECT chefs.name, count(recipes.recipes_id)
FROM recipes
    JOIN chefs ON chefs.chef_id = recipes.owner
GROUP BY
    chefs.chef_id
ORDER BY count(recipes.recipes_id) DESC;
-- Question 4:
-- Which ingredients are used in more than 3 recipes?
-- Show the ingredient name and the number of recipes it appears in.
SELECT ingredients.name, COUNT(recipes.recipes_id)
FROM
    quantity
    JOIN recipes ON quantity.recipes_id = recipes.recipes_id
    JOIN ingredients ON quantity.ingredients_id = ingredients.ingredient_id
GROUP BY
    ingredients.name
Having
    COUNT(recipes.recipes_id) > 2;