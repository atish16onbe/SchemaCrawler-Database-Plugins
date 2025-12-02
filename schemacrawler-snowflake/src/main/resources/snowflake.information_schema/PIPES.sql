-- SchemaCrawler
-- http://www.schemacrawler.com
-- Copyright (c) 2000-2025, Sualeh Fatehi <sualeh@hotmail.com>.
-- All rights reserved.
-- SPDX-License-Identifier: EPL-2.0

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

