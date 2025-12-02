# How ALL SchemaCrawler Database Plugins Work - Comparison

## 🎯 Universal Pattern Across All Database Plugins

**ALL** SchemaCrawler database plugins follow the **EXACT same architecture** we just implemented for Snowflake:

---

## 📦 Common Pattern: Plugin ≠ Driver

### **Pattern Applied to Every Database:**

```
┌─────────────────────────────────────────────────┐
│  Database Plugin (What Plugin Developers Build) │
│  - DatabaseConnector implementation             │
│  - SQL files for metadata extraction            │
│  - ServiceLoader registration                   │
│  ❌ NO JDBC driver included (usually)           │
└─────────────────────────────────────────────────┘
                     +
┌─────────────────────────────────────────────────┐
│  JDBC Driver (Provided Separately)              │
│  - Actual database communication                │
│  - Provided by database vendor or Apache        │
│  - User adds to classpath at runtime            │
└─────────────────────────────────────────────────┘
                     =
┌─────────────────────────────────────────────────┐
│  Working SchemaCrawler Setup                    │
└─────────────────────────────────────────────────┘
```

---

## 🔍 Comparison of Different Plugins

### **1. Snowflake (What We Built)**

#### pom.xml Dependencies:
```xml
<dependencies>
  <dependency>
    <groupId>us.fatehi</groupId>
    <artifactId>schemacrawler</artifactId>
  </dependency>
  
  <!-- ❌ NO Snowflake JDBC driver in pom.xml -->
  <!-- Users provide: snowflake-jdbc-X.X.X.jar -->
</dependencies>
```

#### Plugin Structure:
- ✅ `SnowflakeDatabaseConnector.java`
- ✅ `snowflake.information_schema/` (15 SQL files)
- ✅ `META-INF/services/...DatabaseConnector`

#### User Provides at Runtime:
```bash
# User must download and add:
snowflake-jdbc-3.14.4.jar
```

---

### **2. SAP HANA Plugin**

#### pom.xml Dependencies:
```xml
<dependencies>
  <dependency>
    <groupId>us.fatehi</groupId>
    <artifactId>schemacrawler</artifactId>
  </dependency>
  
  <!-- ✅ HANA driver IS included in pom.xml (convenience) -->
  <dependency>
    <groupId>com.sap.cloud.db.jdbc</groupId>
    <artifactId>ngdbc</artifactId>
    <version>2.26.12</version>
  </dependency>
</dependencies>
```

#### Plugin Structure:
- ✅ `HANADatabaseConnector.java`
- ✅ `hana.information_schema/` (11 SQL files)
- ✅ `META-INF/services/...DatabaseConnector`

#### User Experience:
```bash
# Driver bundled with plugin JAR
# User only needs: schemacrawler-hana.jar
```

**Why different?** SAP HANA driver is available in Maven Central, so plugin author chose to include it for convenience.

---

### **3. Apache Derby Plugin**

#### pom.xml Dependencies:
```xml
<dependencies>
  <dependency>
    <groupId>us.fatehi</groupId>
    <artifactId>schemacrawler</artifactId>
  </dependency>
  
  <!-- ✅ Derby driver IS included -->
  <dependency>
    <groupId>org.apache.derby</groupId>
    <artifactId>derbyclient</artifactId>
    <version>10.17.1.0</version>
  </dependency>
</dependencies>
```

#### Plugin Structure:
- ✅ `DerbyDatabaseConnector.java`
- ✅ `derby.information_schema/` (1 SQL file - minimal)
- ✅ `META-INF/services/...DatabaseConnector`

#### User Experience:
```bash
# Driver bundled with plugin JAR
# User only needs: schemacrawler-derby.jar
```

**Why included?** Apache Derby driver is open-source and small.

---

### **4. SAP IQ Plugin**

#### pom.xml Dependencies:
```xml
<dependencies>
  <dependency>
    <groupId>us.fatehi</groupId>
    <artifactId>schemacrawler</artifactId>
  </dependency>
  
  <!-- ❌ NO SAP IQ JDBC driver in pom.xml -->
  <!-- Users provide: jconn4.jar or jtds.jar -->
</dependencies>
```

#### Plugin Structure:
- ✅ `SAPIQDatabaseConnector.java`
- ✅ `sapiq.information_schema/` (2 SQL files)
- ✅ `META-INF/services/...DatabaseConnector`

