# SchemaCrawler Snowflake Plugin - Missing Metadata Analysis

## Current Implementation Status

### ✅ Currently Implemented (2/11 metadata queries)
1. **ROUTINES.sql** - Functions and Procedures metadata
2. **VIEWS.sql** - View definitions

### ❌ Missing Metadata Queries (9 essential queries)

Based on comparison with SAP HANA implementation (which has 11 SQL files) and Snowflake's INFORMATION_SCHEMA capabilities, the following metadata extraction scripts are missing:

---

## 1. **SEQUENCES.sql** - CRITICAL
**Purpose:** Extract sequence metadata (auto-increment, identity sequences)

**Snowflake Support:** ✅ INFORMATION_SCHEMA.SEQUENCES

**Why Important:**
- Snowflake supports sequences for auto-incrementing values
- Essential for understanding data generation patterns
- Required for schema migration and DDL generation

**Recommended Query:**
```sql
SELECT
  SEQUENCE_CATALOG,
  SEQUENCE_SCHEMA,
  SEQUENCE_NAME,
  CAST(INCREMENT AS VARCHAR) AS INCREMENT,
  CAST(NEXT_VALUE AS VARCHAR) AS START_VALUE,
  NULL AS MINIMUM_VALUE,
  NULL AS MAXIMUM_VALUE,
  CASE WHEN CYCLE_OPTION = 'YES' THEN 'Y' ELSE 'N' END AS CYCLE_OPTION,
  NULL AS ORDER_FLAG,
  NULL AS CACHE_SIZE,
  NULL AS LAST_NUMBER,
  CREATED AS CREATE_TIME,
  LAST_ALTERED
FROM INFORMATION_SCHEMA.SEQUENCES
ORDER BY SEQUENCE_SCHEMA, SEQUENCE_NAME
```

---

## 2. **TABLE_CONSTRAINTS.sql** - CRITICAL
**Purpose:** Extract primary keys, unique constraints, foreign keys, and check constraints

**Snowflake Support:** ✅ INFORMATION_SCHEMA.TABLE_CONSTRAINTS

**Why Important:**
- Fundamental for understanding table relationships
- Required for ER diagrams
- Essential for data integrity analysis

**Recommended Query:**
```sql
SELECT
  CONSTRAINT_CATALOG,
  CONSTRAINT_SCHEMA,
  CONSTRAINT_NAME,
  TABLE_CATALOG,
  TABLE_SCHEMA,
  TABLE_NAME,
  CONSTRAINT_TYPE,
  IS_DEFERRABLE,
  INITIALLY_DEFERRED,
  ENFORCED,
  CREATED,
  LAST_ALTERED,
  COMMENT
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
ORDER BY CONSTRAINT_SCHEMA, CONSTRAINT_NAME
```

---

## 3. **CHECK_CONSTRAINTS.sql** - HIGH PRIORITY
**Purpose:** Extract check constraint definitions and expressions

**Snowflake Support:** ✅ Can be filtered from TABLE_CONSTRAINTS or use custom query

**Why Important:**
- Documents business rules at database level
- Important for data validation logic
- Required for complete constraint documentation

**Recommended Query:**
```sql
SELECT
  CONSTRAINT_CATALOG,
  CONSTRAINT_SCHEMA,
  CONSTRAINT_NAME,
  TABLE_CATALOG,
  TABLE_SCHEMA,
  TABLE_NAME,
  CHECK_CLAUSE,
  CREATED,
  LAST_ALTERED
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE CONSTRAINT_TYPE = 'CHECK'
ORDER BY CONSTRAINT_SCHEMA, CONSTRAINT_NAME
```

---

## 4. **CONSTRAINT_COLUMN_USAGE.sql** - HIGH PRIORITY
**Purpose:** Map which columns are involved in which constraints

**Snowflake Support:** ✅ INFORMATION_SCHEMA.CONSTRAINT_COLUMN_USAGE

**Why Important:**
- Links constraints to specific columns
- Essential for foreign key relationships
- Required for complete schema understanding

**Recommended Query:**
```sql
SELECT
  CONSTRAINT_CATALOG,
  CONSTRAINT_SCHEMA,
  CONSTRAINT_NAME,
  TABLE_CATALOG,
  TABLE_SCHEMA,
  TABLE_NAME,
  COLUMN_NAME,
  ORDINAL_POSITION
FROM INFORMATION_SCHEMA.CONSTRAINT_COLUMN_USAGE
ORDER BY CONSTRAINT_SCHEMA, CONSTRAINT_NAME, ORDINAL_POSITION
```

---

## 5. **TRIGGERS.sql** - MEDIUM PRIORITY
**Purpose:** Extract trigger definitions and metadata

**Snowflake Support:** ⚠️ **Limited** - Snowflake has limited trigger support (table streams and tasks)

**Why Important:**
- Documents automated database behaviors
- Important for understanding side effects
- Required for complete schema documentation

**Note:** Snowflake doesn't have traditional triggers like other databases. Consider documenting:
- **STREAMS** (change data capture)
- **TASKS** (scheduled operations)

