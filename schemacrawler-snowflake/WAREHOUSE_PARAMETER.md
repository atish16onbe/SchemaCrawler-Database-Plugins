# Snowflake Warehouse Parameter - Implementation Notes

## ✅ What Was Added

Added the `--warehouse` parameter to both Snowflake connectors as an **optional** parameter.

---

## 📋 Changes Made

### 1. SnowflakeDatabaseConnector.java
```java
.addOption("warehouse", String.class, 
    "Warehouse name%n" + "Optional, but recommended for query execution");
```

### 2. SnowflakeOdbcDatabaseConnector.java
```java
.addOption("warehouse", String.class, 
    "Warehouse name%n" + "Optional, but recommended for query execution");
```

### 3. Test Resource Updated
Updated `src/test/resources/command_line_help_output/snowflake.help.txt` to include warehouse in help text.

### 4. Documentation Updated
- ✅ TESTING_GUIDE.md - Added warehouse to example commands
- ✅ IMPLEMENTATION_SUMMARY.md - Added warehouse to connection examples

---

## 🎯 Why Warehouse Parameter is Important

### What is a Snowflake Warehouse?
A **warehouse** in Snowflake is a compute cluster that executes queries. Think of it as the "CPU" for your queries.

### Why It's Required for Queries:
```sql
-- Without a warehouse, this fails:
SELECT * FROM INFORMATION_SCHEMA.TABLES;
-- Error: No active warehouse selected

-- With a warehouse, it works:
USE WAREHOUSE COMPUTE_WH;
SELECT * FROM INFORMATION_SCHEMA.TABLES;
-- Success!
```

### Why We Made It Optional:
1. **Account-level Default**: Some Snowflake accounts have a default warehouse configured
2. **Connection String**: Users can specify warehouse in the JDBC URL
3. **Session Property**: Can be set via connection properties
4. **Flexibility**: Users can choose their preferred method

---

## 💡 How Users Can Specify Warehouse

### Option 1: Command-Line Parameter (Recommended)
```bash
java -jar schemacrawler.jar \
  --server=snowflake \
  --host=myaccount.snowflakecomputing.com \
  --database=MYDB \
  --warehouse=COMPUTE_WH \
  --user=myuser \
  --password=mypassword \
  --command=schema
```

### Option 2: JDBC URL (Alternative)
```bash
jdbc:snowflake://myaccount.snowflakecomputing.com:443/?db=MYDB&warehouse=COMPUTE_WH
```

### Option 3: Connection Properties (Programmatic)
```java
Properties props = new Properties();
props.put("user", "myuser");
props.put("password", "mypassword");
props.put("warehouse", "COMPUTE_WH");
Connection conn = DriverManager.getConnection(url, props);
```

### Option 4: Account Default (If Configured)
If the Snowflake account has a default warehouse, no explicit specification needed.

---

## 🔍 Parameter Details

### Parameter Name: `warehouse`
- **Type:** String
- **Required:** No (optional)
- **Description:** Warehouse name for executing queries
- **Examples:** 
  - `COMPUTE_WH`
  - `ANALYTICS_WH`
  - `LOAD_WH`
  - `DEV_WH`

