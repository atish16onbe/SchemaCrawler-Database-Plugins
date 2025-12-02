-- SchemaCrawler
-- http://www.schemacrawler.com
-- Copyright (c) 2000-2025, Sualeh Fatehi <sualeh@hotmail.com>.
-- All rights reserved.
-- SPDX-License-Identifier: EPL-2.0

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