**Alternative Query for Streams:**
```sql
SELECT
  TABLE_CATALOG AS STREAM_CATALOG,
  TABLE_SCHEMA AS STREAM_SCHEMA,
  TABLE_NAME AS STREAM_NAME,
  SOURCE_TYPE,
  BASE_OBJECT_DATABASE,
  BASE_OBJECT_SCHEMA,
  BASE_OBJECT_NAME,
  COMMENT,
  CREATED,
  LAST_ALTERED
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'STREAM'
ORDER BY TABLE_SCHEMA, TABLE_NAME
```

---

## 6. **SCHEMATA.sql** - MEDIUM PRIORITY
**Purpose:** Extract database schema metadata

**Snowflake Support:** ✅ INFORMATION_SCHEMA.SCHEMATA

**Why Important:**
- Lists all available schemas
- Documents schema-level properties
- Required for schema filtering and navigation

**Recommended Query:**
```sql
SELECT
  CATALOG_NAME,
  SCHEMA_NAME,
  SCHEMA_OWNER,
  IS_TRANSIENT,
  RETENTION_TIME,
  CREATED,
  LAST_ALTERED,
  COMMENT
FROM INFORMATION_SCHEMA.SCHEMATA
ORDER BY CATALOG_NAME, SCHEMA_NAME
```

---

## 7. **DATABASE_USERS.sql** - LOW PRIORITY
**Purpose:** Extract user/role information

**Snowflake Support:** ⚠️ **Partial** - Available via SHOW USERS (requires admin privileges)

**Why Important:**
- Documents access control
- Useful for security audits
- May require special permissions

**Note:** May not be accessible in all Snowflake environments due to permission requirements.

---

## 8. **EXT_SYNONYMS.sql** - LOW PRIORITY
**Purpose:** Extract synonym metadata

**Snowflake Support:** ❌ **Not Supported** - Snowflake doesn't have synonyms

**Action:** Skip - Not applicable to Snowflake

---

## 9. **SERVER_INFORMATION.sql** - LOW PRIORITY
**Purpose:** Extract database server metadata and version info

**Snowflake Support:** ⚠️ **Custom** - Use CURRENT_VERSION(), CURRENT_ACCOUNT(), etc.

**Why Important:**
- Documents environment information
- Useful for troubleshooting
- Version-specific feature detection

**Recommended Query:**
```sql
SELECT 
  'SNOWFLAKE_VERSION' AS NAME,
  CURRENT_VERSION() AS VALUE,
  'Snowflake database version' AS DESCRIPTION
UNION ALL
SELECT 
  'CURRENT_ACCOUNT' AS NAME,
  CURRENT_ACCOUNT() AS VALUE,
  'Snowflake account identifier' AS DESCRIPTION
UNION ALL
SELECT 
  'CURRENT_REGION' AS NAME,
  CURRENT_REGION() AS VALUE,
  'Snowflake region' AS DESCRIPTION
UNION ALL
SELECT 
  'CURRENT_DATABASE' AS NAME,
  CURRENT_DATABASE() AS VALUE,
  'Current database name' AS DESCRIPTION
```

---

## 10. **ADDITIONAL_TABLE_ATTRIBUTES.sql** - MEDIUM PRIORITY
**Purpose:** Extract additional table-level metadata beyond standard INFORMATION_SCHEMA

**Snowflake Support:** ✅ INFORMATION_SCHEMA.TABLES has many additional columns

**Why Important:**
- Snowflake-specific table properties (CLUSTERING, TRANSIENT, etc.)
- Storage and performance metadata
- Table type information (BASE TABLE, VIEW, MATERIALIZED VIEW, etc.)

**Recommended Query:**
```sql
SELECT
  TABLE_CATALOG,
  TABLE_SCHEMA,
  TABLE_NAME,
  TABLE_TYPE,
  IS_TRANSIENT,
  CLUSTERING_KEY,
  ROW_COUNT,
  BYTES,
  RETENTION_TIME,
  CREATED,
  LAST_ALTERED,
  AUTO_CLUSTERING_ON,
  COMMENT
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE IN ('BASE TABLE', 'TEMPORARY TABLE')
ORDER BY TABLE_SCHEMA, TABLE_NAME
```

---

## 11. **REFERENTIAL_CONSTRAINTS.sql** - CRITICAL
**Purpose:** Extract foreign key relationships

**Snowflake Support:** ✅ INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS

**Why Important:**
- **MOST CRITICAL MISSING PIECE**
- Documents table relationships
- Required for ER diagrams
- Essential for understanding data model

**Recommended Query:**
```sql
SELECT
  CONSTRAINT_CATALOG,
  CONSTRAINT_SCHEMA,
  CONSTRAINT_NAME,
  UNIQUE_CONSTRAINT_CATALOG,
  UNIQUE_CONSTRAINT_SCHEMA,
  UNIQUE_CONSTRAINT_NAME,
  MATCH_OPTION,
  UPDATE_RULE,
  DELETE_RULE,
  CREATED,
  LAST_ALTERED,
  COMMENT
FROM INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS
ORDER BY CONSTRAINT_SCHEMA, CONSTRAINT_NAME
```

