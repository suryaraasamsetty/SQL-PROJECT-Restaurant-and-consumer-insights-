CREATE DATABASE RESTAURENT;
USE RESTAURENT;

-- 1. CONSUMERS TABLE
CREATE TABLE CONSUMERS (
    CONSUMER_ID VARCHAR(10) PRIMARY KEY,
    CITY VARCHAR(255),
    STATE VARCHAR(255),
    COUNTRY VARCHAR(255),
    LATITUDE DECIMAL(10,7),
    LONGITUDE DECIMAL(10,7),
    SMOKER VARCHAR(10),
    DRINK_LEVEL VARCHAR(50),
    TRANSPORTATION_METHOD VARCHAR(50),
    MARITAL_STATUS VARCHAR(20),
    CHILDREN VARCHAR(20),
    AGE INT,
    OCCUPATION VARCHAR(50),
    BUDGET VARCHAR(10)
);
SELECT * FROM CONSUMERS;


-- 2. RESTAURANTS TABLE
CREATE TABLE RESTAURANTS (
    RESTAURANT_ID INT PRIMARY KEY,
    NAME VARCHAR(255),
    CITY VARCHAR(255),
    STATE VARCHAR(255),
    COUNTRY VARCHAR(255),
    ZIP_CODE VARCHAR(10),
    LATITUDE DECIMAL(10,8),
    LONGITUDE DECIMAL(11,8),
    ALCOHOL_SERVICE VARCHAR(50),
    SMOKING_ALLOWED VARCHAR(50),
    PRICE VARCHAR(10),
    FRANCHISE VARCHAR(5),
    AREA VARCHAR(10),
    PARKING VARCHAR(50)
);
SELECT * FROM RESTAURANTS;


-- 3. RESTAURANT_CUISINE TABLE
CREATE TABLE RESTAURANT_CUISINE (
    RESTAURANT_ID INT,
    CUISINE VARCHAR(255),
    PRIMARY KEY (RESTAURANT_ID, CUISINE),
    FOREIGN KEY (RESTAURANT_ID) REFERENCES RESTAURANTS(RESTAURANT_ID)
);
SELECT * FROM RESTAURANT_CUISINE;


-- 4. CONSUMER_PREFERENCES TABLE
CREATE TABLE CONSUMER_PREFERENCES (
    CONSUMER_ID VARCHAR(10),
    PREFERRED_CUISINE VARCHAR(255),
    PRIMARY KEY (CONSUMER_ID, PREFERRED_CUISINE),
    FOREIGN KEY (CONSUMER_ID) REFERENCES CONSUMERS(CONSUMER_ID)
);
SELECT * FROM CONSUMER_PREFERENCES;


-- 5. RATINGS TABLE
CREATE TABLE RATINGS (
    CONSUMER_ID VARCHAR(10),
    RESTAURANT_ID INT,
    OVERALL_RATING INT,
    FOOD_RATING INT,
    SERVICE_RATING INT,
    PRIMARY KEY (CONSUMER_ID, RESTAURANT_ID),
    FOREIGN KEY (CONSUMER_ID) REFERENCES CONSUMERS(CONSUMER_ID),
    FOREIGN KEY (RESTAURANT_ID) REFERENCES RESTAURANTS(RESTAURANT_ID)
);
SELECT * FROM RATINGS;

-- AFTER CREATING NECESSARY TABLES IN MYSQL WORKBENCH, USED THE TABLE DATA IMPORT WIZARD TO IMPORT DATA FROM CSV FILES INTO THE TABLES


-- FILTERING DATA BASED ON SPECIFIC CRITERIA
-- 1.List all details of consumers who lives in the city of "Cuernavaca"
SELECT *
FROM CONSUMERS
WHERE CITY = 'CUERNAVACA';


-- 2.Find the Consumer_ID, Age, and Occupation of all consumers who are 'Students' AND are 'Smokers'.
SELECT CONSUMER_ID, AGE, OCCUPATION
FROM CONSUMERS
WHERE SMOKER = 'YES' AND OCCUPATION = 'STUDENT';


