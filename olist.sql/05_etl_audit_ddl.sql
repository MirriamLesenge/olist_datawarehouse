-- 1 etl.batch_log

IF NOT EXISTS

(
    
SELECT *   
FROM sys.tables   
WHERE name = 'batch_log'  
AND schema_id = SCHEMA_ID('etl')

)

BEGIN   
CREATE TABLE etl.batch_log
   
 (
       
batch_id INT IDENTITY(1,1),       
start_ts DATETIME2,       
end_ts DATETIME2        
status VARCHAR(20)   
);
END;


-- 2 etl.load_log

IF NOT EXISTS

(
    
SELECT *    
FROM sys.tables   
 WHERE name = 'load_log'  
AND schema_id = SCHEMA_ID('etl')

)

BEGIN    
CREATE TABLE etl.load_log
    
(       
load_log_id INT IDENTITY(1,1),        
batch_id INT,       
table_name VARCHAR(100),       
rows_loaded INT,        
load_ts DATETIME2 DEFAULT SYSDATETIME()
   
 );

END;


--3 etl.error_rows

IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 'error_rows'
      AND schema_id = SCHEMA_ID('etl')
)
BEGIN

    CREATE TABLE etl.error_rows
    (
        error_row_id INT IDENTITY(1,1) NOT NULL,
        batch_id INT,
        table_name NVARCHAR(100),
        error_code NVARCHAR(100),
        error_column NVARCHAR(100),
        raw_row NVARCHAR(MAX),
        error_ts DATETIME2 DEFAULT SYSDATETIME()
    );

END;
