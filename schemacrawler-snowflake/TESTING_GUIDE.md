# Quick Test Guide - Snowflake SchemaCrawler Plugin

## Build the Project

```bash
cd C:\Users\Atish.Sisodia\Desktop\SchemaCrawler-Database-Plugins\schemacrawler-snowflake
mvn clean install
```

## Run Unit Tests

```bash
# Run all tests
mvn test

# Run specific test
mvn test -Dtest=BundledDistributionTest
mvn test -Dtest=TestSnowflakeDistribution
mvn test -Dtest=CommandLineHelpTest
```

## Expected Test Results

### BundledDistributionTest
- ✅ testPlugin_snowflake - Verifies plugin is registered
- ✅ testInformationSchema_snowflake - Verifies 15 SQL files are loaded

### TestSnowflakeDistribution
- ✅ testIdentifierQuoteString - Verifies identifier quote is `"`

### CommandLineHelpTest
- ✅ commandLineHelp - Verifies help text is generated correctly

## Manual Testing with Real Snowflake Database

### Prerequisites
1. Snowflake account credentials
2. Snowflake JDBC driver
3. SchemaCrawler CLI or JAR

### Connection String Format
```
jdbc:snowflake://<account>.snowflakecomputing.com:443/?db=<database>&schema=<schema>&warehouse=<warehouse>
```

### Example Usage
```bash
java -jar schemacrawler.jar \
  --server=snowflake \
  --host=myaccount.us-east-1.snowflakecomputing.com \
  --database=MYDB \
  --warehouse=COMPUTE_WH \
  --user=myuser \
  --password=mypassword \
  --info-level=maximum \
  --command=schema
```

## Verify Metadata Extraction

After running SchemaCrawler, verify the output includes:

### Standard Objects
- [ ] Tables with columns
- [ ] Views with definitions
- [ ] Primary keys
- [ ] Foreign keys
- [ ] Unique constraints
- [ ] Check constraints
- [ ] Sequences

### Snowflake-Specific Objects
- [ ] Clustering keys on tables
- [ ] Transient table indicators
- [ ] Retention time settings
- [ ] Stages
- [ ] File formats
- [ ] Pipes
- [ ] External tables
- [ ] Streams

### Server Information
- [ ] Snowflake version
- [ ] Account name
- [ ] Region
- [ ] Current database
- [ ] Current warehouse

## Troubleshooting

### Test Failures

#### CommandLineHelpTest fails
**Issue:** Expected help text doesn't match actual
**Fix:** Copy the actual output from `target/unit_tests_results_output/command_line_help_output/snowflake.help.txt` to `src/test/resources/command_line_help_output/snowflake.help.txt`

#### TestSnowflakeDistribution.testIdentifierQuoteString fails
**Issue:** Identifier quote string is empty instead of `"`
**Debug:** Check if `SnowflakeDatabaseConnector` is properly initializing the schema retrieval options

### Build Errors

#### Class not found: SnowflakeDatabaseConnector
**Fix:** Verify `META-INF/services/schemacrawler.tools.databaseconnector.DatabaseConnector` contains:
```
schemacrawler.server.snowflake.SnowflakeDatabaseConnector
schemacrawler.server.snowflake.SnowflakeOdbcDatabaseConnector
```

#### SQL files not found
**Fix:** Verify all 15 SQL files exist in both:
- `src/main/resources/snowflake.information_schema/`
- `src/main/resources/snowflakeodbc.information_schema/`

## Performance Testing

### Large Database Test
Test with a Snowflake database containing:
- 100+ tables
- 1000+ columns
- Multiple schemas
- Foreign key relationships

### Expected Performance
- Schema extraction: < 30 seconds for 100 tables
- Full metadata extraction: < 2 minutes for complex schemas

## CI/CD Integration

### Maven Build
```bash
mvn clean install -DskipTests=false
```

### Skip Tests (for quick builds)
```bash
mvn clean install -DskipTests=true
```

## Next Steps After Successful Tests

1. ✅ Commit changes to version control
2. ✅ Create pull request
3. ✅ Update documentation
4. ✅ Publish to artifact repository
5. ✅ Announce new Snowflake support

## Support

For issues or questions:
- Review MISSING_METADATA_ANALYSIS.md for implementation details
- Review IMPLEMENTATION_SUMMARY.md for complete overview
- Check SchemaCrawler documentation: https://www.schemacrawler.com/
- Check Snowflake INFORMATION_SCHEMA: https://docs.snowflake.com/en/sql-reference/info-schema

