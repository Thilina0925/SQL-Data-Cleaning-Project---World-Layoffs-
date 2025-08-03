-- SQL Project - Data Cleaning

-- data source :- https://www.kaggle.com/datasets/swaptr/layoffs-2022

-- 01)

select * 
from layoffs;


-- first thing we want to do is create a staging table. 
-- This is the one we will work in and clean the data. 
-- We want a table with the raw data in case something happens

-- 02)

create table layoffs_staging
like layoffs;


-- 03)

select * 
from layoffs_staging;

-- now when we are data cleaning we usually follow a few steps
-- 1. check for duplicates and remove any
-- 2. standardize data and fix errors
-- 3. Look at null values and see what 
-- 4. remove any columns and rows that are not necessary - few ways

-- 04)
 
insert layoffs_staging
select * 
from layoffs;

-- 1. Remove Duplicates

# First let's check for duplicates

-- 05)

select * , 
row_number() over(
partition by company , location , industry , total_laid_off , percentage_laid_off , `date`, stage , country , funds_raised_millions ) as row_num
from layoffs_staging;


-- 06)

with duplicate_cte as (
select * , 
row_number() over(
partition by company , location , industry , total_laid_off , percentage_laid_off , `date`, stage , country , funds_raised_millions ) as row_num
from layoffs_staging
)
select * 
from duplicate_cte
where row_num > 1;

-- let's just look at Casper to confirm
-- 07)

select * 
from layoffs_staging
where company = 'Casper';


-- 08)

with duplicate_cte as (
select * , 
row_number() over(
partition by company , location , industry , total_laid_off , percentage_laid_off , `date`, stage , country , funds_raised_millions ) as row_num
from layoffs_staging
)
delete  
from duplicate_cte
where row_num > 1;


-- 09)

CREATE TABLE `layoffs_staging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- 10)

select *
from layoffs_staging2;

-- 11)

insert into layoffs_staging2
select * , 
row_number() over(
partition by company , location , industry , total_laid_off , percentage_laid_off , `date`, stage , country , funds_raised_millions ) as row_num
from layoffs_staging;


-- 12)

select *
from layoffs_staging2
where row_num > 1;

-- 13)

delete
from layoffs_staging2
where row_num > 1;


-- Standarizing data

-- 14)
select distinct(trim(company))
from layoffs_staging2;

-- 15)

select  company , (trim(company))
from layoffs_staging2;


-- 16)

update layoffs_staging2
set company = trim(company);


-- I also noticed the Crypto has multiple different variations. 
-- We need to standardize that - let's say all to Crypto

-- 17)

select distinct industry
from layoffs_staging2
order by  industry;

-- 18)
select * 
from layoffs_staging2
where industry like '%Crypto';

-- 19)
update layoffs_staging2
set industry = 'Crypto'
where industry like 'Crypto%';

-- 20)
select distinct location
from layoffs_staging2
order by 1;


-- everything looks good except apparently we have some "United States" and some "United States." 
-- with a period at the end. Let's standardize this.

-- 21)

select distinct country , trim(trailing '.' from country)
from layoffs_staging2
order by 1;

-- 22)
update layoffs_staging2
set country = trim(trailing '.' from country)
where country like 'United States%';

-- 23)

select `date`,
str_to_date(`date` , '%m/%d/%y')
from layoffs_staging2;

-- 24)

-- we can use str to date to update this field

update layoffs_staging2
set `date` = str_to_date(`date` , '%m/%d/%y');

-- now we can convert the data type properly

-- 25)
alter table layoffs_staging2
modify column `date` date;


-- 26)

select * 
from layoffs_staging2;


-- 3. Look at Null Values

-- the null values in total_laid_off, percentage_laid_off, and funds_raised_millions all look normal. I don't think I want to change that
-- I like having them null because it makes it easier for calculations during the EDA phase

-- so there isn't anything I want to change with the null values



-- 4. remove any columns and rows we need to
-- 27)

select * 
from layoffs_staging2
where total_laid_off is null;

-- 28)

select * 
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

-- 29)

select distinct industry 
from layoffs_staging2;

-- 34)

update layoffs_staging2
set industry = null
where industry = ''; 

-- 30)

select *
from layoffs_staging2
where industry is null
or industry = '';


-- 31)
select *
from layoffs_staging2
where company = 'Airbnb';

-- 32)

select t1.industry , t2.industry
from layoffs_staging2 t1
join layoffs_staging2 t2
   on t1.company = t2.company
where (t1.industry is null or t1.industry = '')
and t2.industry is not null;   


-- 33)

update layoffs_staging2 t1
join layoffs_staging2 t2
   on t1.company = t2.company
set t1.industry = t2.industry
where t1.industry is null
and t2.industry is not null;


-- 34)

select *
from layoffs_staging2;

-- Delete Useless data we can't really use

-- 35)
delete
from layoffs_staging2
where total_laid_off is null
and percentage_laid_off is null;

-- 36)

alter table layoffs_staging2
drop column row_num;




  