-- 3.Show restaurants serving Wine & Beer with a Medium price level.
SELECT NAME, CITY, ALCOHOL_SERVICE, PRICE
FROM RESTAURANTS
WHERE ALCOHOL_SERVICE = 'WINE & BEER' AND PRICE = 'MEDIUM';


-- 4.Find the names and cities of restaurants that are part of a 'Franchise'.
SELECT NAME, CITY
FROM RESTAURANTS
WHERE FRANCHISE = 'YES';


-- 5.Show the Consumer_ID, Restaurant_ID, and Overall_Rating for all ratings where the Overall_Rating was 'Highly Satisfactory' (which corresponds to a value of 2)
SELECT CONSUMER_ID, RESTAURANT_ID, OVERALL_RATING
FROM RATINGS
WHERE OVERALL_RATING = 2;



-- JOINS WITH SUBQUERIES
-- 1.List the names and cities of all restaurants that have an Overall_Rating of 2 (Highly Satisfactory) from at least one consumer.
SELECT DISTINCT RES.NAME, RES.CITY
FROM RESTAURANTS RES
JOIN RATINGS RA
ON RES.RESTAURANT_ID = RA.RESTAURANT_ID
WHERE RES.RESTAURANT_ID IN (
    SELECT RESTAURANT_ID
    FROM RATINGS 
    WHERE OVERALL_RATING = 2
);


-- 2.Find the Consumer_ID and Age who have rated restaurants located in 'San Luis Potosi'.
SELECT DISTINCT C.CONSUMER_ID,C.AGE 
FROM CONSUMERS C
INNER JOIN RATINGS RA ON 
C.CONSUMER_ID = RA.CONSUMER_ID
WHERE RA.RESTAURANT_ID IN (
     SELECT RESTAURANT_ID
     FROM RESTAURANTS 
     WHERE CITY = 'SAN LUIS POTOSI');
     
     
-- 3.List the names of restaurants that serve 'Mexican' cuisine and have been rated by consumer 'U1001'.
SELECT RES.NAME AS RESTAURANT_NAME 
FROM RESTAURANTS RES
INNER JOIN RESTAURANT_CUISINE RC ON 
RC.RESTAURANT_ID = RES.RESTAURANT_ID
WHERE RC.CUISINE='MEXICAN' 
AND RES.RESTAURANT_ID IN( 
     SELECT RESTAURANT_ID 
     FROM RATINGS
     WHERE CONSUMER_ID='U1001');


-- 4.Find all details of consumers who prefer 'American' cuisine AND have a 'Medium' budget.
SELECT * 
FROM CONSUMERS C
INNER JOIN CONSUMER_PREFERENCES CP
ON C.CONSUMER_ID = CP.CONSUMER_ID
WHERE CP.PREFERRED_CUISINE ='AMERICAN' AND 
    C.CONSUMER_ID IN(
	   SELECT CONSUMER_ID 
       FROM CONSUMERS
       WHERE BUDGET='MEDIUM');

-- WITHOUT SUBQUERY
SELECT C.*
FROM CONSUMERS C
JOIN CONSUMER_PREFERENCES CP
ON C.CONSUMER_ID = CP.CONSUMER_ID
WHERE CP.PREFERRED_CUISINE = 'AMERICAN' AND C.BUDGET = 'MEDIUM';


-- 5.Find restaurants with Food_Rating below the overall average.
SELECT DISTINCT RES.NAME, RES.CITY
FROM RESTAURANTS RES
INNER JOIN RATINGS RA 
ON RES.RESTAURANT_ID = RA.RESTAURANT_ID
WHERE RA.FOOD_RATING < (
    SELECT AVG(FOOD_RATING) 
    FROM RATINGS
);