#### User Provides at Runtime:
```bash
# User must download and add:
jconn4.jar (SAP Sybase jConnect)
```

---

## 📊 Plugin Comparison Table

| Plugin | Driver in pom.xml? | Why? | SQL Files | User Must Provide? |
|--------|-------------------|------|-----------|-------------------|
| **Snowflake** | ✅ Yes | Available in Maven Central | 15 | Nothing |
| **SAP HANA** | ✅ Yes | Available in Maven Central | 11 | Nothing |
| **SAP IQ** | ❌ No | Proprietary, not freely available | 2 | `jconn4.jar` |
| **Apache Derby** | ✅ Yes | Open-source, small | 1 | Nothing |
| **PostgreSQL** | ✅ Yes | Open-source, widely used | varies | Nothing |
| **MySQL** | ✅ Yes | Open-source, widely used | varies | Nothing |
| **Oracle** | ❌ No | Proprietary, license restrictions | varies | `ojdbc.jar` |
| **SQL Server** | ✅ Yes | Microsoft provides via Maven | varies | Nothing |

---

## 🏗️ Universal Architecture (All Plugins)

### **Every Plugin Has the Same Components:**

```
schemacrawler-{database}/
├── pom.xml
│   └── Dependencies: schemacrawler core + (optional driver)
│
├── src/main/java/schemacrawler/server/{database}/
│   └── {Database}DatabaseConnector.java
│       └── Implements: DatabaseConnector interface
│           ├── getServerType() → "snowflake", "hana", etc.
│           ├── URL pattern → "jdbc:snowflake:", "jdbc:sap:", etc.
│           ├── Information schema folder → "/snowflake.information_schema"
│           ├── Schema retrieval options → quote strings, etc.
│           └── Connection URL builder → "jdbc:{db}://${host}:${port}"
│
├── src/main/resources/
│   ├── META-INF/services/schemacrawler.tools.databaseconnector.DatabaseConnector
│   │   └── Lists: {Database}DatabaseConnector fully qualified class name
│   │
│   └── {database}.information_schema/
│       ├── REFERENTIAL_CONSTRAINTS.sql (if applicable)
│       ├── TABLE_CONSTRAINTS.sql (if applicable)
│       ├── SEQUENCES.sql (if applicable)
│       ├── VIEWS.sql (if applicable)
│       ├── ROUTINES.sql (if applicable)
│       ├── TRIGGERS.sql (if applicable)
│       └── ... (database-specific SQL files)
│
└── src/test/java/schemacrawler/integration/test/
    ├── BundledDistributionTest.java
    │   └── Tests: Plugin registration, SQL file count
    └── CommandLineHelpTest.java
        └── Tests: Help text generation
```

---

## 🔄 Universal Workflow (All Databases)

### **Step-by-Step (Same for Every Database):**

```
1. User Command:
   schemacrawler --server={database} --host=... --database=...

2. ServiceLoader Discovery:
   ├── Scans: META-INF/services/...DatabaseConnector
   └── Finds: {Database}DatabaseConnector

3. Plugin Initialization:
   ├── Loads: {Database}DatabaseConnector
   ├── Reads: Connection URL pattern
   ├── Scans: {database}.information_schema/ folder
   └── Loads: All .sql files

4. Connection Establishment:
   ├── URL: jdbc:{database}://host:port/
   ├── DriverManager: Finds JDBC driver on classpath
   └── Driver: Establishes connection

5. Metadata Extraction:
   ├── JDBC Standard: getTables(), getColumns(), etc.
   └── Custom SQL: Executes all .sql files

6. Schema Model Building:
   ├── Creates: Database object graph
   ├── Links: Foreign key relationships
   └── Attaches: All metadata

7. Output Generation:
   ├── Text reports
   ├── ER diagrams
   └── JSON/XML exports
```

---

## 💡 Why Some Plugins Include Drivers

### **Decision Factors:**

#### **Include Driver in pom.xml When:**
- ✅ Driver is open-source (Apache Derby, PostgreSQL)
- ✅ Driver is freely available in Maven Central (SAP HANA, SQL Server)
- ✅ Driver is small and doesn't bloat the JAR
- ✅ Convenience for users (one-stop download)

