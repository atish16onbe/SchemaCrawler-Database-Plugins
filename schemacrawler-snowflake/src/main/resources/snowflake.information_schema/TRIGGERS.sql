-- SchemaCrawler
-- http://www.schemacrawler.com
-- Copyright (c) 2000-2025, Sualeh Fatehi <sualeh@hotmail.com>.
-- All rights reserved.
-- SPDX-License-Identifier: EPL-2.0

-- Snowflake uses Streams for change data capture instead of traditional triggers
-- This query extracts Stream metadata as the Snowflake equivalent

SELECT
  TABLE_CATALOG AS STREAM_CATALOG,
  TABLE_SCHEMA AS STREAM_SCHEMA,
  TABLE_NAME AS STREAM_NAME,
  'STREAM' AS TRIGGER_TYPE,
  NULL AS EVENT_MANIPULATION,
  NULL AS EVENT_OBJECT_CATALOG,
  NULL AS EVENT_OBJECT_SCHEMA,
  NULL AS EVENT_OBJECT_TABLE,
  0 AS ACTION_ORDER,
  '' AS ACTION_CONDITION,
  'ROW' AS ACTION_ORIENTATION,
  'AFTER' AS CONDITION_TIMING,
  '' AS ACTION_STATEMENT,
  COMMENT,
  CREATED,
  LAST_ALTERED
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'STREAM'
ORDER BY TABLE_SCHEMA, TABLE_NAME