-- 6.Find consumers (Consumer_ID, Age, Occupation) who have rated at least one restaurant but have NOT rated any restaurant that serves 'Italian' cuisine.
SELECT DISTINCT C.CONSUMER_ID, C.AGE, C.OCCUPATION
FROM CONSUMERS C
INNER JOIN RATINGS RA 
ON C.CONSUMER_ID = RA.CONSUMER_ID
WHERE C.CONSUMER_ID NOT IN (
    SELECT DISTINCT RA.CONSUMER_ID
    FROM RATINGS RA
    INNER JOIN RESTAURANT_CUISINE RC 
	ON RA.RESTAURANT_ID = RC.RESTAURANT_ID
    WHERE RC.CUISINE = 'ITALIAN'
);


-- 7.List restaurants (Name) that have received ratings from consumers older than 30.
SELECT DISTINCT RES.NAME AS RESTAURANT_NAME
FROM RESTAURANTS RES
INNER JOIN RATINGS RA ON
RA.RESTAURANT_ID = RES.RESTAURANT_ID
WHERE RA.CONSUMER_ID IN(
    SELECT CONSUMER_ID 
    FROM CONSUMERS 
    WHERE AGE>30);


-- 8.Find consumers who prefer Mexican cuisine and gave an Overall_Rating of 0.
SELECT C.CONSUMER_ID, C.OCCUPATION
FROM CONSUMERS C
JOIN CONSUMER_PREFERENCES CP ON C.CONSUMER_ID = CP.CONSUMER_ID
WHERE CP.PREFERRED_CUISINE = 'Mexican'
AND C.CONSUMER_ID IN (
      SELECT CONSUMER_ID
      FROM RATINGS
      WHERE OVERALL_RATING = 0
  );
  
-- 9.Find Most active reviewers by occupation and drink level
SELECT c.OCCUPATION, c.DRINK_LEVEL, COUNT(DISTINCT C.CONSUMER_ID) AS COUNT_REVIEWERS
FROM CONSUMERS C
JOIN RATINGS R ON C.CONSUMER_ID = R.CONSUMER_ID
GROUP BY OCCUPATION, DRINK_LEVEL
ORDER BY COUNT_REVIEWERS DESC;

-- 10.List the names and cities of restaurants that serve 'Pizzeria' cuisine and are located in a city where at least one 'Student' consumer lives.
SELECT DISTINCT RES.NAME AS RESTAURANT_NAME, RES.CITY
FROM RESTAURANTS RES
JOIN RESTAURANT_CUISINE RC 
ON RES.RESTAURANT_ID = RC.RESTAURANT_ID
WHERE RC.CUISINE = 'PIZZERIA'
AND RES.CITY IN (
      SELECT DISTINCT CITY
      FROM CONSUMERS 
      WHERE OCCUPATION = 'STUDENT'
  );

-- 11.Find consumers (Consumer_ID, Age) who are 'Social Drinkers' and have rated a restaurant that has 'No' parking.
SELECT C.CONSUMER_ID,C.AGE
FROM CONSUMERS C
INNER JOIN RATINGS RA ON 
C.CONSUMER_ID = RA.CONSUMER_ID
WHERE C.DRINK_LEVEL = 'SOCIAL DRINKERS' 
AND RA.RESTAURANT_ID IN (
     SELECT RESTAURANT_ID
     FROM RESTAURANTS
     WHERE PARKING='NO');
     

-- 12.Find top 3 Highly rated cuisines among all restaurants
SELECT RC.CUISINE, AVG(R.OVERALL_RATING) AS AVG_RATING
FROM RATINGS R
JOIN RESTAURANT_CUISINE RC ON R.RESTAURANT_ID = RC.RESTAURANT_ID
GROUP BY RC.CUISINE
ORDER BY AVG_RATING DESC
LIMIT 3;