#### **DON'T Include Driver When:**
- ❌ Driver is proprietary (Snowflake, Oracle)
- ❌ Driver not in Maven Central (requires manual download)
- ❌ License restrictions (Oracle requires agreement)
- ❌ Driver is very large (bloats JAR size)
- ❌ Multiple driver versions exist (let user choose)

---

## 🎯 Snowflake Plugin Follows Standard Pattern

### **What We Did (Standard Approach):**

```java
// SnowflakeDatabaseConnector.java - Same as all others
public final class SnowflakeDatabaseConnector extends DatabaseConnector {
  public SnowflakeDatabaseConnector() {
    super(
        // Server type
        new DatabaseServerType("snowflake", "Snowflake"),
        
        // URL matcher
        url -> url.startsWith("jdbc:snowflake:"),
        
        // SQL files location
        (builder, conn) -> 
            builder.fromResourceFolder("/snowflake.information_schema"),
        
        // Schema options
        (builder, conn) -> 
            builder.withIdentifierQuoteString("\""),
        
        // Connection builder
        () -> DatabaseConnectionSourceBuilder
            .builder("jdbc:snowflake://${host}:${port}")
            .withDefaultPort(443)
    );
  }
}
```

**This is IDENTICAL in structure to:**
- `HANADatabaseConnector`
- `DerbyDatabaseConnector`
- `SAPIQDatabaseConnector`
- `PostgreSQLDatabaseConnector`
- `MySQLDatabaseConnector`
- ... every other database plugin!

---

## 📝 Summary: Universal Plugin Pattern

### **Every SchemaCrawler Database Plugin:**

1. ✅ **Implements:** `DatabaseConnector` interface
2. ✅ **Registers:** Via ServiceLoader (`META-INF/services/...`)
3. ✅ **Provides:** SQL files for enhanced metadata
4. ✅ **Configures:** URL pattern, default port, identifier quotes
5. ✅ **Tests:** Plugin registration (not database connection)

### **JDBC Driver Inclusion:**

- **Optional decision** by plugin author
- **Depends on:** Licensing, availability, size
- **User always can:** Provide their own driver version
- **Our choice:** ❌ NOT included (Snowflake driver is proprietary)

### **Runtime Requirements:**

```
User Classpath Must Have:
├── schemacrawler-core.jar (SchemaCrawler engine)
├── schemacrawler-{database}.jar (Plugin we built)
└── {database}-jdbc.jar (Database vendor's driver)
```

---

## 🎉 Conclusion

**ALL SchemaCrawler database plugins work EXACTLY like what we just built for Snowflake:**

1. Plugin provides **metadata extraction logic** (SQL files)
2. Plugin provides **connection configuration** (URL pattern, defaults)
3. Plugin **does NOT** include driver (usually)
4. User provides **JDBC driver** at runtime
5. SchemaCrawler **orchestrates** everything

**The beauty:** Once you understand one plugin (Snowflake), you understand them all! The pattern is completely universal across PostgreSQL, MySQL, Oracle, SAP HANA, DB2, SQL Server, and every other database SchemaCrawler supports. 🚀

---

## 🔗 Where to Find JDBC Drivers

| Database | JDBC Driver | Where to Get It |
|----------|------------|-----------------|
| Snowflake | `snowflake-jdbc-X.X.X.jar` | [Maven Central](https://mvnrepository.com/artifact/net.snowflake/snowflake-jdbc) or [Snowflake Docs](https://docs.snowflake.com/en/user-guide/jdbc-download) |
| SAP HANA | `ngdbc.jar` | [Maven Central](https://mvnrepository.com/artifact/com.sap.cloud.db.jdbc/ngdbc) |
| Oracle | `ojdbc11.jar` | [Oracle Download](https://www.oracle.com/database/technologies/jdbc-drivers-12c-downloads.html) |
| PostgreSQL | `postgresql-X.X.X.jar` | [Maven Central](https://mvnrepository.com/artifact/org.postgresql/postgresql) |
| MySQL | `mysql-connector-java-X.X.X.jar` | [Maven Central](https://mvnrepository.com/artifact/mysql/mysql-connector-java) |
| SQL Server | `mssql-jdbc-X.X.X.jre11.jar` | [Maven Central](https://mvnrepository.com/artifact/com.microsoft.sqlserver/mssql-jdbc) |

Users download these separately and add to classpath when running SchemaCrawler!

