/*
 * SchemaCrawler
 * http://www.schemacrawler.com
 * Copyright (c) 2000-2025, Sualeh Fatehi <sualeh@hotmail.com>.
 * All rights reserved.
 * SPDX-License-Identifier: EPL-2.0
 */

package schemacrawler.server.snowflake;

import schemacrawler.tools.databaseconnector.DatabaseConnector;
import schemacrawler.tools.executable.commandline.PluginCommand;
import us.fatehi.utility.datasource.DatabaseConnectionSourceBuilder;
import us.fatehi.utility.datasource.DatabaseServerType;

public final class SnowflakeDatabaseConnector extends DatabaseConnector {

  public SnowflakeDatabaseConnector() {
    super(
        new DatabaseServerType("snowflake", "Snowflake"),
        url -> url != null && url.startsWith("jdbc:snowflake:"),
        (informationSchemaViewsBuilder, connection) ->
            informationSchemaViewsBuilder.fromResourceFolder("/snowflake.information_schema"),
        (schemaRetrievalOptionsBuilder, connection) ->
            schemaRetrievalOptionsBuilder.withIdentifierQuoteString("\""),
        limitOptionsBuilder -> {},
        () ->
            DatabaseConnectionSourceBuilder.builder("jdbc:snowflake://${host}:${port}")
                .withDefaultPort(443));
  }

  @Override
  public PluginCommand getHelpCommand() {
    final PluginCommand pluginCommand = super.getHelpCommand();
    pluginCommand
        .addOption(
            "server", String.class, "--server=snowflake%n" + "Loads SchemaCrawler plug-in for Snowflake")
        .addOption("host", String.class, "Host name (account.region.snowflakecomputing.com)%n" + "Required")
        .addOption("port", Integer.class, "Port number%n" + "Optional, defaults to 443")
        .addOption("database", String.class, "Database name")
        .addOption("warehouse", String.class, "Warehouse name%n" + "Optional, but recommended for query execution");
    return pluginCommand;
  }
}