-- WHERE CLAUSE AND ORDER OF EXECUTION
-- 1.List Consumer_IDs and the count of restaurants they've rated, but only for consumers who are 'Students'. Show only students who have rated more than 2 restaurants.
SELECT C.CONSUMER_ID, COUNT(RA.RESTAURANT_ID) AS RATED_COUNT
FROM CONSUMERS C
JOIN RATINGS RA 
ON C.CONSUMER_ID = RA.CONSUMER_ID
WHERE C.OCCUPATION = 'STUDENT'
GROUP BY C.CONSUMER_ID
HAVING RATED_COUNT > 2;

-- 2.We want to categorize consumers by an 'Engagement_Score' which is their Age divided by 10 (integer division). List the Consumer_ID, Age, and this calculated Engagement_Score, but only for consumers whose Engagement_Score would be exactly 2 and who use 'Public' transportation.
SELECT CONSUMER_ID,AGE,FLOOR(AGE/10) AS ENGAGEMENT_SCORE
FROM CONSUMERS
WHERE FLOOR(AGE/10) = 2 AND TRANSPORTATION_METHOD = 'PUBLIC';


-- 3.For each restaurant, calculate its average Overall_Rating. Then, list the restaurant Name, City, and its calculated average Overall_Rating, but only for restaurants located in 'Cuernavaca' AND whose calculated average Overall_Rating is greater than 1.0.
SELECT RES.NAME AS RESTAURANT_NAME ,RES.CITY,AVG(RA.OVERALL_RATING) AS AVG_OVERALL_RATING
FROM RESTAURANTS RES
INNER JOIN RATINGS RA 
ON RES.RESTAURANT_ID = RA.RESTAURANT_ID
WHERE RES.CITY = 'CUERNAVACA'
GROUP BY RES.RESTAURANT_ID
HAVING AVG(RA.OVERALL_RATING) > 1.0;


-- 4.Find consumers (Consumer_ID, Age) who are 'Married' and whose Food_Rating for any restaurant is equal to their Service_Rating for that same restaurant, but only consider ratings where the Overall_Rating was 2.
SELECT DISTINCT C.CONSUMER_ID, C.AGE
FROM CONSUMERS C
INNER JOIN RATINGS RA
ON C.CONSUMER_ID = RA.CONSUMER_ID
WHERE C.MARITAL_STATUS = 'MARRIED' AND RA.FOOD_RATING = RA.SERVICE_RATING AND RA.OVERALL_RATING = 2 ;


-- 5.List Consumer_ID, Age, and the Name of any restaurant they rated, but only for consumers who are 'Employed' and have given a Food_Rating of 0 to at least one restaurant located in 'Ciudad Victoria'.
SELECT DISTINCT C.CONSUMER_ID, C.AGE, RES.NAME AS RESTAURANT_NAME
FROM CONSUMERS C
INNER JOIN RATINGS RA 
ON C.CONSUMER_ID = RA.CONSUMER_ID
INNER JOIN RESTAURANTS RES
ON RA.RESTAURANT_ID = RES.RESTAURANT_ID
WHERE C.OCCUPATION = 'EMPLOYED' AND RA.FOOD_RATING = 0 AND RES.CITY = 'CIUDAD VICTORIA';

-- 6.Top 5 most preferred cuisines
SELECT PREFERRED_CUISINE, COUNT(DISTINCT CONSUMER_ID) AS NUM_CONSUMERS
FROM CONSUMER_PREFERENCES
GROUP BY PREFERRED_CUISINE
ORDER BY NUM_CONSUMERS DESC
LIMIT 5;


-- Advanced SQL Concepts: Derived Tables, CTEs, Window Functions, Views, Stored Procedures
-- 1.Using a CTE, find all consumers who live in 'San Luis Potosi'. Then, list their Consumer_ID, Age, and the Name of any Mexican restaurant they have rated with an Overall_Rating of 2.
WITH CTE AS (
    SELECT C.CONSUMER_ID, C.AGE, R.NAME AS RESTAURANT_NAME
    FROM CONSUMERS C
    JOIN RATINGS RAT ON C.CONSUMER_ID = RAT.CONSUMER_ID
    JOIN RESTAURANTS R ON RAT.RESTAURANT_ID = R.RESTAURANT_ID
    WHERE C.CITY = 'SAN LUIS POTOSI' AND R.COUNTRY = 'MEXICO' AND RAT.OVERALL_RATING = 2
)
SELECT * FROM CTE;


