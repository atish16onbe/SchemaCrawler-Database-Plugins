-- SchemaCrawler
-- http://www.schemacrawler.com
-- Copyright (c) 2000-2025, Sualeh Fatehi <sualeh@hotmail.com>.
-- All rights reserved.
-- SPDX-License-Identifier: EPL-2.0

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

