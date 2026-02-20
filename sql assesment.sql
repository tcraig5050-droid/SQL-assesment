-- 1.
-- The poetry in this database is the work of children in grades 1 through 5.
-- a. How many poets from each grade are represented in the data?
SELECT
  grade_id,
  COUNT(*) AS poet_count
FROM author
GROUP BY grade_id
ORDER BY grade_id;

--   1st: 623
-- 	2nd: 1437
-- 	3rd: 2344
-- 	4th: 3288
-- 	5th: 3464

-- b. How many of the poets in each grade are Male and how many are Female? Only return the poets identified as Male or Female.
SELECT
  author.grade_id,
  SUM(CASE WHEN gender.name = 'Male' THEN 1 ELSE 0 END)   AS male_total,
  SUM(CASE WHEN gender.name = 'Female' THEN 1 ELSE 0 END) AS female_total
FROM author
INNER JOIN gender
  ON author.gender_id = gender.id
WHERE gender.name IN ('Male', 'Female')
GROUP BY author.grade_id
ORDER BY author.grade_id DESC;
	-- fith:   m:757   f:1294
	-- fourth: m:723   f:1241
	-- third:  m:577   f:948
	-- second: m:412   f:605
	-- first:  m:163   f:243

-- 2.
-- Two foods that are favorites of children are pizza and hamburgers. Which of these things do children write about more often? 
SELECT
	SUM(CASE WHEN text ilike '%pizza%' THEN 1 ELSE 0 END) AS pizza_poems,
	SUM(CASE WHEN text ilike '%hamburger%' THEN 1 ELSE 0 END) AS hamburger_poems
FROM poem;
	-- pizza poems = 225 
	-- hamburger poems = 28

-- Which do they have the most to say about when they do?  Pizza?

-- a. Return the total number of poems that mention pizza and total number that mention the word hamburger in the TEXT or TITLE,
--  also return the average character count for poems that mention pizza 
-- and also for poems that mention the word hamburger in the TEXT or TITLE. 
-- -Do this in a single query, (i.e. your output should contain all the information).

	SELECT
  SUM(CASE 
        WHEN title ILIKE '%pizza%' 
          OR text ILIKE '%pizza%' 
        THEN 1 
        ELSE 0 
      END) AS pizza_poems,

  SUM(CASE 
        WHEN title ILIKE '%hamburger%' 
          OR text ILIKE '%hamburger%' 
        THEN 1 
        ELSE 0 
      END) AS hamburger_poems,

  ROUND(AVG(CASE 
        WHEN title ILIKE '%pizza%' 
          OR text ILIKE '%pizza%' 
        THEN LENGTH(text) 
      END)) AS avg_chars_pizza,

  ROUND(AVG(CASE 
        WHEN title ILIKE '%hamburger%' 
          OR text ILIKE '%hamburger%' 
        THEN LENGTH(text) 
      END)) AS avg_chars_hamburger

FROM poem;

	-- pizza poems - 227
	-- hamburger poems - 31
	-- avg chars pizza - 240
	-- avg chars hamburger - 248 


-- 3. 
-- Do longer poems have more emotional intensity compared to shorter poems?
SELECT
  intensity_percent,
  ROUND(AVG(emotion_id),2) AS avg_length
FROM poem_emotion
GROUP BY intensity_percent
ORDER BY avg_length ASC;
-- no, intensity flucuates through out the data set regardless of poem length. 

-- a. Start by writing a query to return each emotion in the database with its average intensity and average character count.

SELECT emotion_id, ROUND(AVG(intensity_percent),2) AS avg_intensity, ROUND(AVG(char_count),2) AS avg_character_count
FROM poem_emotion
INNER JOIN poem
ON poem.id = poem_emotion.id
GROUP BY  emotion_id;
-- Which emotion is associated the longest poems on average?
SELECT name
FROM emotion

-- 4 or joy has the highest char count/ longest poems.
-- Which emotion has the shortest?

-- 3 or sadness had the shortest poems/char count. 

-- b. Convert the query you wrote in part a into a CTE. Then find the 5 most intense poems that express anger and whether they are to be longer or shorter than the average angry poem.

WITH angry_poems AS 
  (SELECT
    poem.id,
    poem.title,
    poem.char_count,
    poem_emotion.intensity_percent
  FROM poem_emotion
  JOIN poem
    ON poem.id = poem_emotion.id
  WHERE poem_emotion.emotion_id = 1),
avg_angry AS (
  SELECT AVG(char_count) AS avg_angry_char_count
  FROM angry_poems)
SELECT
  angry_poems.id,
  angry_poems.title,
  angry_poems.intensity_percent,
  angry_poems.char_count,
  ROUND(avg_angry.avg_angry_char_count, 2) AS avg_angry_char_count,
  CASE
    WHEN angry_poems.char_count > avg_angry.avg_angry_char_count THEN 'Longer'
    WHEN angry_poems.char_count < avg_angry.avg_angry_char_count THEN 'Shorter'
    ELSE 'Same'
  END AS longer_or_shorter_than_avg_angry
FROM angry_poems
CROSS JOIN avg_angry
ORDER BY angry_poems.intensity_percent DESC
LIMIT 5;
-- What is the most angry poem about?
   -- A orange tom cat 
-- Do you think these are all classified correctly?

SELECT 
    poem.id,
    poem.title,
    poem.text
FROM poem_emotion
JOIN poem
    ON poem.id = poem_emotion.poem_id
WHERE poem_emotion.emotion_id = 1
LIMIT 20;

-- NO, i'dont beleive they are classified correctly. ex: A sleepy mouse 

-- 4. Compare the 5 most joyful poems by 1st graders to the 5 most joyful poems by 5th graders.
SELECT pe.id,title,intensity_percent,emotion_id
FROM poem_emotion as pe
JOIN poem 
    ON poem.id = pe.poem_id
WHERE pe.emotion_id = 4    
  AND poem.grade = 4
ORDER BY pe.intensity_percent DESC
LIMIT 5;
-- a. Which group writes the most joyful poems according to the intensity score?
-- b. How many times do males show up in the top 5 poems for each grade? Females?



