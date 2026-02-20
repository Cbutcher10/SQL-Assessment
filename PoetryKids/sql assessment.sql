-- 1.The poetry in this database is the work of children in grades 1 through 5.
-- a. How many poets from each grade are represented in the data?
-- b. How many of the poets in each grade are Male and how many are Female? Only return the poets identified as Male or Female.
-- c. Briefly describe the trend you see across grade levels.
SELECT 
g.name AS grade,
ge.name AS gender,
COUNT(a.id) AS poet_count
FROM author a
JOIN grade g
ON a.grade_id = g.id
JOIN gender ge
ON a.gender_id = ge.id
WHERE ge.name IN ('Male', 'Female')
GROUP BY g.name, ge.name
ORDER BY g.name, ge.name;
-- lower grades normally have less poets

-- 2.Two foods that are favorites of children are pizza and hamburgers. Which of these things do children write about more often? Which do they have the most to say about when they do? a. Return the total number of poems that mention pizza and total number that mention the word hamburger in the TEXT or TITLE, also return the average character count for poems that mention pizza and also for poems that mention the word hamburger in the TEXT or TITLE. Do this in a single query, (i.e. your output should contain all the information).
SELECT
'pizza'  AS food,
COUNT(*) AS poem_count,
AVG(char_count)AS avg_char_count
FROM poem
WHERE title ILIKE '%pizza%'
OR text  ILIKE '%pizza%'

UNION ALL

SELECT
'hamburger' AS food,
COUNT(*) AS poem_count,
AVG(char_count) AS avg_char_count
FROM poem
WHERE title ILIKE '%hamburger%'
OR text  ILIKE '%hamburger%';

-- 3.Do longer poems have more emotional intensity compared to shorter poems?
-- a. Start by writing a query to return each emotion in the database with its average intensity and average character count.
-- Which emotion is associated the longest poems on average?
-- Which emotion has the shortest?
SELECT
e.name AS emotion,
AVG(pe.intensity_percent) AS avg_intensity_percent,
AVG(p.char_count) AS avg_char_count
FROM poem_emotion pe
JOIN emotion e
ON pe.emotion_id = e.id
JOIN poem p
ON pe.poem_id = p.id
GROUP BY e.name
ORDER BY e.name;

SELECT
e.name AS emotion,
AVG(pe.intensity_percent) AS avg_intensity_percent,
AVG(p.char_count) AS avg_char_count
FROM poem_emotion pe
JOIN emotion e
ON pe.emotion_id = e.id
JOIN poem p
ON pe.poem_id = p.id
GROUP BY e.name
ORDER BY avg_char_count DESC
LIMIT 1;

SELECT
e.name AS emotion,
AVG(pe.intensity_percent) AS avg_intensity_percent,
AVG(p.char_count) AS avg_char_count
FROM poem_emotion pe
JOIN emotion e
ON pe.emotion_id = e.id
JOIN poem p
ON pe.poem_id = p.id
GROUP BY e.name
ORDER BY avg_char_count ASC
LIMIT 1;

-- 4.Compare the 5 most joyful poems by 1st graders to the 5 most joyful poems by 5th graders.
-- a. Which group writes the most joyful poems according to the intensity score?
-- -- b. How many times do males show up in the top 5 poems for each grade? Females?
WITH joyful_poems AS (
SELECT
p.id AS poem_id,
p.title,
p.text,
p.char_count,
pe.intensity_percent AS joy_intensity,
a.name AS author_name,
g.name AS grade,
ge.name AS gender
FROM poem_emotion pe
JOIN emotion e  ON pe.emotion_id = e.id
JOIN poem p     ON pe.poem_id = p.id
JOIN author a   ON p.author_id = a.id
JOIN grade g    ON a.grade_id = g.id
JOIN gender ge  ON a.gender_id = ge.id
WHERE e.name = 'Joy'
)

SELECT
poem_id,
title,
author_name,
grade,
gender,
joy_intensity,
char_count
FROM joyful_poems
WHERE grade = '1st Grade'
ORDER BY joy_intensity DESC, char_count DESC
LIMIT 5;

WITH joyful_poems AS (
SELECT
p.id AS poem_id,
p.title,
p.char_count,
pe.intensity_percent AS joy_intensity,
a.name AS author_name,
g.name AS grade,
ge.name AS gender
FROM poem_emotion pe
JOIN emotion e    ON pe.emotion_id = e.id
JOIN poem p       ON pe.poem_id = p.id
JOIN author a     ON p.author_id = a.id
JOIN grade g      ON a.grade_id = g.id
JOIN gender ge    ON a.gender_id = ge.id
WHERE e.name = 'Joy'
)

SELECT
poem_id,
title,
author_name,
grade,
gender,
joy_intensity,
char_count
FROM joyful_poems
WHERE grade = '5th Grade'
ORDER BY joy_intensity DESC, char_count DESC
LIMIT 5;

-- 5.Robert Frost was a famous American poet. There is 1 poet named robert per grade.
-- a. Examine the 5 poets in the database with the name robert. Create a report showing the distribution of emotions that characterize their work by grade.
-- b. Export this report to Excel and create an appropriate visualization that shows what you have found. c. Write a short description that summarizes the visualization.
WITH roberts AS (
SELECT 
a.id AS author_id,
a.name AS author_name,
g.name AS grade
FROM author a
JOIN grade g
ON a.grade_id = g.id
WHERE a.name ILIKE 'Robert'
),

robert_poems AS (
SELECT
r.author_name,
r.grade,
e.name AS emotion,
pe.intensity_percent
FROM roberts r
JOIN poem p
ON p.author_id = r.author_id
JOIN poem_emotion pe
ON pe.poem_id = p.id
JOIN emotion e
ON e.id = pe.emotion_id
)

SELECT
grade,
emotion,
COUNT(*) AS num_poems,
AVG(intensity_percent) AS avg_intensity
FROM robert_poems
GROUP BY grade, emotion
ORDER BY grade, emotion;