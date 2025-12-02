-- SchemaCrawler
-- http://www.schemacrawler.com
-- Copyright (c) 2000-2025, Sualeh Fatehi <sualeh@hotmail.com>.
-- All rights reserved.
-- SPDX-License-Identifier: EPL-2.0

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

