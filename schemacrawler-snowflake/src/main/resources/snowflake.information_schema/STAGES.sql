-- SchemaCrawler
-- http://www.schemacrawler.com
-- Copyright (c) 2000-2025, Sualeh Fatehi <sualeh@hotmail.com>.
-- All rights reserved.
-- SPDX-License-Identifier: EPL-2.0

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