---

## Additional Snowflake-Specific Features to Consider

### 12. **FILE_FORMATS.sql** - Snowflake Specific
```sql
SELECT
  FILE_FORMAT_CATALOG,
  FILE_FORMAT_SCHEMA,
  FILE_FORMAT_NAME,
  FILE_FORMAT_TYPE,
  FILE_FORMAT_OWNER,
  CREATED,
  LAST_ALTERED,
  COMMENT
FROM INFORMATION_SCHEMA.FILE_FORMATS
ORDER BY FILE_FORMAT_SCHEMA, FILE_FORMAT_NAME
```

### 13. **STAGES.sql** - Snowflake Specific
```sql
SELECT
  STAGE_CATALOG,
  STAGE_SCHEMA,
  STAGE_NAME,
  STAGE_URL,
  STAGE_REGION,
  STAGE_TYPE,
  STAGE_OWNER,
  COMMENT,
  CREATED,
  LAST_ALTERED
FROM INFORMATION_SCHEMA.STAGES
ORDER BY STAGE_SCHEMA, STAGE_NAME
```

### 14. **PIPES.sql** - Snowflake Specific
```sql
SELECT
  PIPE_CATALOG,
  PIPE_SCHEMA,
  PIPE_NAME,
  PIPE_OWNER,
  DEFINITION,
  CREATED,
  LAST_ALTERED,
  COMMENT
FROM INFORMATION_SCHEMA.PIPES
ORDER BY PIPE_SCHEMA, PIPE_NAME
```

### 15. **EXTERNAL_TABLES.sql** - Snowflake Specific
```sql
SELECT
  TABLE_CATALOG,
  TABLE_SCHEMA,
  TABLE_NAME,
  TABLE_OWNER,
  LOCATION,
  FILE_FORMAT_NAME,
  COMMENT,
  CREATED,
  LAST_ALTERED
FROM INFORMATION_SCHEMA.EXTERNAL_TABLES
ORDER BY TABLE_SCHEMA, TABLE_NAME
```

---

## Priority Implementation Order

### Phase 1 - CRITICAL (Must Have)
1. ✅ **REFERENTIAL_CONSTRAINTS.sql** - Foreign keys
2. ✅ **TABLE_CONSTRAINTS.sql** - All constraint types
3. ✅ **CONSTRAINT_COLUMN_USAGE.sql** - Constraint-column mapping
4. ✅ **SEQUENCES.sql** - Sequence metadata

### Phase 2 - HIGH PRIORITY (Should Have)
5. ✅ **CHECK_CONSTRAINTS.sql** - Check constraint details
6. ✅ **SCHEMATA.sql** - Schema metadata
7. ✅ **ADDITIONAL_TABLE_ATTRIBUTES.sql** - Snowflake-specific table properties

### Phase 3 - MEDIUM PRIORITY (Nice to Have)
8. ✅ **SERVER_INFORMATION.sql** - Version and environment info
9. ⚠️ **TRIGGERS.sql** - Streams and Tasks (Snowflake alternative)
10. ✅ **FILE_FORMATS.sql** - Snowflake specific
11. ✅ **STAGES.sql** - Snowflake specific

### Phase 4 - LOW PRIORITY (Optional)
12. ⚠️ **DATABASE_USERS.sql** - User metadata (permission-dependent)
13. ✅ **PIPES.sql** - Snowflake specific
14. ✅ **EXTERNAL_TABLES.sql** - Snowflake specific

---

## Test Updates Required

### BundledDistributionTest.java
**Current:** Expects 2 information schema views
```java
is(2)
```

**After adding all Phase 1-2:** Should expect 11+ views
```java
is(11)  // or higher depending on final count
```

### TestSnowflakeDistribution.java
**Current Issue:** Identifier quote string test failing
- Expected: `"`
- Actual: empty string

**Root Cause:** The `SnowflakeDatabaseConnector` correctly sets:
```java
schemaRetrievalOptionsBuilder.withIdentifierQuoteString("\"")
```

This test should be passing. Check if there's a caching or initialization issue.

---

## Summary

**Currently Implemented:** 2 queries (ROUTINES, VIEWS)
**Missing Essential Queries:** 11 queries
**Total Recommended:** 15+ queries (including Snowflake-specific features)

**Completion Rate:** ~13% (2/15)

**Next Steps:**
1. Implement Phase 1 (CRITICAL) queries first
2. Update `BundledDistributionTest` expected count
3. Debug `TestSnowflakeDistribution` identifier quote test
4. Implement Phase 2 and 3 as needed
5. Consider Snowflake-specific features for enhanced functionality

---

## References
- [Snowflake INFORMATION_SCHEMA Documentation](https://docs.snowflake.com/en/sql-reference/info-schema)
- [SchemaCrawler Database Plugins](https://www.schemacrawler.com/database-plugins.html)