-- 2.For each Occupation, find the average age of consumers. Only consider consumers who have made at least one rating. (Use a derived table to get consumers who have rated).
SELECT OCCUPATION, AVG(AGE) AS AVG_AGE
FROM (
    SELECT DISTINCT C.CONSUMER_ID, C.OCCUPATION, C.AGE
    FROM CONSUMERS C
    JOIN RATINGS RT 
	ON C.CONSUMER_ID = RT.CONSUMER_ID
) AS RC
GROUP BY OCCUPATION;


-- 3.Using a CTE to get all ratings for restaurants in 'Cuernavaca', rank these ratings within each restaurant based on Overall_Rating (highest first). Display Restaurant_ID, Consumer_ID, Overall_Rating, and the RatingRank.
WITH CTE AS (
SELECT RATINGS.RESTAURANT_ID, RATINGS.CONSUMER_ID, RATINGS.OVERALL_RATING,
RANK() OVER (PARTITION BY RATINGS.RESTAURANT_ID ORDER BY RATINGS.OVERALL_RATING DESC) AS RATINGRANK
FROM RATINGS
JOIN RESTAURANTS R 
ON RATINGS.RESTAURANT_ID = R.RESTAURANT_ID
WHERE R.CITY = 'CUERNAVACA'
)
SELECT * FROM CTE;


-- 4.For each rating, show the Consumer_ID, Restaurant_ID, Overall_Rating, and also display the average Overall_Rating given by that specific consumer across all their ratings.
WITH AVERAGE_TABLE AS(
SELECT  CONSUMER_ID,AVG(OVERALL_RATING) AS AVG_RATING
FROM RATINGS
GROUP BY CONSUMER_ID
)
SELECT RT.CONSUMER_ID,RT.RESTAURANT_ID,RT.OVERALL_RATING,
AVERAGE_TABLE.AVG_RATING AS AVG_RATING_BY_CONSUMER
FROM RATINGS RT
JOIN AVERAGE_TABLE
ON RT.CONSUMER_ID = AVERAGE_TABLE.CONSUMER_ID;


-- 5.Using a CTE, identify students who have a 'Low' budget. Then, for each of these students, list their top 3 most preferred cuisines based on the order they appear in the Consumer_Preferences table (assuming no explicit preference order, use Consumer_ID, Preferred_Cuisine to define order for ROW_NUMBER).
WITH CUISINE AS (
SELECT C.CONSUMER_ID,CP.PREFERRED_CUISINE,
ROW_NUMBER() OVER (PARTITION BY C.CONSUMER_ID ORDER BY CP.PREFERRED_CUISINE) AS R
FROM CONSUMERS C
JOIN CONSUMER_PREFERENCES CP
ON C.CONSUMER_ID = CP.CONSUMER_ID
WHERE C.OCCUPATION = 'STUDENT' AND C.BUDGET = 'LOW'
)
SELECT CONSUMER_ID, PREFERRED_CUISINE FROM CUISINE
WHERE R <= 3;


