USE company_db;
SELECT * FROM student_performance;

#DATA CLEANING
#check for NULL values
SELECT 
  SUM(student_id IS NULL) AS student_id_nulls,
  SUM(age IS NULL) AS age_nulls,
  SUM(gender IS NULL) AS gender_nulls,
  SUM(school_type IS NULL) AS school_type_nulls,
  SUM(parent_education IS NULL) AS parent_education_nulls,
  SUM(study_hours IS NULL) AS study_hours_nulls,
  SUM(attendance_percentage IS NULL) AS attendance_percentage_nulls,
  SUM(internet_access IS NULL) AS internet_access_nulls,
  SUM(travel_time IS NULL) AS travel_time_nulls,
  SUM(extra_activities IS NULL) AS extra_activities_nulls,
  SUM(study_method IS NULL) AS study_method_nulls,
  SUM(math_score IS NULL) AS math_score_nulls,
  SUM(science_score IS NULL) AS science_score_nulls,
  SUM(english_score IS NULL) AS english_score_nulls,
  SUM(overall_score IS NULL) AS overall_score_nulls,
  SUM(final_grade IS NULL) AS final_grade_nulls
  FROM student_performance;
  
  #checking for empty values
  SELECT 
      SUM(student_id=' ')AS empty_student_id,
      SUM(age=' ')AS empty_age,
      SUM(gender=' ')AS empty_gender,
      SUM(parent_education=' ')AS empty_parent_education
FROM student_performance;

#check duplicate of complete records
SELECT COUNT(*)-COUNT(DISTINCT CONCAT(
       student_id,age,gender,school_type,parent_education,study_hours,
       attendance_percentage,internet_access,travel_time,
       extra_activities,study_method,math_score,science_score,
       english_score,overall_score,final_grade
))AS duplicate_count
FROM student_performance;

#FINDING AND REMOVING DUPLICATES

# Add a temporary unique row identifier
ALTER TABLE student_performance ADD COLUMN row_id INT AUTO_INCREMENT PRIMARY KEY;
#Finding Duplicate Rows with GROUP BY and HAVING
SELECT student_id, age, gender, school_type, parent_education, study_hours, 
       attendance_percentage, internet_access, travel_time, extra_activities, 
       study_method, math_score, science_score, english_score, overall_score, 
       final_grade, COUNT(*) AS occurrences
FROM student_performance
GROUP BY student_id, age, gender, school_type, parent_education, study_hours, 
         attendance_percentage, internet_access, travel_time, extra_activities, 
         study_method, math_score, science_score, english_score, overall_score, 
         final_grade
HAVING COUNT(*) > 1;

SET SQL_safe_updates = 0;
#Removing Duplicate Rows with a Window Function
WITH ranked_students AS (
    SELECT row_id,
           ROW_NUMBER() OVER (
               PARTITION BY student_id, age, gender, school_type, parent_education, 
                            study_hours, attendance_percentage, internet_access, travel_time, 
                            extra_activities, study_method, math_score, science_score, 
                            english_score, overall_score, final_grade
               ORDER BY row_id
           ) AS rn
    FROM student_performance
)
DELETE FROM student_performance
WHERE row_id IN (
    SELECT row_id FROM ranked_students WHERE rn > 1
);

#rechecking duplicate complete records
SELECT COUNT(*)-COUNT(DISTINCT CONCAT(
         student_id, age, gender, school_type, parent_education, 
                            study_hours, attendance_percentage, internet_access, travel_time, 
                            extra_activities, study_method, math_score, science_score, 
                            english_score, overall_score, final_grade
))AS duplicate_count
FROM student_performance;

#Check unique values in categorical columns
SELECT DISTINCT school_type
FROM student_performance;

SELECT DISTINCT parent_education
FROM student_performance;

SELECT DISTINCT internet_access
FROM student_performance;

SELECT DISTINCT extra_activities
FROM student_performance;

SELECT DISTINCT study_method
FROM student_performance;

#Checking and cleaning unnecessary spaces
SELECT gender,
     TRIM(gender)AS cleaned_gender
FROM student_performance
WHERE gender <> TRIM(gender);

SELECT school_type,
     TRIM(school_type)AS cleaned_school_type
FROM student_performance
WHERE school_type <> TRIM(school_type);

SELECT parent_education,
     TRIM(parent_education)AS cleaned_parent_education
FROM student_performance
WHERE parent_education <> TRIM(parent_education);

#Checking data types 
DESCRIBE student_performance;

#DATA ANALYSIS

#1.Total number of students
SELECT COUNT(*) AS total_students
FROM student_performance;

#2.Average age of students
SELECT AVG(age)AS average_age
FROM student_performance;

#3.Gender Distribution
SELECT gender,COUNT(*)AS total_students
FROM student_performance
GROUP BY gender;

#4.School Type Distribution
SELECT school_type,COUNT(*)AS total_students
FROM student_performance
GROUP BY school_type;

#5.Parent Education Distribution
SELECT parent_education,COUNT(*)AS total_students
FROM student_performance
GROUP BY parent_education
ORDER BY total_students DESC;

#6.Average Study Hours by Gender
SELECT gender,AVG(study_hours)AS average_study_hours
FROM student_performance
GROUP BY gender;

#7.Average Scores in Each Subject
SELECT
    AVG(math_score)AS average_math_score,
    AVG(science_score)AS average_science_score,
    AVG(english_score)AS average_english_score
FROM student_performance;

