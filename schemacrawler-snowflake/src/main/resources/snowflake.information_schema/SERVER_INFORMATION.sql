-- SchemaCrawler
-- http://www.schemacrawler.com
-- Copyright (c) 2000-2025, Sualeh Fatehi <sualeh@hotmail.com>.
-- All rights reserved.
-- SPDX-License-Identifier: EPL-2.0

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
UNION ALL
SELECT
  'CURRENT_WAREHOUSE' AS NAME,
  CURRENT_WAREHOUSE() AS VALUE,
  'Current warehouse name' AS DESCRIPTION

