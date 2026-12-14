/*Create a separate parent-and-child example appropriate for testing cascading deletion.
Demonstrate:
Rejection of an orphan child record.
Successful deletion using ON DELETE CASCADE.
Explain why cascading deletion could be inappropriate for historical rental records.
*/
/*
    Routine 25: Demonstrate Referential Integrity and Cascading Deletion

    Purpose:
        Demonstrate foreign-key enforcement by rejecting an orphan
        child record and demonstrate automatic child deletion using
        ON DELETE CASCADE.

    Database Context:
        Rentals

    Dependencies:
        None. This example uses separate test tables.

    Important Assumptions:
        - TestProjects is the parent table.
        - TestProjectTasks is the child table.
        - Every task must reference an existing project.
        - Deleting a project automatically deletes its tasks.

    Expected Results:
        1. An orphan child record is rejected.
        2. Deleting a parent successfully deletes its children.
        3. A separate parent and its tasks remain unaffected.

    Cleanup Instructions:
        WARNING: The script drops and recreates the two test tables.
        Existing data in these test tables will be deleted.
        No original rental database tables are modified.

    Execution:
        Execute the entire script in one SSMS query window.
*/

USE Rentals;


------------------------------------------------------------
-- STEP 1: CREATE THE PARENT AND CHILD TABLES
------------------------------------------------------------

-- WARNING: Drop child table before parent table.
DROP TABLE IF EXISTS dbo.TestProjectTasks;
DROP TABLE IF EXISTS dbo.TestProjects;


-- Parent table.
CREATE TABLE dbo.TestProjects
(
    ProjectID INT IDENTITY(1,1) PRIMARY KEY,
    ProjectName VARCHAR(100) NOT NULL
);


-- Child table.
CREATE TABLE dbo.TestProjectTasks
(
    TaskID INT IDENTITY(1,1) PRIMARY KEY,
    ProjectID INT NOT NULL,
    TaskDescription VARCHAR(150) NOT NULL,

    CONSTRAINT FK_TestProjectTasks_TestProjects
        FOREIGN KEY (ProjectID)
        REFERENCES dbo.TestProjects(ProjectID)
        ON DELETE CASCADE
);


------------------------------------------------------------
-- STEP 2: INSERT PARENT RECORDS
------------------------------------------------------------

INSERT INTO dbo.TestProjects (ProjectName)
VALUES
    ('Website Development'),
    ('Database Implementation');


------------------------------------------------------------
-- STEP 3: INSERT VALID CHILD RECORDS
------------------------------------------------------------

INSERT INTO dbo.TestProjectTasks
(
    ProjectID,
    TaskDescription
)
VALUES
    (1, 'Create website layout'),
    (1, 'Develop navigation system'),
    (1, 'Test website functionality'),
    (2, 'Create database tables'),
    (2, 'Configure database relationships');


------------------------------------------------------------
-- STEP 4: DEMONSTRATE REJECTION OF AN ORPHAN CHILD
------------------------------------------------------------

BEGIN TRY

    -- ProjectID 999999 does not exist.
    INSERT INTO dbo.TestProjectTasks
    (
        ProjectID,
        TaskDescription
    )
    VALUES
    (
        999999,
        'This task should be rejected'
    );

    PRINT 'WARNING: The orphan child record was unexpectedly accepted.';

END TRY

BEGIN CATCH

    PRINT 'SUCCESS: The orphan child record was rejected.';
    PRINT ERROR_MESSAGE();

END CATCH;


-- Verify that no orphan record was inserted.
SELECT
    TaskID,
    ProjectID,
    TaskDescription
FROM dbo.TestProjectTasks
WHERE ProjectID = 999999;


------------------------------------------------------------
-- STEP 5: DISPLAY RECORDS BEFORE CASCADING DELETION
------------------------------------------------------------

SELECT
    P.ProjectID,
    P.ProjectName,
    T.TaskID,
    T.TaskDescription
FROM dbo.TestProjects P
LEFT JOIN dbo.TestProjectTasks T
    ON P.ProjectID = T.ProjectID
ORDER BY P.ProjectID, T.TaskID;


------------------------------------------------------------
-- STEP 6: DELETE A PARENT RECORD
------------------------------------------------------------

-- Deleting ProjectID 1 automatically deletes its associated tasks.
DELETE FROM dbo.TestProjects
WHERE ProjectID = 1;


------------------------------------------------------------
-- STEP 7: VERIFY CASCADING DELETION
------------------------------------------------------------

-- ProjectID 1 and its child tasks should no longer exist.

SELECT
    ProjectID,
    ProjectName
FROM dbo.TestProjects
WHERE ProjectID = 1;


SELECT
    TaskID,
    ProjectID,
    TaskDescription
FROM dbo.TestProjectTasks
WHERE ProjectID = 1;


-- ProjectID 2 and its associated tasks should remain.
SELECT
    P.ProjectID,
    P.ProjectName,
    T.TaskID,
    T.TaskDescription
FROM dbo.TestProjects P
LEFT JOIN dbo.TestProjectTasks T
    ON P.ProjectID = T.ProjectID
WHERE P.ProjectID = 2
ORDER BY T.TaskID;


------------------------------------------------------------
-- STEP 8: DISPLAY FINAL RECORD COUNTS
------------------------------------------------------------

SELECT
    (SELECT COUNT(*)
     FROM dbo.TestProjects) AS RemainingProjects,

    (SELECT COUNT(*)
     FROM dbo.TestProjectTasks) AS RemainingTasks;

GO
