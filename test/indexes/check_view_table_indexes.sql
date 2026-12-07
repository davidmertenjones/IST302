-- Should return no rows: no view has an index any more
SELECT OBJECT_NAME(i.object_id) AS VIEW_NAME, i.name AS INDEX_NAME
FROM sys.indexes AS i
JOIN sys.views   AS v ON v.object_id = i.object_id;

-- Every index on the tables. Before testing, this should show only the
-- primary key (clustered) indexes, plus UQ_CHANNEL_DESC if you kept it.
SELECT
    OBJECT_NAME(i.object_id) AS TABLE_NAME,
    i.name                   AS INDEX_NAME,
    i.type_desc              AS INDEX_TYPE,
    i.is_primary_key         AS IS_PK
FROM sys.indexes AS i
JOIN sys.tables  AS t ON t.object_id = i.object_id
WHERE i.type > 0             -- skip heaps
ORDER BY TABLE_NAME, INDEX_NAME;