-- 6.Consider all ratings made by 'Consumer_ID' = 'U1008'. For each rating, show the Restaurant_ID, Overall_Rating, and the Overall_Rating of the next restaurant they rated (if any), ordered by Restaurant_ID (as a proxy for time if rating time isn't available). Use a derived table to filter for the consumer's ratings first.
SELECT inno.RESTAURANT_ID,inno.OVERALL_RATING,
LEAD(inno.OVERALL_RATING) OVER (ORDER BY inno.RESTAURANT_ID) AS NEXTRATED
FROM (
SELECT RESTAURANT_ID, OVERALL_RATING
FROM RATINGS
WHERE CONSUMER_ID = 'U1008'
) AS inno
ORDER BY inno.RESTAURANT_ID;


-- 7.Create a VIEW named HighlyRatedMexicanRestaurants that shows the Restaurant_ID, Name, and City of all Mexican restaurants that have an average Overall_Rating greater than 1.5.
CREATE VIEW HIGHLYRATEDMEXICANRESTAURANTS AS
SELECT R.RESTAURANT_ID,R.NAME,R.CITY
FROM RESTAURANTS R
JOIN RATINGS RT 
ON R.RESTAURANT_ID = RT.RESTAURANT_ID
WHERE R.COUNTRY = 'MEXICO'
GROUP BY R.RESTAURANT_ID, R.NAME, R.CITY
HAVING AVG(RT.OVERALL_RATING) > 1.5;

SELECT * FROM HIGHLYRATEDMEXICANRESTAURANTS;


-- 8.First, ensure the HighlyRatedMexicanRestaurants view from Q7 exists. Then, using a CTE to find consumers who prefer 'Mexican' cuisine, list those consumers (Consumer_ID) who have not rated any restaurant listed in the HighlyRatedMexicanRestaurants view.
WITH MEX_CONSUMERS AS (
SELECT DISTINCT CP.CONSUMER_ID
FROM CONSUMER_PREFERENCES CP
WHERE CP.PREFERRED_CUISINE = 'MEXICAN'
)
SELECT M.CONSUMER_ID
FROM MEX_CONSUMERS M
WHERE M.CONSUMER_ID NOT IN (
SELECT DISTINCT RT.CONSUMER_ID
FROM RATINGS RT
JOIN HIGHLYRATEDMEXICANRESTAURANTS T
ON RT.RESTAURANT_ID = T.RESTAURANT_ID
);


-- 9.Create a stored procedure GetRestaurantRatingsAboveThreshold that accepts a Restaurant_ID and a minimum Overall_Rating as input. It should return the Consumer_ID, Overall_Rating, Food_Rating, and Service_Rating for that restaurant where the Overall_Rating meets or exceeds the threshold.
DELIMITER $$
CREATE PROCEDURE GetRestaurantRatingsAboveThreshold(IN REST_ID INT,IN MIN_RATING INT)
BEGIN
SELECT CONSUMER_ID,OVERALL_RATING,FOOD_RATING,SERVICE_RATING
FROM RATINGS
WHERE RESTAURANT_ID = REST_ID
AND OVERALL_RATING >= MIN_RATING;
SELECT CONCAT('SHOWING RATINGS FOR RESTAURANT ', REST_ID,
				' WITH THRESHOLD >= ', MIN_RATING) AS MESSAGE;
END $$
DELIMITER ;


-- 10.Identify the top 2 highest-rated (by Overall_Rating) restaurants for each cuisine type. If there are ties in rating, include all tied restaurants. Display Cuisine, Restaurant_Name, City, and Overall_Rating.
WITH TOP_RESTAURANTS AS (
SELECT RC.CUISINE,R.NAME AS RESTAURANT_NAME,R.CITY,RT.OVERALL_RATING,
ROW_NUMBER() OVER (PARTITION BY RC.CUISINE ORDER BY RT.OVERALL_RATING DESC) AS RN
FROM RESTAURANT_CUISINE RC
JOIN RESTAURANTS R 
ON RC.RESTAURANT_ID = R.RESTAURANT_ID
JOIN RATINGS RT 
ON R.RESTAURANT_ID = RT.RESTAURANT_ID
)
SELECT CUISINE, RESTAURANT_NAME, CITY, OVERALL_RATING
FROM TOP_RESTAURANTS
WHERE RN <= 2;


-- 11.First, create a VIEW named ConsumerAverageRatings that lists Consumer_ID and their average Overall_Rating. Then, using this view and a CTE, find the top 5 consumers by their average overall rating. For these top 5 consumers, list their Consumer_ID, their average rating, and the number of 'Mexican' restaurants they have rated.
-- create a view
CREATE VIEW ConsumerAverageRatings AS
SELECT CONSUMER_ID,AVG(OVERALL_RATING) AS AVG_OVERALL_RATING
FROM RATINGS
GROUP BY CONSUMER_ID;

-- cte 
WITH Top5Consumers AS (
SELECT CONSUMER_ID, AVG_OVERALL_RATING
FROM ConsumerAverageRatings -- view
ORDER BY AVG_OVERALL_RATING DESC
LIMIT 5
)

-- view +cte
SELECT T.CONSUMER_ID,T.AVG_OVERALL_RATING,COUNT(DISTINCT RT.RESTAURANT_ID) AS MEXICAN_RESTAURANTS_RATED
FROM Top5Consumers T
JOIN RATINGS RT 
ON T.CONSUMER_ID = RT.CONSUMER_ID
JOIN RESTAURANTS R 
ON RT.RESTAURANT_ID = R.RESTAURANT_ID
WHERE R.COUNTRY = 'MEXICO'
GROUP BY T.CONSUMER_ID, T.AVG_OVERALL_RATING
ORDER BY T.AVG_OVERALL_RATING DESC;


-- 12.Create a stored procedure named GetConsumerSegmentAndRestaurantPerformance that accepts a Consumer_ID as input.

-- The procedure should:
-- 1.Determine the consumer's "Spending Segment" based on their Budget:
-- 'Low' -> 'Budget Conscious'
-- 'Medium' -> 'Moderate Spender'
-- 'High' -> 'Premium Spender'
-- NULL or other -> 'Unknown Budget'


--  2.For all restaurants rated by this consumer:
-- List the Restaurant_Name.
-- The Overall_Rating given by this consumer.
-- The average Overall_Rating this restaurant has received from all consumers (not just the input consumer).
-- A "Performance_Flag" indicating if the input consumer's rating for that restaurant is 'Above Average', 'At Average', or 'Below Average' compared to the restaurant's overall average rating.
-- Rank these restaurants for the input consumer based on the Overall_Rating they gave (highest rating = rank 1).
DELIMITER $$

CREATE PROCEDURE GetConsumerSegmentAndRestaurantPerformance(IN p_Consumer_ID VARCHAR(20))
BEGIN
SELECT C.CONSUMER_ID,
CASE 
WHEN C.BUDGET = 'LOW' THEN 'Budget Conscious'
WHEN C.BUDGET = 'MEDIUM' THEN 'Moderate Spender'
WHEN C.BUDGET = 'HIGH' THEN 'Premium Spender'
ELSE 'Unknown Budget'
END AS Spending_Segment
FROM CONSUMERS C
WHERE C.CONSUMER_ID = p_Consumer_ID;
 
    
SELECT R.NAME AS Restaurant_Name,RT.OVERALL_RATING AS Consumer_Rating,AVG(RT2.OVERALL_RATING) AS Avg_Restaurant_Rating,
CASE
WHEN RT.OVERALL_RATING > AVG(RT2.OVERALL_RATING) THEN 'Above Average'
WHEN RT.OVERALL_RATING = AVG(RT2.OVERALL_RATING) THEN 'At Average'
ELSE 'Below Average'
END AS Performance_Flag,RANK() OVER (PARTITION BY RT.CONSUMER_ID ORDER BY RT.OVERALL_RATING DESC) AS Consumer_Rank
FROM RATINGS RT
JOIN RESTAURANTS R 
ON RT.RESTAURANT_ID = R.RESTAURANT_ID
JOIN RATINGS RT2 
ON R.RESTAURANT_ID = RT2.RESTAURANT_ID
WHERE RT.CONSUMER_ID = p_Consumer_ID
GROUP BY R.NAME, RT.OVERALL_RATING, RT.CONSUMER_ID;
END $$

DELIMITER ;

CALL GetConsumerSegmentAndRestaurantPerformance('U1008'); 