### Best Practices:
1. **Always specify** for production use (don't rely on defaults)
2. **Use dedicated warehouse** for schema crawling to isolate resource usage
3. **Size appropriately** - X-Small is usually sufficient for metadata extraction
4. **Auto-suspend** - Ensure warehouse auto-suspends to save costs

---

## 📊 Impact on SchemaCrawler Operations

### Metadata Extraction Queries:
All 15 SQL files we created query `INFORMATION_SCHEMA` which **requires an active warehouse**:

```sql
-- REFERENTIAL_CONSTRAINTS.sql
SELECT * FROM INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS;
-- ↑ Needs warehouse to execute

-- TABLE_CONSTRAINTS.sql
SELECT * FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS;
-- ↑ Needs warehouse to execute

-- ... (all 15 SQL files need warehouse)
```

### Without Warehouse:
```
Error: SQL compilation error: No active warehouse selected in the current session.
```

### With Warehouse:
```
✅ Successfully extracted 15 types of metadata
✅ Generated complete schema documentation
✅ Created ER diagrams with relationships
```

---

## 🧪 Testing Notes

### Unit Tests:
- **No impact** - Tests use `connection = null`
- Tests verify parameter is registered in help command
- No actual warehouse connection made

### Integration Tests:
When testing with real Snowflake:
```bash
# Set warehouse environment variable
export SNOWFLAKE_WAREHOUSE=COMPUTE_WH

# Or specify in command
mvn verify -Dsnowflake.warehouse=COMPUTE_WH
```

---

## 📝 Help Text Output

```
** Connect to Snowflake

      --database=<database>
                          Database name
      --host=<host>       Host name (account.region.snowflakecomputing.com)
                          Required
      --port=<port>       Port number
                          Optional, defaults to 443
      --server=<server>   --server=snowflake
                          Loads SchemaCrawler plug-in for Snowflake
      --warehouse=<warehouse>
                          Warehouse name
                          Optional, but recommended for query execution
```

---

## 💰 Cost Considerations

### Warehouse Costs:
Snowflake charges based on:
- **Warehouse size** (X-Small, Small, Medium, etc.)
- **Running time** (per-second billing)

### For SchemaCrawler:
- **Recommendation:** Use X-Small warehouse
- **Duration:** Metadata extraction typically takes < 1 minute
- **Cost:** Minimal (fractions of a credit)

### Example:
```
X-Small warehouse: 1 credit per hour
Metadata extraction: 30 seconds
Cost: ~0.008 credits (negligible)
```

### Cost Optimization:
```bash
# Create dedicated warehouse for schema crawling
CREATE WAREHOUSE SCHEMACRAWLER_WH
  WITH WAREHOUSE_SIZE = 'X-SMALL'
  AUTO_SUSPEND = 60           -- Suspend after 1 minute
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE;

# Use it with SchemaCrawler
--warehouse=SCHEMACRAWLER_WH
```

---

## 🔐 Security Considerations

### Permission Requirements:
User must have `USAGE` privilege on the warehouse:

```sql
-- Grant warehouse usage to user
GRANT USAGE ON WAREHOUSE COMPUTE_WH TO USER schemacrawler_user;

-- Or grant to role
GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE schemacrawler_role;
```

### Minimum Privileges:
```sql
-- For metadata extraction only:
GRANT USAGE ON WAREHOUSE COMPUTE_WH TO ROLE schemacrawler_role;
GRANT USAGE ON DATABASE MYDB TO ROLE schemacrawler_role;
GRANT USAGE ON SCHEMA MYDB.PUBLIC TO ROLE schemacrawler_role;
GRANT SELECT ON ALL TABLES IN SCHEMA MYDB.PUBLIC TO ROLE schemacrawler_role;
```

---

## ✅ Summary

**Change:** Added `--warehouse` parameter to Snowflake connectors

**Status:** Optional parameter (recommended but not required)

**Rationale:** 
- Snowflake requires warehouse for query execution
- Allows users to specify which warehouse to use
- Provides flexibility (can also use URL or properties)

**User Impact:**
- ✅ Better query execution control
- ✅ Resource isolation
- ✅ Cost management
- ✅ Explicit configuration (no hidden defaults)

**Recommendation:**
Always specify `--warehouse` in production environments for predictable behavior and resource management.

---

## 📚 References

- [Snowflake Warehouses Documentation](https://docs.snowflake.com/en/user-guide/warehouses)
- [Snowflake JDBC Driver Properties](https://docs.snowflake.com/en/user-guide/jdbc-configure#connection-parameters)
- [Snowflake Billing](https://docs.snowflake.com/en/user-guide/credits)