#8.Average Overall Score by Gender
SELECT 
     gender,
     AVG(overall_score)AS average_overall_score
FROM student_performance
GROUP BY gender;

#9.Average Scores by School Type
SELECT 
     school_type,
     AVG(overall_score)AS average_overall_score
FROM student_performance
GROUP BY school_type
ORDER BY average_overall_score DESC;

#10.Average Attendance Percentage by Gender
SELECT 
     gender,
     AVG(attendance_percentage)AS average_attendance
FROM student_performance
GROUP BY gender;

#11.Average Overall Score by Parent Education
SELECT 
     parent_education,
     AVG(overall_score)AS average_overall_score
FROM student_performance
GROUP BY parent_education
ORDER BY average_overall_score DESC;

#12.Average Study Hours by School Type
SELECT
    school_type,
    AVG(study_hours)AS average_study_hours
FROM student_performance
GROUP BY school_type
ORDER BY average_study_hours DESC;

#13.Average Attendance by School Type
SELECT
    school_type,
    AVG(attendance_percentage)AS average_attendance
FROM student_performance
GROUP BY school_type
ORDER BY average_attendance DESC;

#14.Final Grade Distribution
SELECT
    final_grade,
    COUNT(*)AS total_students
FROM student_performance
GROUP BY final_grade
ORDER BY total_students DESC;

#15.Average Attendance by Final Grade
SELECT
    final_grade,
    AVG(attendance_percentage)AS average_attendance
FROM student_performance
GROUP BY final_grade
ORDER BY average_attendance DESC;

#16.Average Overall Score by Study Hours
SELECT
    study_hours,
    AVG(overall_score)AS average_overall_score
FROM student_performance
GROUP BY study_hours
ORDER BY study_hours;

#17.Student Performance by Attendance Level
SELECT
    CASE
        WHEN attendance_percentage >= 90 THEN 'High Attendance'
        WHEN attendance_percentage >= 75 THEN 'Moderate Attendance'
        ELSE 'Low Attendance'
    END AS attendance_level,
    COUNT(*) AS total_students,
    AVG(overall_score) AS average_overall_score
FROM student_performance
GROUP BY attendance_level
ORDER BY average_overall_score DESC;

#18.Student Performance by Study Level
SELECT
    CASE
        WHEN study_hours >= 6 THEN 'High Study Hours'
        WHEN study_hours >= 3 THEN 'Moderate Study Hours'
        ELSE 'Low Study Hours'
    END AS study_level,
    COUNT(*) AS total_students,
    AVG(overall_score) AS average_overall_score
FROM student_performance
GROUP BY study_level
ORDER BY average_overall_score DESC;

#19.Top 5 Students by Overall Score
SELECT * FROM student_performance
ORDER BY overall_score DESC
LIMIT 5;

#20.Bottom 5 Students by Overall Score
SELECT *
 FROM student_performance
ORDER BY overall_score ASC
LIMIT 5;

#21.Student With High Attendance and High Scores
SELECT *
FROM student_performance
WHERE attendance_percentage >= 90
  AND overall_score >= 80
ORDER BY overall_score DESC
LIMIT 5;

#22.compare performance across three subjects
SELECT
    'Mathematics' AS subject,
    ROUND(AVG(math_score), 2) AS average_score
FROM student_performance

UNION ALL

SELECT
    'Science',
    ROUND(AVG(science_score), 2)
FROM student_performance

UNION ALL

SELECT
    'English',
    ROUND(AVG(english_score), 2)
FROM student_performance

ORDER BY average_score DESC;

#23.Identify Students performing below the average
SELECT *
FROM student_performance
WHERE overall_score < (
    SELECT AVG(overall_score)
    FROM student_performance
)
ORDER BY overall_score ASC
LIMIT 5;

#24.Identify students with the biggest score differences between subjects
SELECT
    gender,
    math_score,
    science_score,
    english_score,
    GREATEST(math_score, science_score, english_score)
    - LEAST(math_score, science_score, english_score)
    AS score_difference
FROM student_performance
ORDER BY score_difference DESC
LIMIT 5;


#26.Average overall score by internet access
SELECT
    internet_access,
    COUNT(*) AS total_students,
    ROUND(AVG(overall_score), 2) AS average_overall_score
FROM student_performance
GROUP BY internet_access
ORDER BY average_overall_score DESC;

#27.average overall score by study method 
SELECT
    study_method,
    COUNT(*) AS total_students,
    ROUND(AVG(overall_score), 2) AS average_overall_score
FROM student_performance
GROUP BY study_method
ORDER BY average_overall_score DESC;

#28.average overall score by age group
SELECT
    CASE
        WHEN age < 18 THEN 'Below 18'
        WHEN age BETWEEN 18 AND 20 THEN '18-20'
        ELSE 'Above 20'
    END AS age_group,
    COUNT(*) AS total_students,
    ROUND(AVG(overall_score), 2) AS average_overall_score
FROM student_performance
GROUP BY age_group
ORDER BY average_overall_score DESC;

#29.Final grade distribution by school type
SELECT
    school_type,
    final_grade,
    COUNT(*) AS total_students
FROM student_performance
GROUP BY school_type, final_grade
ORDER BY school_type, total_students DESC;

#30.Overall performance summary
SELECT
    COUNT(*) AS total_students,
    ROUND(AVG(overall_score), 2) AS average_overall_score,
    MAX(overall_score) AS highest_score,
    MIN(overall_score) AS lowest_score
FROM student_performance;





  