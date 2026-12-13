-- Bifrost data model at commit f636ae65c0c5de345b874adbdd8cafe73c4ab816
-- Generated from live databases created by the migrator (framework/migrator/migrator.go).
-- Part 1: SQLite config.db (default config store)


CREATE TABLE `migrations` (`id` text,`sequence` integer,`applied_at` datetime,`status` text,PRIMARY KEY (`id`));

CREATE TABLE `config_hashes` (`id` integer PRIMARY KEY AUTOINCREMENT,`hash` varchar(255) NOT NULL,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL);

CREATE TABLE sqlite_sequence(name,seq);
CREATE UNIQUE INDEX `idx_config_hashes_hash` ON `config_hashes`(`hash`);

CREATE TABLE `governance_rate_limits` (`id` varchar(255),`token_max_limit` integer DEFAULT null,`token_reset_duration` varchar(50),`token_current_usage` integer DEFAULT 0,`token_last_reset` datetime,`token_usage_reset_epoch` bigint NOT NULL DEFAULT 0,`exclude_cached_read_tokens` numeric NOT NULL DEFAULT false,`request_max_limit` integer DEFAULT null,`request_reset_duration` varchar(50),`request_current_usage` integer DEFAULT 0,`request_last_reset` datetime,`request_usage_reset_epoch` bigint NOT NULL DEFAULT 0,`config_hash` varchar(255),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));

CREATE TABLE `config_providers` (`id` integer PRIMARY KEY AUTOINCREMENT,`name` varchar(50) NOT NULL,`network_config_json` text,`concurrency_buffer_json` text,`proxy_config_json` text,`custom_provider_config_json` text,`open_ai_config_json` text,`prompt_cache_json` text,`injected_tools_json` text,`passthrough_json` text,`send_back_raw_request` numeric,`send_back_raw_response` numeric,`store_raw_request_response` numeric,`ignore_provider_cost` numeric DEFAULT false,`raw_request_response_mode` varchar(32),`safeguards_classifier` text,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,`budget_id` varchar(255),`rate_limit_id` varchar(255),`config_hash` varchar(255),`status` varchar(50) DEFAULT "unknown",`description` text,`encryption_status` varchar(20) DEFAULT "plain_text",CONSTRAINT `fk_config_providers_budget` FOREIGN KEY (`budget_id`) REFERENCES `governance_budgets`(`id`),CONSTRAINT `fk_config_providers_rate_limit` FOREIGN KEY (`rate_limit_id`) REFERENCES `governance_rate_limits`(`id`));
CREATE UNIQUE INDEX `idx_config_providers_name` ON `config_providers`(`name`);

CREATE TABLE `config_keys` (`id` integer PRIMARY KEY AUTOINCREMENT,`name` varchar(255) NOT NULL,`provider_id` integer NOT NULL,`provider` varchar(50),`key_id` varchar(255) NOT NULL,`value` text NOT NULL,`models_json` text,`blacklisted_models_json` text,`weight` real,`enabled` numeric DEFAULT true,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,`config_hash` varchar(255),`aliases_json` text,`azure_endpoint` text,`azure_client_id` text,`azure_client_secret` text,`azure_tenant_id` text,`azure_scopes` text,`azure_use_speech_endpoints` numeric,`azure_use_voice_live_endpoints` numeric,`vertex_project_id` text,`vertex_project_number` text,`vertex_region` text,`vertex_auth_credentials` text,`vertex_force_single_region` numeric,`vertex_use_session_routing` numeric,`vertex_aws_workload_identity_json` text,`vertex_batch_gcs_config_json` text,`bedrock_access_key` text,`bedrock_secret_key` text,`bedrock_session_token` text,`bedrock_region` text,`bedrock_arn` text,`bedrock_role_arn` text,`bedrock_external_id` text,`bedrock_role_session_name` text,`bedrock_batch_role_arn` text,`bedrock_project_id` text,`bedrock_batch_s3_config_json` text,`bedrock_endpoints_json` text,`bedrock_mantle_access_key` text,`bedrock_mantle_secret_key` text,`bedrock_mantle_session_token` text,`bedrock_mantle_region` text,`bedrock_mantle_role_arn` text,`bedrock_mantle_external_id` text,`bedrock_mantle_role_session_name` text,`bedrock_mantle_project_id` text,`bedrock_mantle_endpoints_json` text,`sagemaker_access_key` text,`sagemaker_secret_key` text,`sagemaker_session_token` text,`sagemaker_region` text,`sagemaker_role_arn` text,`sagemaker_external_id` text,`sagemaker_role_session_name` text,`sagemaker_endpoints_json` text,`vllm_url` text,`vllm_model_name` varchar(255),`replicate_use_deployments_endpoint` numeric,`ollama_url` text,`sgl_url` text,`cloudflare_account_id` text,`anthropic_workload_identity_json` text,`databricks_workspace_url` text,`databricks_client_id` text,`databricks_client_secret` text,`databricks_api_format` varchar(50),`databricks_forward_gateway_tags` numeric,`databricks_scopes` text,`use_for_batch_api` numeric DEFAULT false,`disable_content_logging` boolean,`use_anthropic_endpoints` numeric DEFAULT false,`use_openai_endpoints` numeric DEFAULT false,`service_tier` varchar(50),`status` varchar(50) DEFAULT "unknown",`description` text,`encryption_status` varchar(20) DEFAULT "plain_text",`oauth_token_url` text,`oauth_client_id` text,`oauth_client_secret` text,`oauth_private_key` text,`oauth_settings_json` text,CONSTRAINT `fk_config_providers_keys` FOREIGN KEY (`provider_id`) REFERENCES `config_providers`(`id`) ON DELETE CASCADE);
CREATE UNIQUE INDEX `idx_key_id` ON `config_keys`(`key_id`);
CREATE UNIQUE INDEX `idx_key_name` ON `config_keys`(`name`);

CREATE TABLE `config_models` (`id` text,`provider_id` integer NOT NULL,`name` text,`created_at` datetime,`updated_at` datetime,PRIMARY KEY (`id`),CONSTRAINT `fk_config_providers_models` FOREIGN KEY (`provider_id`) REFERENCES `config_providers`(`id`) ON DELETE CASCADE);
CREATE UNIQUE INDEX `idx_provider_name` ON `config_models`(`provider_id`,`name`);

CREATE TABLE `oauth_configs` (`id` varchar(255),`client_id` varchar(512),`client_secret` text,`authorize_url` text,`token_url` text,`registration_url` text,`redirect_uri` text NOT NULL,`scopes` text,`status` varchar(50) NOT NULL,`server_url` text,`resource` text,`use_discovery` numeric DEFAULT false,`mcp_client_config_json` text,`encryption_status` varchar(20) DEFAULT "plain_text",`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,`issuer` text,`iss_parameter_supported` numeric DEFAULT false,`dynamically_registered` numeric DEFAULT false,`client_metadata_document` numeric DEFAULT false,PRIMARY KEY (`id`));

CREATE TABLE `config_mcp_clients` (`id` integer PRIMARY KEY AUTOINCREMENT,`client_id` varchar(255) NOT NULL,`name` varchar(255) NOT NULL,`description` varchar(255) DEFAULT "",`endpoint_slug` varchar(255),`is_code_mode_client` numeric DEFAULT false,`connection_type` varchar(20) NOT NULL,`connection_string` text,`stdio_config_json` text,`tls_config_json` text,`tools_to_execute_json` text,`tools_to_auto_execute_json` text,`prompts_to_expose_json` text,`resources_to_expose_json` text,`headers_json` text,`allowed_extra_headers_json` text,`is_ping_available` numeric DEFAULT true,`needs_session_stickiness` numeric,`require_public_target` numeric DEFAULT false,`tool_pricing_json` text,`tool_sync_interval` integer DEFAULT 0,`tool_execution_timeout` integer DEFAULT 0,`max_instructions_length` integer DEFAULT 0,`per_user_discovery` numeric,`pending_verification` numeric DEFAULT false,`max_protocol_version` varchar(20) DEFAULT "",`discovered_tools_json` text,`tool_name_mapping_json` text,`discovered_tool_details_json` text,`discovered_instructions` text,`discovered_resources_json` text,`discovered_resource_templates_json` text,`discovered_prompts_json` text,`auth_type` varchar(20) DEFAULT "headers",`oauth_config_id` varchar(255),`per_user_header_keys_json` text,`token_exchange_json` text,`client_credentials_json` text,`aws_sigv4_json` text,`allow_on_all_virtual_keys` numeric DEFAULT false,`disabled` numeric DEFAULT false,`pending_oauth_config_json` text,`openapi_spec` text,`openapi_config_json` text,`config_hash` varchar(255),`encryption_status` varchar(20) DEFAULT "plain_text",`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,`server_type_on_slug` varchar(16) DEFAULT "",CONSTRAINT `fk_config_mcp_clients_oauth_config` FOREIGN KEY (`oauth_config_id`) REFERENCES `oauth_configs`(`id`) ON DELETE CASCADE);
CREATE UNIQUE INDEX `idx_config_mcp_clients_endpoint_slug` ON `config_mcp_clients`(`endpoint_slug`);
CREATE UNIQUE INDEX `idx_config_mcp_clients_name` ON `config_mcp_clients`(`name`);
CREATE UNIQUE INDEX `idx_config_mcp_clients_client_id` ON `config_mcp_clients`(`client_id`);

CREATE TABLE `config_env_keys` (`id` integer PRIMARY KEY AUTOINCREMENT,`env_var` varchar(255) NOT NULL,`provider` varchar(50),`key_type` varchar(50) NOT NULL,`config_path` varchar(500) NOT NULL,`key_id` varchar(255),`created_at` datetime NOT NULL);

CREATE TABLE `config_vector_store` (`id` integer PRIMARY KEY AUTOINCREMENT,`enabled` numeric,`type` varchar(50) NOT NULL,`ttl_seconds` integer DEFAULT 300,`cache_by_model` numeric,`cache_by_provider` numeric,`config` text,`encryption_status` varchar(20) DEFAULT "plain_text",`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL);

CREATE TABLE `config_log_store` (`id` integer PRIMARY KEY AUTOINCREMENT,`enabled` numeric,`type` varchar(50) NOT NULL,`config` text,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL);

CREATE TABLE `governance_customers` (`id` varchar(255),`name` varchar(255) NOT NULL,`rate_limit_id` varchar(255),`calendar_aligned` numeric DEFAULT false,`config_hash` varchar(255),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`),CONSTRAINT `fk_governance_customers_rate_limit` FOREIGN KEY (`rate_limit_id`) REFERENCES `governance_rate_limits`(`id`));
CREATE UNIQUE INDEX `idx_governance_customers_name` ON `governance_customers`(`name`);

CREATE TABLE `governance_teams` (`id` varchar(255),`name` varchar(255) NOT NULL,`customer_id` varchar(255),`rate_limit_id` varchar(255),`source_id` varchar(255),`profile` text,`config` text,`claims` text,`calendar_aligned` numeric DEFAULT false,`disable_content_logging` boolean,`config_hash` varchar(255),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`),CONSTRAINT `fk_governance_teams_rate_limit` FOREIGN KEY (`rate_limit_id`) REFERENCES `governance_rate_limits`(`id`),CONSTRAINT `fk_governance_customers_teams` FOREIGN KEY (`customer_id`) REFERENCES `governance_customers`(`id`));
CREATE UNIQUE INDEX `idx_governance_teams_source_id` ON `governance_teams`(`source_id`);
CREATE UNIQUE INDEX `idx_governance_teams_name` ON `governance_teams`(`name`);

CREATE TABLE `governance_virtual_keys` (`id` varchar(255),`name` varchar(255) NOT NULL,`description` text,`value` text NOT NULL,`is_active` numeric DEFAULT true,`expires_at` timestamp,`delete_after_expire` boolean,`team_id` varchar(255),`customer_id` varchar(255),`business_unit_id` varchar(255),`rate_limit_id` varchar(255),`calendar_aligned` numeric DEFAULT false,`allow_all_providers` numeric DEFAULT false,`disable_content_logging` boolean,`metadata` text,`config_hash` varchar(255),`encryption_status` varchar(20) DEFAULT "plain_text",`value_hash` varchar(64),`previous_value` text,`previous_value_hash` varchar(64),`previous_value_expires_at` timestamp,`rotated_at` timestamp,`created_by_user_id` varchar(255),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`),CONSTRAINT `fk_governance_virtual_keys_rate_limit` FOREIGN KEY (`rate_limit_id`) REFERENCES `governance_rate_limits`(`id`),CONSTRAINT `fk_governance_teams_virtual_keys` FOREIGN KEY (`team_id`) REFERENCES `governance_teams`(`id`),CONSTRAINT `fk_governance_customers_virtual_keys` FOREIGN KEY (`customer_id`) REFERENCES `governance_customers`(`id`));
CREATE UNIQUE INDEX `idx_virtual_key_value_hash` ON `governance_virtual_keys`(`value_hash`);
CREATE UNIQUE INDEX `idx_virtual_key_value` ON `governance_virtual_keys`(`value`);
CREATE UNIQUE INDEX `idx_virtual_key_name` ON `governance_virtual_keys`(`name`);

CREATE TABLE `governance_config` (`key` varchar(255),`value` text,PRIMARY KEY (`key`));

CREATE TABLE `governance_pricing_overrides` (`id` varchar(255),`name` varchar(255) NOT NULL,`scope_kind` varchar(50) NOT NULL,`user_id` varchar(255),`virtual_key_id` varchar(255),`provider_id` varchar(255),`provider_key_id` varchar(255),`match_type` varchar(20) NOT NULL,`pattern` varchar(255) NOT NULL,`request_types_json` text,`pricing_patch_json` text,`config_hash` varchar(255),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));

CREATE TABLE `config_plugins` (`id` integer PRIMARY KEY AUTOINCREMENT,`name` varchar(255) NOT NULL,`enabled` numeric,`path` text,`config_json` text,`created_at` datetime NOT NULL,`version` integer NOT NULL DEFAULT 1,`updated_at` datetime NOT NULL,`is_custom` numeric NOT NULL DEFAULT false,`placement` varchar(20),`exec_order` integer,`config_hash` varchar(255),`encryption_status` varchar(20) DEFAULT "plain_text");
CREATE UNIQUE INDEX `idx_config_plugins_name` ON `config_plugins`(`name`);

CREATE TABLE `governance_virtual_key_provider_configs` (`id` integer PRIMARY KEY AUTOINCREMENT,`virtual_key_id` varchar(255) NOT NULL,`provider` varchar(50) NOT NULL,`weight` real,`allowed_models` text,`blacklisted_models` text,`allow_all_keys` numeric DEFAULT false,`rate_limit_id` varchar(255),CONSTRAINT `fk_governance_virtual_key_provider_configs_rate_limit` FOREIGN KEY (`rate_limit_id`) REFERENCES `governance_rate_limits`(`id`),CONSTRAINT `fk_governance_virtual_keys_provider_configs` FOREIGN KEY (`virtual_key_id`) REFERENCES `governance_virtual_keys`(`id`) ON DELETE CASCADE);

CREATE TABLE `framework_configs` (`id` integer PRIMARY KEY AUTOINCREMENT,`pricing_url` text,`pricing_sync_interval` integer,`model_parameters_url` text,`mcp_library_url` text,`mcp_library_sync_interval` integer,`live_models_sync_interval` integer,`openapi_url` text,`config_hash` text,`pricing_url_public_only` numeric NOT NULL DEFAULT false,`model_parameters_url_public_only` numeric NOT NULL DEFAULT false,`mcp_library_url_public_only` numeric NOT NULL DEFAULT false);

CREATE TABLE `governance_virtual_key_mcp_configs` (`id` integer PRIMARY KEY AUTOINCREMENT,`virtual_key_id` varchar(255) NOT NULL,`mcp_client_id` integer NOT NULL,`tools_to_execute` text,CONSTRAINT `fk_governance_virtual_key_mcp_configs_mcp_client` FOREIGN KEY (`mcp_client_id`) REFERENCES `config_mcp_clients`(`id`),CONSTRAINT `fk_governance_virtual_keys_mcp_configs` FOREIGN KEY (`virtual_key_id`) REFERENCES `governance_virtual_keys`(`id`) ON DELETE CASCADE);
CREATE UNIQUE INDEX `idx_vk_mcpclient` ON `governance_virtual_key_mcp_configs`(`virtual_key_id`,`mcp_client_id`);

CREATE TABLE `sessions` (`id` integer PRIMARY KEY AUTOINCREMENT,`token` text NOT NULL,`expires_at` datetime NOT NULL,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,`encryption_status` varchar(20) DEFAULT "plain_text",`token_hash` varchar(64));
CREATE UNIQUE INDEX `idx_session_token_hash` ON `sessions`(`token_hash`);
CREATE UNIQUE INDEX `idx_sessions_token` ON `sessions`(`token`);

CREATE TABLE `governance_virtual_key_provider_config_keys` (`table_virtual_key_provider_config_id` integer,`table_key_id` integer,PRIMARY KEY (`table_virtual_key_provider_config_id`,`table_key_id`),CONSTRAINT `fk_governance_virtual_key_provider_config_keys_table_vir9ac4e889` FOREIGN KEY (`table_virtual_key_provider_config_id`) REFERENCES `governance_virtual_key_provider_configs`(`id`) ON DELETE CASCADE,CONSTRAINT `fk_governance_virtual_key_provider_config_keys_table_key` FOREIGN KEY (`table_key_id`) REFERENCES `config_keys`(`id`) ON DELETE CASCADE);
CREATE UNIQUE INDEX `idx_vk_provider_config_key` ON `governance_virtual_key_provider_config_keys`(`table_virtual_key_provider_config_id`,`table_key_id`);

CREATE TABLE distributed_locks (
					lock_key VARCHAR(255) PRIMARY KEY,
					holder_id VARCHAR(255) NOT NULL,
					expires_at TIMESTAMP NOT NULL,
					created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
				);

CREATE TABLE `governance_model_configs` (`id` varchar(255),`model_name` varchar(255) NOT NULL,`provider` varchar(50),`scope` varchar(50) NOT NULL DEFAULT "global",`scope_id` varchar(255),`calendar_aligned` numeric NOT NULL DEFAULT false,`budget_id` varchar(255),`rate_limit_id` varchar(255),`config_hash` varchar(255),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`),CONSTRAINT `fk_governance_model_configs_budget` FOREIGN KEY (`budget_id`) REFERENCES `governance_budgets`(`id`),CONSTRAINT `fk_governance_model_configs_rate_limit` FOREIGN KEY (`rate_limit_id`) REFERENCES `governance_rate_limits`(`id`));
CREATE UNIQUE INDEX `idx_model_scope_provider` ON `governance_model_configs`(`scope`,`scope_id`,`model_name`,`provider`);

CREATE TABLE `routing_rules` (`id` varchar(255),`config_hash` varchar(255),`name` varchar(255) NOT NULL,`description` text,`enabled` numeric NOT NULL DEFAULT true,`cel_expression` text NOT NULL,`fallbacks` text,`query` text,`scope` varchar(50) NOT NULL,`scope_id` varchar(255),`chain_rule` numeric NOT NULL DEFAULT false,`priority` integer NOT NULL DEFAULT 0,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE UNIQUE INDEX `idx_routing_rule_scope_name` ON `routing_rules`(`name`,`scope`,`scope_id`);

CREATE TABLE `routing_targets` (`rule_id` varchar(255) NOT NULL,`provider` varchar(255),`model` varchar(255),`key_id` varchar(255),`weight` real NOT NULL DEFAULT 1,`ttft_timeout_ms` integer,CONSTRAINT `fk_routing_rules_targets` FOREIGN KEY (`rule_id`) REFERENCES `routing_rules`(`id`) ON DELETE CASCADE);
CREATE UNIQUE INDEX `idx_routing_target_config` ON `routing_targets`(`rule_id`,`provider`,`model`,`key_id`);

CREATE TABLE `folders` (`id` varchar(36),`name` varchar(255) NOT NULL,`description` text,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,`config_hash` varchar(64),PRIMARY KEY (`id`));

CREATE TABLE `prompts` (`id` varchar(36),`name` varchar(255) NOT NULL,`folder_id` varchar(36),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,`config_hash` varchar(64),PRIMARY KEY (`id`),CONSTRAINT `fk_prompts_folder` FOREIGN KEY (`folder_id`) REFERENCES `folders`(`id`) ON DELETE CASCADE);

CREATE TABLE `prompt_versions` (`id` integer PRIMARY KEY AUTOINCREMENT,`prompt_id` varchar(36) NOT NULL,`version_number` integer NOT NULL,`commit_message` text,`model_params_json` text,`provider` varchar(100),`model` varchar(100),`variables_json` text,`is_latest` numeric NOT NULL DEFAULT false,`created_at` datetime NOT NULL,CONSTRAINT `fk_prompts_versions` FOREIGN KEY (`prompt_id`) REFERENCES `prompts`(`id`) ON DELETE CASCADE);
CREATE UNIQUE INDEX `idx_prompt_version` ON `prompt_versions`(`prompt_id`,`version_number`);

CREATE TABLE `prompt_version_messages` (`id` integer PRIMARY KEY AUTOINCREMENT,`prompt_id` varchar(36) NOT NULL,`version_id` integer NOT NULL,`order_index` integer NOT NULL,`message_json` text NOT NULL,CONSTRAINT `fk_prompt_versions_messages` FOREIGN KEY (`version_id`) REFERENCES `prompt_versions`(`id`) ON DELETE CASCADE);
CREATE UNIQUE INDEX `idx_version_order` ON `prompt_version_messages`(`version_id`,`order_index`);

CREATE TABLE `prompt_sessions` (`id` integer PRIMARY KEY AUTOINCREMENT,`prompt_id` varchar(36) NOT NULL,`version_id` integer,`name` varchar(255),`model_params_json` text,`provider` varchar(100),`model` varchar(100),`variables_json` text,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,CONSTRAINT `fk_prompt_sessions_version` FOREIGN KEY (`version_id`) REFERENCES `prompt_versions`(`id`) ON DELETE SET NULL,CONSTRAINT `fk_prompts_sessions` FOREIGN KEY (`prompt_id`) REFERENCES `prompts`(`id`) ON DELETE CASCADE);

CREATE TABLE `prompt_session_messages` (`id` integer PRIMARY KEY AUTOINCREMENT,`prompt_id` varchar(36) NOT NULL,`session_id` integer NOT NULL,`order_index` integer NOT NULL,`message_json` text NOT NULL,CONSTRAINT `fk_prompt_sessions_messages` FOREIGN KEY (`session_id`) REFERENCES `prompt_sessions`(`id`) ON DELETE CASCADE);
CREATE UNIQUE INDEX `idx_session_order` ON `prompt_session_messages`(`session_id`,`order_index`);

CREATE TABLE `governance_model_parameters` (`id` integer PRIMARY KEY AUTOINCREMENT,`model` varchar(255) NOT NULL,`data` text NOT NULL);
CREATE UNIQUE INDEX `idx_model_params_model` ON `governance_model_parameters`(`model`);

CREATE TABLE IF NOT EXISTS "governance_model_pricing"  (`id` integer PRIMARY KEY AUTOINCREMENT,`model` varchar(255) NOT NULL,`base_model` varchar(255) DEFAULT null,`provider` varchar(50) NOT NULL,`mode` varchar(50) NOT NULL,`context_length` integer DEFAULT null,`max_input_tokens` integer DEFAULT null,`max_output_tokens` integer DEFAULT null,`architecture` text DEFAULT null,`is_deprecated` numeric DEFAULT false,`input_cost_per_token` real DEFAULT null,`output_cost_per_token` real DEFAULT null,`input_cost_per_token_batches` real DEFAULT null,`output_cost_per_token_batches` real DEFAULT null,`input_cost_per_token_priority` real DEFAULT null,`output_cost_per_token_priority` real DEFAULT null,`input_cost_per_token_ultrafast` real DEFAULT null,`output_cost_per_token_ultrafast` real DEFAULT null,`input_cost_per_token_flex` real DEFAULT null,`output_cost_per_token_flex` real DEFAULT null,`input_cost_per_token_fast` real DEFAULT null,`output_cost_per_token_fast` real DEFAULT null,`input_cost_per_character` real DEFAULT null,`input_cost_per_token_decisions` real DEFAULT null,`output_cost_per_token_decisions` real DEFAULT null,`input_cost_per_token_above_128k_tokens` real DEFAULT null,`input_cost_per_image_above_128k_tokens` real DEFAULT null,`input_cost_per_video_per_second_above_128k_tokens` real DEFAULT null,`input_cost_per_audio_per_second_above_128k_tokens` real DEFAULT null,`output_cost_per_token_above_128k_tokens` real DEFAULT null,`input_cost_per_token_above_100k_tokens` real DEFAULT null,`output_cost_per_token_above_100k_tokens` real DEFAULT null,`input_cost_per_token_above_200k_tokens` real DEFAULT null,`input_cost_per_token_above_200k_tokens_priority` real DEFAULT null,`output_cost_per_token_above_200k_tokens` real DEFAULT null,`output_cost_per_token_above_200k_tokens_priority` real DEFAULT null,`input_cost_per_token_above_272k_tokens` real DEFAULT null,`input_cost_per_token_above_272k_tokens_priority` real DEFAULT null,`input_cost_per_token_flex_above_272k_tokens` real DEFAULT null,`output_cost_per_token_above_272k_tokens` real DEFAULT null,`output_cost_per_token_above_272k_tokens_priority` real DEFAULT null,`output_cost_per_token_flex_above_272k_tokens` real DEFAULT null,`input_cost_per_token_above_272k_tokens_ultrafast` real DEFAULT null,`output_cost_per_token_above_272k_tokens_ultrafast` real DEFAULT null,`cache_creation_input_token_cost` real DEFAULT null,`cache_read_input_token_cost` real DEFAULT null,`cache_creation_input_token_cost_above_200k_tokens` real DEFAULT null,`cache_read_input_token_cost_above_200k_tokens` real DEFAULT null,`cache_read_input_token_cost_above_200k_tokens_priority` real DEFAULT null,`cache_creation_input_token_cost_above_1hr` real DEFAULT null,`cache_creation_input_token_cost_above_1hr_above_200k_tokens` real DEFAULT null,`cache_creation_input_token_cost_above_100k_tokens` real DEFAULT null,`cache_read_input_token_cost_above_100k_tokens` real DEFAULT null,`cache_creation_input_token_cost_above_1hr_above_100k_tokens` real DEFAULT null,`cache_creation_input_audio_token_cost` real DEFAULT null,`cache_read_input_token_cost_priority` real DEFAULT null,`cache_read_input_token_cost_ultrafast` real DEFAULT null,`cache_read_input_token_cost_flex` real DEFAULT null,`cache_read_input_image_token_cost` real DEFAULT null,`cache_read_input_token_cost_above_272k_tokens` real DEFAULT null,`cache_read_input_token_cost_above_272k_tokens_priority` real DEFAULT null,`cache_read_input_token_cost_flex_above_272k_tokens` real DEFAULT null,`cache_read_input_token_cost_above_272k_tokens_ultrafast` real DEFAULT null,`cache_creation_input_token_cost_above_272k_tokens` real DEFAULT null,`cache_creation_input_token_cost_flex` real DEFAULT null,`cache_creation_input_token_cost_flex_above_272k_tokens` real DEFAULT null,`cache_creation_input_token_cost_priority` real DEFAULT null,`cache_creation_input_token_cost_above_272k_tokens_priority` real DEFAULT null,`cache_creation_input_token_cost_ultrafast` real DEFAULT null,`cache_creation_input_token_cost_above_272k_tokens_ultrafast` real DEFAULT null,`cache_creation_input_token_cost_fast` real DEFAULT null,`cache_creation_input_token_cost_above_1hr_fast` real DEFAULT null,`cache_read_input_token_cost_fast` real DEFAULT null,`cache_creation_input_token_cost_above_12hr` real DEFAULT null,`cache_creation_input_token_cost_above_12hr_above_272k_tokens` real DEFAULT null,`cache_creation_input_token_cost_above_12hr_priority` real DEFAULT null,`cache_creation_input_token_cost_above_12hr_above_272k_priority` real DEFAULT null,`cache_creation_input_token_cost_above_12hr_flex` real DEFAULT null,`cache_creation_input_token_cost_above_12hr_above_272k_flex` real DEFAULT null,`cache_creation_input_token_cost_above_12hr_ultrafast` real DEFAULT null,`cache_creation_input_token_cost_above_12hr_above_272k_ultrafast` real DEFAULT null,`input_cost_per_image` real DEFAULT null,`input_cost_per_pixel` real DEFAULT null,`output_cost_per_image` real DEFAULT null,`output_cost_per_pixel` real DEFAULT null,`output_cost_per_image_premium_image` real DEFAULT null,`output_cost_per_image_above_512_and_512_pixels` real DEFAULT null,`output_cost_per_image_above_512x512_pixels_premium` real DEFAULT null,`output_cost_per_image_above_1024_and_1024_pixels` real DEFAULT null,`output_cost_per_image_above_1024x1024_pixels_premium` real DEFAULT null,`output_cost_per_image_above_1024_and_1536_pixels` real DEFAULT null,`output_cost_per_image_above_1536_and_1024_pixels` real DEFAULT null,`output_cost_per_image_above_2048_and_2048_pixels` real DEFAULT null,`output_cost_per_image_above_4096_and_4096_pixels` real DEFAULT null,`output_cost_per_image_above_4_megapixels` real DEFAULT null,`output_cost_per_image_above_8_megapixels` real DEFAULT null,`output_cost_per_image_above_16_megapixels` real DEFAULT null,`output_cost_per_image_above_32_megapixels` real DEFAULT null,`output_cost_per_image_above_64_megapixels` real DEFAULT null,`output_cost_per_image_low_quality` real DEFAULT null,`output_cost_per_image_medium_quality` real DEFAULT null,`output_cost_per_image_high_quality` real DEFAULT null,`output_cost_per_image_auto_quality` real DEFAULT null,`input_cost_per_image_token` real DEFAULT null,`output_cost_per_image_token` real DEFAULT null,`output_cost_per_image_above_1024_and_1024_pixels_low_quality` real DEFAULT null,`output_cost_per_image_above_1024_and_1536_pixels_low_quality` real DEFAULT null,`output_cost_per_image_above_1536_and_1024_pixels_low_quality` real DEFAULT null,`output_cost_per_image_above_1024_and_1024_pixels_medium_quality` real DEFAULT null,`output_cost_per_image_above_1024_and_1536_pixels_medium_quality` real DEFAULT null,`output_cost_per_image_above_1536_and_1024_pixels_medium_quality` real DEFAULT null,`output_cost_per_image_above_1024_and_1024_pixels_high_quality` real DEFAULT null,`output_cost_per_image_above_1024_and_1536_pixels_high_quality` real DEFAULT null,`output_cost_per_image_above_1536_and_1024_pixels_high_quality` real DEFAULT null,`output_cost_per_image_above_1024x1024_pixels_standard_quality` real DEFAULT null,`output_cost_per_image_above_1024x1536_pixels_standard_quality` real DEFAULT null,`output_cost_per_image_above_1536x1024_pixels_standard_quality` real DEFAULT null,`input_cost_per_audio_token` real DEFAULT null,`input_cost_per_audio_per_second` real DEFAULT null,`input_cost_per_second` real DEFAULT null,`input_cost_per_video_per_second` real DEFAULT null,`output_cost_per_audio_token` real DEFAULT null,`output_cost_per_video_per_second` real DEFAULT null,`output_cost_per_second` real DEFAULT null,`input_cost_per_token_voice_live` real DEFAULT null,`output_cost_per_token_voice_live` real DEFAULT null,`cache_read_input_token_cost_voice_live` real DEFAULT null,`input_cost_per_audio_token_voice_live` real DEFAULT null,`output_cost_per_audio_token_voice_live` real DEFAULT null,`input_cost_per_standard_speech_audio_token_voice_live` real DEFAULT null,`output_cost_per_standard_speech_audio_token_voice_live` real DEFAULT null,`input_cost_per_custom_speech_audio_token_voice_live` real DEFAULT null,`output_cost_per_custom_speech_audio_token_voice_live` real DEFAULT null,`output_cost_per_avatar_second` real DEFAULT null,`output_cost_per_custom_avatar_second` real DEFAULT null,`output_cost_per_video_per_second_480p` real DEFAULT null,`output_cost_per_video_per_second_720p` real DEFAULT null,`output_cost_per_video_per_second_1024p` real DEFAULT null,`output_cost_per_video_per_second_1080p` real DEFAULT null,`output_cost_per_video_per_second_4k` real DEFAULT null,`output_cost_per_video_token` real DEFAULT null,`search_context_cost_per_query` real DEFAULT null,`web_search_cost_per_request` real DEFAULT null,`input_cost_per_query` real DEFAULT null,`code_interpreter_cost_per_session` real DEFAULT null,`inference_geo_us_multiplier` real DEFAULT null,`cost_per_request` real DEFAULT null,`ocr_cost_per_page` real DEFAULT null,`annotation_cost_per_page` real DEFAULT null,`off_peak_cost_multiplier` real DEFAULT null,`peak_hours` text DEFAULT null,`additional_attributes` text);

CREATE TABLE `oauth_user_sessions` (`id` varchar(255),`mcp_client_id` varchar(255) NOT NULL,`oauth_config_id` varchar(255) NOT NULL,`state` varchar(255) NOT NULL,`redirect_uri` text,`code_verifier` text,`session_id` varchar(255),`virtual_key_id` varchar(255),`user_id` varchar(255),`flow_mode` varchar(20) NOT NULL DEFAULT "vk",`status` varchar(50) NOT NULL,`encryption_status` varchar(20) DEFAULT "plain_text",`expires_at` datetime NOT NULL,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE UNIQUE INDEX `idx_oauth_user_sessions_state` ON `oauth_user_sessions`(`state`);
CREATE UNIQUE INDEX `idx_model_provider_mode` ON `governance_model_pricing`(`model`,`provider`,`mode`);

CREATE TABLE IF NOT EXISTS "oauth_tokens"  (`id` varchar(255),`access_token` text NOT NULL,`refresh_token` text,`token_type` varchar(50) NOT NULL,`expires_at` datetime,`scopes` text,`last_refreshed_at` datetime,`encryption_status` varchar(20) DEFAULT "plain_text",`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));

CREATE TABLE IF NOT EXISTS "oauth_user_tokens"  (`id` varchar(255),`session_id` varchar(255),`virtual_key_id` varchar(255),`user_id` varchar(255),`mcp_client_id` varchar(255) NOT NULL,`auth_mode` varchar(20) NOT NULL,`status` varchar(20) NOT NULL DEFAULT "active",`oauth_config_id` varchar(255) NOT NULL,`access_token` text NOT NULL,`refresh_token` text,`token_type` varchar(50) NOT NULL,`expires_at` datetime,`scopes` text,`last_refreshed_at` datetime,`encryption_status` varchar(20) DEFAULT "plain_text",`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));

CREATE TABLE IF NOT EXISTS "config_client"  (`id` integer PRIMARY KEY AUTOINCREMENT,`drop_excess_requests` numeric DEFAULT false,`prometheus_labels_json` text,`allowed_origins_json` text,`allowed_headers_json` text,`header_filter_config_json` text,`object_storage_tags_json` text,`metadata_json` text,`initial_pool_size` integer DEFAULT 300,`enable_logging` numeric DEFAULT true,`disable_content_logging` numeric DEFAULT false,`retain_content_in_object_storage` numeric DEFAULT false,`disable_db_pings_in_health` numeric DEFAULT false,`dump_errors_in_console_logs` numeric DEFAULT false,`log_retention_days` integer DEFAULT 365,`enforce_auth_on_inference` numeric DEFAULT false,`enforce_governance_header` numeric,`enforce_scim_auth` numeric DEFAULT false,`dual_credential_conflict_behavior` varchar(20) NOT NULL DEFAULT "prefer_idp",`safeguards_classifier` text,`extra_fields_placement` varchar(20) NOT NULL DEFAULT "body",`entity_access_profile_mode` varchar(20) NOT NULL DEFAULT "union",`max_request_body_size_mb` integer DEFAULT 100,`mcp_agent_depth` integer DEFAULT 10,`mcp_tool_execution_timeout` integer DEFAULT 30,`mcp_code_mode_binding_level` text DEFAULT "server",`mcp_tool_sync_interval` integer DEFAULT 10,`mcp_max_protocol_version` varchar(20) DEFAULT "",`mcp_server_max_protocol_version` varchar(20) DEFAULT "",`mcp_disable_auto_tool_inject` numeric DEFAULT false,`mcp_max_instructions_per_client` integer DEFAULT 0,`mcp_max_instructions_total` integer DEFAULT 0,`mcp_enable_temp_token_auth` numeric DEFAULT false,`async_job_result_ttl` integer DEFAULT 3600,`required_headers_json` text,`logging_headers_json` text,`hide_deleted_virtual_keys_in_filters` numeric DEFAULT false,`delete_expired_virtual_keys` numeric DEFAULT false,`enforce_vk_object_ownership` numeric DEFAULT true,`skip_access_profile_user_virtual_key_creation` numeric DEFAULT false,`skip_access_profile_user_virtual_key_deletion` numeric DEFAULT false,`hidden_request_types_json` text,`usage_estimation_tokenizers_json` text,`routing_chain_max_depth` integer DEFAULT 10,`mcp_external_client_url` varchar(512),`mcp_client_metadata_url` varchar(512),`mcp_oauth_client_name` varchar(255),`mcp_oauth_client_uri` varchar(512),`mcp_oauth_logo_uri` varchar(512),`skills_external_client_url` varchar(512),`a2a_store_raw_request_response` numeric DEFAULT false,`a2_a_external_client_url` varchar(512),`whitelisted_routes_json` text,`allow_per_request_content_storage_override` numeric DEFAULT false,`allow_per_request_raw_override` numeric DEFAULT false,`vk_rotation_cooldown_ns` integer DEFAULT 0,`compat_convert_text_to_chat` numeric DEFAULT false,`compat_convert_chat_to_responses` numeric DEFAULT false,`compat_should_drop_params` numeric DEFAULT false,`compat_should_convert_params` numeric DEFAULT false,`compat_azure_deepseek` numeric DEFAULT false,`compat_force_reasoning_only_models_to_responses` numeric DEFAULT false,`compat_convert_decision_to_responses` numeric DEFAULT false,`mcp_openapi_max_spec_mb` integer DEFAULT 0,`bifrost_url` varchar(512),`bifrost_mcp_allow_writes` numeric,`mcp_server_auth_mode` varchar(20) NOT NULL DEFAULT "headers",`oauth2_server_config_json` text,`webhook_config_json` text,`mcp_code_mode_limits_json` text,`mcp_oauth_private_allowlist_json` text,`a2a_private_allowlist_json` text,`config_hash` varchar(255),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,enable_litellm_fallbacks BOOLEAN DEFAULT FALSE, allow_direct_keys BOOLEAN DEFAULT FALSE);
CREATE UNIQUE INDEX idx_oauth_user_tokens_user_mcp
						ON oauth_user_tokens (user_id, mcp_client_id)
						WHERE auth_mode = 'user' AND user_id IS NOT NULL AND user_id != '';
CREATE UNIQUE INDEX idx_oauth_user_tokens_vk_mcp
						ON oauth_user_tokens (virtual_key_id, mcp_client_id)
						WHERE auth_mode = 'vk' AND virtual_key_id IS NOT NULL AND virtual_key_id != '';
						ON oauth_user_tokens (status)
						WHERE status = 'orphaned'
				;
CREATE UNIQUE INDEX idx_oauth_user_tokens_session_mcp
						ON oauth_user_tokens (session_id, mcp_client_id)
						WHERE auth_mode = 'session' AND session_id IS NOT NULL AND session_id != ''
				;

CREATE TABLE `feature_flags` (`id` varchar(255),`enabled` numeric NOT NULL,`updated_at` integer NOT NULL,PRIMARY KEY (`id`));

CREATE TABLE `temp_tokens` (`id` varchar(255),`token` text NOT NULL,`token_hash` varchar(64),`scope` varchar(64) NOT NULL,`resource_id` text,`expires_at` datetime NOT NULL,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,`encryption_status` varchar(20) DEFAULT "plain_text",PRIMARY KEY (`id`));
CREATE UNIQUE INDEX `idx_temp_token_hash` ON `temp_tokens`(`token_hash`);

CREATE TABLE `mcp_per_user_header_credentials` (`id` varchar(255),`session_id` varchar(255),`virtual_key_id` varchar(255),`user_id` varchar(255),`mcp_client_id` varchar(255) NOT NULL,`auth_mode` varchar(20) NOT NULL,`status` varchar(20) NOT NULL DEFAULT "active",`headers_json` text NOT NULL,`encryption_status` varchar(20) DEFAULT "plain_text",`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`),CONSTRAINT `fk_mcp_per_user_header_credentials_mcp_client` FOREIGN KEY (`mcp_client_id`) REFERENCES `config_mcp_clients`(`client_id`),CONSTRAINT `fk_mcp_per_user_header_credentials_virtual_key` FOREIGN KEY (`virtual_key_id`) REFERENCES `governance_virtual_keys`(`id`));
CREATE UNIQUE INDEX idx_mcp_per_user_header_credentials_user_mcp
					ON mcp_per_user_header_credentials (user_id, mcp_client_id)
					WHERE auth_mode = 'user' AND user_id IS NOT NULL AND user_id != '';
CREATE UNIQUE INDEX idx_mcp_per_user_header_credentials_vk_mcp
					ON mcp_per_user_header_credentials (virtual_key_id, mcp_client_id)
					WHERE auth_mode = 'vk' AND virtual_key_id IS NOT NULL AND virtual_key_id != '';
CREATE UNIQUE INDEX idx_mcp_per_user_header_credentials_session_mcp
					ON mcp_per_user_header_credentials (session_id, mcp_client_id)
					WHERE auth_mode = 'session' AND session_id IS NOT NULL AND session_id != '';
					ON mcp_per_user_header_credentials (status)
					WHERE status = 'orphaned';
					ON mcp_per_user_header_credentials (mcp_client_id)
					WHERE status = 'needs_update';

CREATE TABLE `mcp_per_user_header_flows` (`id` varchar(255),`mcp_client_id` varchar(255) NOT NULL,`session_id` varchar(255),`virtual_key_id` varchar(255),`user_id` varchar(255),`flow_mode` varchar(20) NOT NULL DEFAULT "vk",`status` varchar(50) NOT NULL,`expires_at` datetime NOT NULL,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`),CONSTRAINT `fk_mcp_per_user_header_flows_mcp_client` FOREIGN KEY (`mcp_client_id`) REFERENCES `config_mcp_clients`(`client_id`),CONSTRAINT `fk_mcp_per_user_header_flows_virtual_key` FOREIGN KEY (`virtual_key_id`) REFERENCES `governance_virtual_keys`(`id`));

CREATE TABLE IF NOT EXISTS "governance_budgets"  (`id` varchar(255),`max_limit` real NOT NULL,`reset_duration` varchar(50) NOT NULL,`last_reset` datetime,`current_usage` real DEFAULT 0,`usage_reset_epoch` bigint NOT NULL DEFAULT 0,`override_amount` real NOT NULL DEFAULT 0,`override_mode` varchar(20) NOT NULL DEFAULT "",`override_cycles_remaining` integer NOT NULL DEFAULT 0,`override_cycles_total` integer NOT NULL DEFAULT 0,`override_anchor_reset` datetime,`reset_config_json` text,`team_id` varchar(255),`virtual_key_id` varchar(255),`provider_config_id` integer,`model_config_id` varchar(255),`customer_id` varchar(255),`business_unit_id` varchar(255),`config_hash` varchar(255),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`),CONSTRAINT `fk_governance_virtual_keys_budgets` FOREIGN KEY (`virtual_key_id`) REFERENCES `governance_virtual_keys`(`id`) ON DELETE CASCADE,CONSTRAINT `fk_governance_virtual_key_provider_configs_budgets` FOREIGN KEY (`provider_config_id`) REFERENCES `governance_virtual_key_provider_configs`(`id`) ON DELETE CASCADE,CONSTRAINT `fk_governance_teams_budgets` FOREIGN KEY (`team_id`) REFERENCES `governance_teams`(`id`) ON DELETE CASCADE,CONSTRAINT `fk_governance_customers_budgets` FOREIGN KEY (`customer_id`) REFERENCES `governance_customers`(`id`) ON DELETE CASCADE,CONSTRAINT `fk_governance_model_configs_budgets` FOREIGN KEY (`model_config_id`) REFERENCES `governance_model_configs`(`id`) ON DELETE CASCADE);

CREATE TABLE `mcp_library` (`id` integer PRIMARY KEY AUTOINCREMENT,`slug` varchar(255) NOT NULL,`name` varchar(255) NOT NULL,`description` text,`category` varchar(100),`connection_type` varchar(20) NOT NULL,`connection_url` text,`stdio_config` text DEFAULT null,`auth_type` varchar(20) DEFAULT "none",`required_header_keys` text DEFAULT null,`icon_url` text,`docs_url` text,`publisher` varchar(255),`tags` text DEFAULT null,`metadata` text DEFAULT null,`source` varchar(20) NOT NULL DEFAULT "remote",`deleted_at` datetime DEFAULT null,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL);
CREATE UNIQUE INDEX `idx_mcp_library_slug` ON `mcp_library`(`slug`);

CREATE TABLE `skills` (`id` varchar(36),`name` varchar(64) NOT NULL,`description` varchar(1024) NOT NULL,`license` text,`compatibility` varchar(500),`metadata` json,`extra_frontmatter` json,`allowed_tools` text,`skill_md_body` text NOT NULL,`latest_version` varchar(100) NOT NULL,`created_by` varchar(255),`config_hash` varchar(64),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE UNIQUE INDEX `idx_skills_name` ON `skills`(`name`);

CREATE TABLE `skill_versions` (`id` varchar(36),`skill_id` varchar(36) NOT NULL,`version` varchar(100) NOT NULL,`skill_md_body` text NOT NULL,`frontmatter_snapshot` json,`created_by` varchar(255),`created_at` datetime NOT NULL,PRIMARY KEY (`id`),CONSTRAINT `fk_skills_versions` FOREIGN KEY (`skill_id`) REFERENCES `skills`(`id`) ON DELETE CASCADE);
CREATE UNIQUE INDEX `idx_skill_version` ON `skill_versions`(`skill_id`,`version`);

CREATE TABLE `skill_file_blobs` (`id` varchar(36),`data` blob NOT NULL,`created_at` datetime NOT NULL,PRIMARY KEY (`id`));

CREATE TABLE `skill_files` (`id` varchar(36),`skill_version_id` varchar(36) NOT NULL,`path` varchar(1024) NOT NULL,`source_type` varchar(32) NOT NULL,`source_url` text,`storage_key` text,`blob_id` varchar(36),`mime_type` varchar(255),`file_size_bytes` integer NOT NULL DEFAULT 0,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`),CONSTRAINT `fk_skill_files_blob` FOREIGN KEY (`blob_id`) REFERENCES `skill_file_blobs`(`id`) ON DELETE SET NULL,CONSTRAINT `fk_skill_versions_files` FOREIGN KEY (`skill_version_id`) REFERENCES `skill_versions`(`id`) ON DELETE CASCADE);
CREATE UNIQUE INDEX `idx_skill_file_path` ON `skill_files`(`skill_version_id`,`path`);

CREATE TABLE `oauth2_clients` (`id` varchar(255),`client_id` varchar(255) NOT NULL,`client_name` text,`redirect_uris_json` text NOT NULL,`grant_types_json` text NOT NULL,`scope` text,`created_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE UNIQUE INDEX `idx_oauth2_clients_client_id` ON `oauth2_clients`(`client_id`);

CREATE TABLE `oauth2_authorize_requests` (`id` varchar(255),`client_id` text NOT NULL,`redirect_uri` text NOT NULL,`state` text NOT NULL,`scope` text,`resource` text NOT NULL,`code_challenge` varchar(512) NOT NULL,`code_challenge_method` varchar(10) NOT NULL,`status` varchar(20) NOT NULL,`bf_mode` varchar(20),`bf_sub` varchar(255),`code_hash` varchar(255),`device_code_hash` varchar(255),`user_code_hash` varchar(255),`expires_at` datetime NOT NULL,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE UNIQUE INDEX `idx_oauth2_authorize_requests_user_code_hash` ON `oauth2_authorize_requests`(`user_code_hash`);
CREATE UNIQUE INDEX `idx_oauth2_authorize_requests_device_code_hash` ON `oauth2_authorize_requests`(`device_code_hash`);
CREATE UNIQUE INDEX `idx_oauth2_authorize_requests_code_hash` ON `oauth2_authorize_requests`(`code_hash`);

CREATE TABLE `oauth2_refresh_tokens` (`id` varchar(255),`token_hash` varchar(255) NOT NULL,`family_id` varchar(255) NOT NULL,`client_id` text NOT NULL,`bf_mode` varchar(20) NOT NULL,`bf_sub` varchar(255) NOT NULL,`scope` text,`resource` text NOT NULL,`client_display_name` text,`revoked_at` datetime,`last_used_at` datetime,`created_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE UNIQUE INDEX `idx_oauth2_refresh_tokens_token_hash` ON `oauth2_refresh_tokens`(`token_hash`);

CREATE TABLE sidekiq (
						id                  TEXT PRIMARY KEY,
						kind                TEXT NOT NULL,
						status              TEXT NOT NULL DEFAULT 'pending',
						runner_id           TEXT,
						metadata            TEXT DEFAULT '{}',
						attempts            INTEGER NOT NULL DEFAULT 0,
						last_error          TEXT,
						created_at          DATETIME NOT NULL,
						updated_at          DATETIME NOT NULL,
						started_at          DATETIME,
						created_by_user_id  VARCHAR(255),
						completed_at        DATETIME
					, `partitioning_key` text);

CREATE TABLE `config_webhook_endpoints` (`id` varchar(36),`name` varchar(255) NOT NULL,`url` text NOT NULL,`secret` text,`events_json` text,`headers_json` text,`include_response` numeric DEFAULT false,`allow_private_network` numeric DEFAULT false,`max_retries` integer DEFAULT 0,`retry_backoff_initial_seconds` integer DEFAULT 0,`retry_backoff_max_seconds` integer DEFAULT 0,`attempt_timeout_seconds` integer DEFAULT 0,`max_response_payload_kbs` integer DEFAULT 0,`max_concurrent_deliveries` integer DEFAULT 0,`disabled` numeric DEFAULT false,`consecutive_failures` integer DEFAULT 0,`last_success_at` datetime,`last_failure_at` datetime,`config_hash` varchar(255),`encryption_status` varchar(20) DEFAULT "plain_text",`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE UNIQUE INDEX `idx_config_webhook_endpoints_name` ON `config_webhook_endpoints`(`name`);

CREATE TABLE `webhook_jobs` (`id` varchar(36),`endpoint_id` varchar(36) NOT NULL,`async_job_id` varchar(255) NOT NULL,`event` varchar(255) NOT NULL,`attempt_count` integer NOT NULL DEFAULT 0,`next_attempt_at` datetime NOT NULL,`claimed_by` varchar(255) NOT NULL DEFAULT "",`claimed_until` datetime,`created_at` datetime NOT NULL,PRIMARY KEY (`id`));

CREATE TABLE `mcp_oauth_tokens` (`id` varchar(255),`auth_mode` varchar(20) NOT NULL,`mcp_client_id` varchar(255),`oauth_config_id` varchar(255),`session_id` varchar(255),`virtual_key_id` varchar(255),`user_id` varchar(255),`status` varchar(20) NOT NULL DEFAULT "active",`status_reason` text,`access_token` text NOT NULL,`refresh_token` text,`token_type` varchar(50) NOT NULL,`expires_at` datetime,`scopes` text,`last_refreshed_at` datetime,`encryption_status` varchar(20) DEFAULT "plain_text",`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE UNIQUE INDEX idx_mcp_oauth_tokens_shared_mcp
					ON mcp_oauth_tokens (mcp_client_id)
					WHERE auth_mode = 'shared' AND mcp_client_id IS NOT NULL AND mcp_client_id != '';
CREATE UNIQUE INDEX idx_mcp_oauth_tokens_user_mcp
					ON mcp_oauth_tokens (user_id, mcp_client_id)
					WHERE auth_mode = 'user' AND user_id IS NOT NULL AND user_id != '';
CREATE UNIQUE INDEX idx_mcp_oauth_tokens_vk_mcp
					ON mcp_oauth_tokens (virtual_key_id, mcp_client_id)
					WHERE auth_mode = 'vk' AND virtual_key_id IS NOT NULL AND virtual_key_id != '';
CREATE UNIQUE INDEX idx_mcp_oauth_tokens_session_mcp
					ON mcp_oauth_tokens (session_id, mcp_client_id)
					WHERE auth_mode = 'session' AND session_id IS NOT NULL AND session_id != '';

CREATE TABLE `mcp_oauth_flows` (`id` varchar(255),`mcp_client_id` varchar(255) NOT NULL,`oauth_config_id` varchar(255) NOT NULL,`state` varchar(255) NOT NULL,`redirect_uri` text,`code_verifier` text,`session_id` varchar(255),`virtual_key_id` varchar(255),`user_id` varchar(255),`flow_mode` varchar(20) NOT NULL DEFAULT "vk",`status` varchar(50) NOT NULL,`encryption_status` varchar(20) DEFAULT "plain_text",`expires_at` datetime NOT NULL,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,`issuer` text,`iss_parameter_supported` numeric DEFAULT false,`origin` varchar(32) NOT NULL DEFAULT "",`browser_binding_hash` varchar(64),PRIMARY KEY (`id`));
CREATE UNIQUE INDEX `idx_mcp_oauth_flows_state` ON `mcp_oauth_flows`(`state`);
CREATE UNIQUE INDEX idx_mcp_oauth_tokens_admin_mcp
					ON mcp_oauth_tokens (mcp_client_id)
					WHERE auth_mode = 'admin' AND mcp_client_id IS NOT NULL AND mcp_client_id != '';
CREATE UNIQUE INDEX idx_mcp_per_user_header_credentials_admin_mcp
					ON mcp_per_user_header_credentials (mcp_client_id)
					WHERE auth_mode = 'admin' AND mcp_client_id IS NOT NULL AND mcp_client_id != '';

CREATE TABLE `notifications` (`id` varchar(36),`audience` varchar(16) NOT NULL,`role_ids` text,`severity` varchar(16) NOT NULL,`title` varchar(160) NOT NULL,`message` text NOT NULL,`action_label` varchar(64),`action_path` varchar(2048),`subject_type` varchar(64),`subject_id` varchar(255),`resolved_at` datetime,`resolution` varchar(512),`created_at` datetime NOT NULL,`expires_at` datetime NOT NULL,PRIMARY KEY (`id`));

CREATE TABLE batch_jobs (
						id                       TEXT PRIMARY KEY,
						provider                 TEXT NOT NULL,
						batch_id                 TEXT NOT NULL,
						model                    TEXT,
						endpoint                 TEXT,
						provider_status          TEXT,
						input_file_id            TEXT,
						output_file_id           TEXT,
						error_file_id            TEXT,
						results_url              TEXT,
						next_check_at            DATETIME,
						poll_attempts            INTEGER NOT NULL DEFAULT 0,
						accounting_status        TEXT NOT NULL,
						runner_id                TEXT,
						claimed_at               DATETIME,
						unpriceable_reason       TEXT,
						last_error               TEXT,
						aggregate_log_written_at DATETIME,
						governance_reported_at   DATETIME,
						selected_key_id          TEXT,
						virtual_key_id           TEXT,
						budget_ids               TEXT,
						rate_limit_ids           TEXT,
						created_at               DATETIME NOT NULL,
						updated_at               DATETIME NOT NULL
					, `user_id` varchar(255), `team_id` varchar(255), `customer_id` varchar(255), `source_log_id` varchar(255), kind VARCHAR(50) NOT NULL DEFAULT 'batch', params TEXT);

CREATE TABLE `enterprise_mcp_tool_groups` (`id` integer PRIMARY KEY AUTOINCREMENT,`name` varchar(255) NOT NULL,`endpoint_slug` varchar(255),`description` text,`enabled` numeric NOT NULL DEFAULT true,`tools` text,`config_hash` varchar(255),`config_issues` text,`created_by_user_id` varchar(255),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL);
CREATE UNIQUE INDEX `idx_enterprise_mcp_tool_groups_endpoint_slug` ON `enterprise_mcp_tool_groups`(`endpoint_slug`);
CREATE UNIQUE INDEX `idx_enterprise_mcp_tool_groups_name` ON `enterprise_mcp_tool_groups`(`name`);

CREATE TABLE `enterprise_mcp_tool_group_virtual_keys` (`id` integer PRIMARY KEY AUTOINCREMENT,`tool_group_id` integer NOT NULL,`virtual_key_id` varchar(255) NOT NULL,CONSTRAINT `fk_enterprise_mcp_tool_group_virtual_keys_virtual_mcp` FOREIGN KEY (`tool_group_id`) REFERENCES `enterprise_mcp_tool_groups`(`id`) ON DELETE CASCADE ON UPDATE CASCADE,CONSTRAINT `fk_enterprise_mcp_tool_group_virtual_keys_virtual_key` FOREIGN KEY (`virtual_key_id`) REFERENCES `governance_virtual_keys`(`id`) ON DELETE CASCADE);
CREATE UNIQUE INDEX `idx_tool_group_virtual_key` ON `enterprise_mcp_tool_group_virtual_keys`(`tool_group_id`,`virtual_key_id`);
CREATE UNIQUE INDEX idx_batch_jobs_identity_v2 ON batch_jobs (provider, kind, batch_id);

CREATE TABLE `warp_config` (`id` integer PRIMARY KEY AUTOINCREMENT,`enabled` numeric DEFAULT false,`provider` varchar(64),`model` varchar(255),`api_key_id` varchar(255),`virtual_key_id` varchar(255) DEFAULT "",`additional_models` text,`max_iterations` integer DEFAULT 0,`request_timeout_seconds` integer DEFAULT 0,`history_retention_days` integer DEFAULT 0,`system_prompt_suffix` text,`temperature` real DEFAULT null,`reasoning_effort` varchar(32) DEFAULT "",`embedding_provider` varchar(64) DEFAULT "",`embedding_model` varchar(255) DEFAULT "",`embedding_api_key_id` varchar(255) DEFAULT "",`embedding_dimension` integer DEFAULT 0,`log_vector_store_namespace` varchar(255) DEFAULT "",`semantic_search_threshold` real DEFAULT 0,`semantic_search_limit` integer DEFAULT 0,`topic_discovery_min_requests` integer DEFAULT 0,`management_writes` text,`retired_log_vector_store_namespaces` text,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL);

CREATE TABLE `config_agent_registrations` (`name` varchar(255),`agent_card_url` text NOT NULL,`enabled` numeric NOT NULL DEFAULT true,`allow_by_default` numeric NOT NULL DEFAULT false,`forward_accepted_credential` numeric NOT NULL DEFAULT false,`forward_accepted_credential_overrides_auth` numeric NOT NULL DEFAULT false,`discovery_auth` text,`credential_origins` text,`require_public_target` numeric NOT NULL DEFAULT false,`runtime_auth` text,`encryption_status` varchar(20) DEFAULT "plain_text",`config_hash` varchar(255),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`name`));

CREATE TABLE `governance_virtual_key_agent_grants` (`virtual_key_id` varchar(255) NOT NULL,`agent_name` varchar(255) NOT NULL,`created_at` datetime NOT NULL,PRIMARY KEY (`virtual_key_id`,`agent_name`),CONSTRAINT `fk_governance_virtual_key_agent_grants_agent_registration` FOREIGN KEY (`agent_name`) REFERENCES `config_agent_registrations`(`name`) ON DELETE CASCADE,CONSTRAINT `fk_governance_virtual_keys_agent_grants` FOREIGN KEY (`virtual_key_id`) REFERENCES `governance_virtual_keys`(`id`) ON DELETE CASCADE);

CREATE TABLE `config_agent_push_configs` (`agent_name` varchar(255) NOT NULL,`task_id` varchar(255) NOT NULL,`config_id` varchar(255) NOT NULL,`url` text NOT NULL,`tenant` varchar(255),`token` text,`auth_scheme` varchar(64),`auth_credentials` text,`ingress_token_hash` varchar(64) NOT NULL,`encryption_status` varchar(20) DEFAULT "plain_text",`secret_storage` varchar(16),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`agent_name`,`task_id`,`config_id`),CONSTRAINT `fk_config_agent_push_configs_agent_registration` FOREIGN KEY (`agent_name`) REFERENCES `config_agent_registrations`(`name`) ON DELETE CASCADE);

CREATE TABLE `config_agent_push_deliveries` (`id` varchar(64),`agent_name` varchar(255) NOT NULL,`task_id` varchar(255) NOT NULL,`config_id` varchar(255) NOT NULL,`payload` text NOT NULL,`status` varchar(16) NOT NULL,`attempts` integer NOT NULL DEFAULT 0,`next_attempt_at` datetime NOT NULL,`last_error` text,`claimed_by` varchar(255),`claimed_until` datetime,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`),CONSTRAINT `fk_config_agent_push_deliveries_agent_registration` FOREIGN KEY (`agent_name`) REFERENCES `config_agent_registrations`(`name`) ON DELETE CASCADE);

CREATE TABLE `provider_objects` (`id` varchar(768),`kind` varchar(50) NOT NULL,`provider` varchar(255) NOT NULL,`object_id` varchar(512) NOT NULL,`virtual_key_id` varchar(255) NOT NULL,`created_at` datetime NOT NULL,PRIMARY KEY (`id`));

CREATE TABLE `rss_feeds` (`id` integer PRIMARY KEY AUTOINCREMENT,`slug` varchar(64) NOT NULL,`name` varchar(120) NOT NULL,`url` varchar(2048) NOT NULL,`icon` varchar(64),`icon_url` text,`source` varchar(16) NOT NULL DEFAULT "custom",`enabled` numeric NOT NULL DEFAULT false,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL);
CREATE UNIQUE INDEX `idx_rss_feeds_slug` ON `rss_feeds`(`slug`);

CREATE TABLE `config_relays` (`name` varchar(64),`description` text,`config_json` text NOT NULL,`credential_value` text,`aws_access_key` text,`aws_secret_key` text,`aws_session_token` text,`aws_region` text,`aws_role_arn` text,`aws_external_id` text,`aws_session_name` text,`has_aws_credential` numeric DEFAULT false,`extra_headers_json` text,`proxy_type` varchar(32),`proxy_url` text,`proxy_username` text,`proxy_password` text,`proxy_ca_cert_pem` text,`encryption_status` varchar(20) DEFAULT "plain_text",`config_hash` varchar(255),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`name`));

CREATE TABLE `governance_virtual_key_relay_grants` (`virtual_key_id` varchar(255) NOT NULL,`relay_name` varchar(64) NOT NULL,`routes` text,`created_at` datetime NOT NULL,PRIMARY KEY (`virtual_key_id`,`relay_name`),CONSTRAINT `fk_governance_virtual_key_relay_grants_endpoint` FOREIGN KEY (`relay_name`) REFERENCES `config_relays`(`name`) ON DELETE CASCADE,CONSTRAINT `fk_governance_virtual_keys_relay_configs` FOREIGN KEY (`virtual_key_id`) REFERENCES `governance_virtual_keys`(`id`) ON DELETE CASCADE);

CREATE TABLE `mcp_per_user_discoveries` (`id` varchar(255),`virtual_key_id` varchar(255),`user_id` varchar(255),`mcp_client_id` varchar(255) NOT NULL,`auth_mode` varchar(20) NOT NULL,`tools_json` text NOT NULL,`instructions` text,`tool_details_json` text,`resources_json` text,`resource_templates_json` text,`prompts_json` text,`discovery_hash` varchar(64) NOT NULL,`tool_count` integer NOT NULL DEFAULT 0,`prompt_count` integer NOT NULL DEFAULT 0,`resource_count` integer NOT NULL DEFAULT 0,`discovered_at` datetime NOT NULL,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE UNIQUE INDEX idx_mcp_per_user_discoveries_user_mcp
					ON mcp_per_user_discoveries (user_id, mcp_client_id)
					WHERE auth_mode = 'user' AND user_id IS NOT NULL AND user_id != '';
CREATE UNIQUE INDEX idx_mcp_per_user_discoveries_vk_mcp
					ON mcp_per_user_discoveries (virtual_key_id, mcp_client_id)
					WHERE auth_mode = 'vk' AND virtual_key_id IS NOT NULL AND virtual_key_id != '';
				ON mcp_per_user_discoveries (mcp_client_id, discovery_hash);

CREATE TABLE `governance_datasheet_overrides` (`id` varchar(255),`provider` varchar(50) NOT NULL,`model` varchar(255) NOT NULL,`mode` varchar(50) NOT NULL DEFAULT "",`is_custom` numeric NOT NULL DEFAULT false,`pricing_patch_json` text,`params_patch_json` text,`baseline_json` text,`config_hash` varchar(255),`pricing_claim` varchar(400),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE UNIQUE INDEX `idx_datasheet_override_pricing_claim` ON `governance_datasheet_overrides`(`pricing_claim`);
CREATE UNIQUE INDEX `idx_datasheet_override_target` ON `governance_datasheet_overrides`(`provider`,`model`,`mode`);

CREATE TABLE `model_routing_suggestion_schedules` (`router_id` varchar(64),`schedule_hash` varchar(64) NOT NULL,`next_run_at` datetime NOT NULL,`last_run_at` datetime,`last_run_id` varchar(36) NOT NULL DEFAULT "",`version` integer NOT NULL DEFAULT 0,`updated_at` datetime NOT NULL,PRIMARY KEY (`router_id`));

CREATE TABLE `model_routers` (`id` varchar(64),`name` varchar(255) NOT NULL,`description` text,`classifier` varchar(20) NOT NULL,`enabled` numeric NOT NULL DEFAULT false,`scope` varchar(50) NOT NULL DEFAULT "global",`scope_id` varchar(255),`cel_expression` text,`query` text,`priority` integer NOT NULL DEFAULT 0,`simple_medium_boundary` real,`medium_complex_boundary` real,`simple_phrases_json` text,`medium_phrases_json` text,`complex_phrases_json` text,`semantic_provider` varchar(255),`semantic_embedding_model` varchar(255),`semantic_timeout_ns` integer,`semantic_min_similarity` real,`semantic_message_history_count` integer,`semantic_count_toward_budgets` numeric,`semantic_vector_store` varchar(50),`semantic_fallback` varchar(20),`decision_provider` varchar(255),`decision_model` varchar(255),`decision_previous_message_count` integer,`decision_timeout_ns` integer,`decision_min_confidence` real,`decision_criteria_json` text,`llm_provider` varchar(255),`llm_model` varchar(255),`llm_timeout_ns` integer,`llm_prompt` text,`llm_message_history_count` integer,`llm_count_toward_budgets` numeric,`session_enabled` numeric,`suggestions_enabled` numeric,`suggestions_sample_rate` real,`suggestions_lookback_days` integer,`suggestions_max_clustered_requests` integer,`suggestions_min_cluster_requests` integer,`suggestions_provider` varchar(255),`suggestions_model` varchar(255),`suggestions_instructions` text,`suggestions_schedule_every` varchar(16),`suggestions_schedule_start_at` datetime,`suggestions_tier_classifier` varchar(16),`suggestions_tier_provider` varchar(255),`suggestions_tier_model` varchar(255),`suggestions_tier_instructions` text,`suggestions_tier_prompt` text,`suggestions_tier_criteria_json` text,`config_hashes_json` text,`config_hash` varchar(255),`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE UNIQUE INDEX `idx_model_router_name` ON `model_routers`(`name`);

CREATE TABLE `model_router_targets` (`router_id` varchar(64) NOT NULL,`tier` varchar(20) NOT NULL,`provider` varchar(255),`model` varchar(255),`key_id` varchar(255),`weight` real NOT NULL DEFAULT 1,`fallbacks` text);
CREATE UNIQUE INDEX `idx_model_router_target_config` ON `model_router_targets`(`router_id`,`tier`,`provider`,`model`,`key_id`);

CREATE TABLE `config_relay_routes` (`relay_name` varchar(64) NOT NULL,`id` varchar(64) NOT NULL,`method` varchar(16) NOT NULL,`path` text NOT NULL,`headers` text,`enabled` numeric,`billable` numeric,`stream` numeric,`usage` text,`job` text,`body_overrides` text,`inherit_body_overrides` numeric,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`relay_name`,`id`),CONSTRAINT `fk_config_relay_routes_relay` FOREIGN KEY (`relay_name`) REFERENCES `config_relays`(`name`) ON DELETE CASCADE);

-- Part 1b: SQLite indexes
CREATE INDEX `idx_config_hashes_updated_at` ON `config_hashes`(`updated_at`);
CREATE INDEX `idx_config_hashes_created_at` ON `config_hashes`(`created_at`);
CREATE INDEX `idx_governance_rate_limits_updated_at` ON `governance_rate_limits`(`updated_at`);
CREATE INDEX `idx_governance_rate_limits_created_at` ON `governance_rate_limits`(`created_at`);
CREATE INDEX `idx_governance_rate_limits_request_last_reset` ON `governance_rate_limits`(`request_last_reset`);
CREATE INDEX `idx_governance_rate_limits_token_last_reset` ON `governance_rate_limits`(`token_last_reset`);
CREATE INDEX `idx_provider_rate_limit` ON `config_providers`(`rate_limit_id`);
CREATE INDEX `idx_provider_budget` ON `config_providers`(`budget_id`);
CREATE INDEX `idx_config_providers_updated_at` ON `config_providers`(`updated_at`);
CREATE INDEX `idx_config_providers_created_at` ON `config_providers`(`created_at`);
CREATE INDEX `idx_config_keys_updated_at` ON `config_keys`(`updated_at`);
CREATE INDEX `idx_config_keys_created_at` ON `config_keys`(`created_at`);
CREATE INDEX `idx_config_keys_provider` ON `config_keys`(`provider`);
CREATE INDEX `idx_config_keys_provider_id` ON `config_keys`(`provider_id`);
CREATE INDEX `idx_config_models_provider_id` ON `config_models`(`provider_id`);
CREATE INDEX `idx_oauth_configs_updated_at` ON `oauth_configs`(`updated_at`);
CREATE INDEX `idx_oauth_configs_created_at` ON `oauth_configs`(`created_at`);
CREATE INDEX `idx_oauth_configs_status` ON `oauth_configs`(`status`);
CREATE INDEX `idx_config_mcp_clients_updated_at` ON `config_mcp_clients`(`updated_at`);
CREATE INDEX `idx_config_mcp_clients_created_at` ON `config_mcp_clients`(`created_at`);
CREATE INDEX `idx_config_mcp_clients_oauth_config_id` ON `config_mcp_clients`(`oauth_config_id`);
CREATE INDEX `idx_config_env_keys_created_at` ON `config_env_keys`(`created_at`);
CREATE INDEX `idx_config_env_keys_key_id` ON `config_env_keys`(`key_id`);
CREATE INDEX `idx_config_env_keys_provider` ON `config_env_keys`(`provider`);
CREATE INDEX `idx_config_env_keys_env_var` ON `config_env_keys`(`env_var`);
CREATE INDEX `idx_config_vector_store_updated_at` ON `config_vector_store`(`updated_at`);
CREATE INDEX `idx_config_vector_store_created_at` ON `config_vector_store`(`created_at`);
CREATE INDEX `idx_config_log_store_updated_at` ON `config_log_store`(`updated_at`);
CREATE INDEX `idx_config_log_store_created_at` ON `config_log_store`(`created_at`);
CREATE INDEX `idx_governance_customers_updated_at` ON `governance_customers`(`updated_at`);
CREATE INDEX `idx_governance_customers_created_at` ON `governance_customers`(`created_at`);
CREATE INDEX `idx_governance_customers_rate_limit_id` ON `governance_customers`(`rate_limit_id`);
CREATE INDEX `idx_governance_teams_updated_at` ON `governance_teams`(`updated_at`);
CREATE INDEX `idx_governance_teams_created_at` ON `governance_teams`(`created_at`);
CREATE INDEX `idx_governance_teams_rate_limit_id` ON `governance_teams`(`rate_limit_id`);
CREATE INDEX `idx_governance_teams_customer_id` ON `governance_teams`(`customer_id`);
CREATE INDEX `idx_governance_virtual_keys_updated_at` ON `governance_virtual_keys`(`updated_at`);
CREATE INDEX `idx_governance_virtual_keys_created_at` ON `governance_virtual_keys`(`created_at`);
CREATE INDEX `idx_virtual_key_created_by` ON `governance_virtual_keys`(`created_by_user_id`);
CREATE INDEX `idx_virtual_key_previous_value_hash` ON `governance_virtual_keys`(`previous_value_hash`);
CREATE INDEX `idx_governance_virtual_keys_rate_limit_id` ON `governance_virtual_keys`(`rate_limit_id`);
CREATE INDEX `idx_governance_virtual_keys_business_unit_id` ON `governance_virtual_keys`(`business_unit_id`);
CREATE INDEX `idx_governance_virtual_keys_customer_id` ON `governance_virtual_keys`(`customer_id`);
CREATE INDEX `idx_governance_virtual_keys_team_id` ON `governance_virtual_keys`(`team_id`);
CREATE INDEX `idx_virtual_keys_created_at_id` ON `governance_virtual_keys`(`created_at`,`id`);
CREATE INDEX `idx_governance_pricing_overrides_updated_at` ON `governance_pricing_overrides`(`updated_at`);
CREATE INDEX `idx_governance_pricing_overrides_created_at` ON `governance_pricing_overrides`(`created_at`);
CREATE INDEX `idx_pricing_override_match` ON `governance_pricing_overrides`(`match_type`);
CREATE INDEX `idx_config_plugins_updated_at` ON `config_plugins`(`updated_at`);
CREATE INDEX `idx_config_plugins_created_at` ON `config_plugins`(`created_at`);
CREATE INDEX `idx_governance_virtual_key_provider_configs_rate_limit_id` ON `governance_virtual_key_provider_configs`(`rate_limit_id`);
CREATE INDEX `idx_vk_provider_configs_provider` ON `governance_virtual_key_provider_configs`(`provider`);
CREATE INDEX `idx_vk_provider_configs_virtual_key_id` ON `governance_virtual_key_provider_configs`(`virtual_key_id`);
CREATE INDEX `idx_vk_mcp_configs_mcp_client_id` ON `governance_virtual_key_mcp_configs`(`mcp_client_id`);
CREATE INDEX idx_provider_config_rate_limit ON governance_virtual_key_provider_configs (rate_limit_id);
CREATE INDEX `idx_sessions_updated_at` ON `sessions`(`updated_at`);
CREATE INDEX `idx_sessions_created_at` ON `sessions`(`created_at`);
CREATE INDEX `idx_sessions_expires_at` ON `sessions`(`expires_at`);
CREATE INDEX `idx_vkpc_keys_table_key_id` ON `governance_virtual_key_provider_config_keys`(`table_key_id`);
CREATE INDEX idx_distributed_locks_expires_at ON distributed_locks (expires_at);
CREATE INDEX `idx_governance_model_configs_updated_at` ON `governance_model_configs`(`updated_at`);
CREATE INDEX `idx_governance_model_configs_created_at` ON `governance_model_configs`(`created_at`);
CREATE INDEX `idx_model_config_rate_limit` ON `governance_model_configs`(`rate_limit_id`);
CREATE INDEX `idx_model_config_budget` ON `governance_model_configs`(`budget_id`);
CREATE INDEX `idx_routing_rules_updated_at` ON `routing_rules`(`updated_at`);
CREATE INDEX `idx_routing_rules_created_at` ON `routing_rules`(`created_at`);
CREATE INDEX `idx_routing_rules_priority` ON `routing_rules`(`priority`);
CREATE INDEX `idx_routing_targets_rule_id` ON `routing_targets`(`rule_id`);
CREATE INDEX `idx_prompts_folder_id` ON `prompts`(`folder_id`);
CREATE INDEX `idx_prompt_versions_prompt_id` ON `prompt_versions`(`prompt_id`);
CREATE INDEX `idx_prompt_version_messages_version_id` ON `prompt_version_messages`(`version_id`);
CREATE INDEX `idx_prompt_version_messages_prompt_id` ON `prompt_version_messages`(`prompt_id`);
CREATE INDEX `idx_prompt_sessions_version_id` ON `prompt_sessions`(`version_id`);
CREATE INDEX `idx_prompt_sessions_prompt_id` ON `prompt_sessions`(`prompt_id`);
CREATE INDEX `idx_prompt_session_messages_session_id` ON `prompt_session_messages`(`session_id`);
CREATE INDEX `idx_prompt_session_messages_prompt_id` ON `prompt_session_messages`(`prompt_id`);
CREATE INDEX `idx_oauth_user_sessions_updated_at` ON `oauth_user_sessions`(`updated_at`);
CREATE INDEX `idx_oauth_user_sessions_created_at` ON `oauth_user_sessions`(`created_at`);
CREATE INDEX `idx_oauth_user_sessions_expires_at` ON `oauth_user_sessions`(`expires_at`);
CREATE INDEX `idx_oauth_user_sessions_status` ON `oauth_user_sessions`(`status`);
CREATE INDEX `idx_oauth_user_sessions_user_id` ON `oauth_user_sessions`(`user_id`);
CREATE INDEX `idx_oauth_user_sessions_virtual_key_id` ON `oauth_user_sessions`(`virtual_key_id`);
CREATE INDEX `idx_oauth_user_sessions_session_id` ON `oauth_user_sessions`(`session_id`);
CREATE INDEX `idx_oauth_user_sessions_oauth_config_id` ON `oauth_user_sessions`(`oauth_config_id`);
CREATE INDEX `idx_oauth_user_sessions_mcp_client_id` ON `oauth_user_sessions`(`mcp_client_id`);
CREATE INDEX idx_oauth_user_tokens_orphaned
CREATE INDEX `idx_temp_tokens_updated_at` ON `temp_tokens`(`updated_at`);
CREATE INDEX `idx_temp_tokens_created_at` ON `temp_tokens`(`created_at`);
CREATE INDEX `idx_temp_tokens_expires_at` ON `temp_tokens`(`expires_at`);
CREATE INDEX `idx_temp_tokens_resource_id` ON `temp_tokens`(`resource_id`);
CREATE INDEX `idx_temp_tokens_scope` ON `temp_tokens`(`scope`);
CREATE INDEX `idx_mcp_per_user_header_credentials_updated_at` ON `mcp_per_user_header_credentials`(`updated_at`);
CREATE INDEX `idx_mcp_per_user_header_credentials_created_at` ON `mcp_per_user_header_credentials`(`created_at`);
CREATE INDEX `idx_mcp_per_user_header_credentials_mcp_client_id` ON `mcp_per_user_header_credentials`(`mcp_client_id`);
CREATE INDEX `idx_mcp_per_user_header_credentials_user_id` ON `mcp_per_user_header_credentials`(`user_id`);
CREATE INDEX `idx_mcp_per_user_header_credentials_virtual_key_id` ON `mcp_per_user_header_credentials`(`virtual_key_id`);
CREATE INDEX `idx_mcp_per_user_header_credentials_session_id` ON `mcp_per_user_header_credentials`(`session_id`);
CREATE INDEX idx_mcp_per_user_header_credentials_orphaned
CREATE INDEX idx_mcp_per_user_header_credentials_needs_update
CREATE INDEX `idx_mcp_per_user_header_flows_updated_at` ON `mcp_per_user_header_flows`(`updated_at`);
CREATE INDEX `idx_mcp_per_user_header_flows_created_at` ON `mcp_per_user_header_flows`(`created_at`);
CREATE INDEX `idx_mcp_per_user_header_flows_expires_at` ON `mcp_per_user_header_flows`(`expires_at`);
CREATE INDEX `idx_mcp_per_user_header_flows_status` ON `mcp_per_user_header_flows`(`status`);
CREATE INDEX `idx_mcp_per_user_header_flows_user_id` ON `mcp_per_user_header_flows`(`user_id`);
CREATE INDEX `idx_mcp_per_user_header_flows_virtual_key_id` ON `mcp_per_user_header_flows`(`virtual_key_id`);
CREATE INDEX `idx_mcp_per_user_header_flows_session_id` ON `mcp_per_user_header_flows`(`session_id`);
CREATE INDEX `idx_mcp_per_user_header_flows_mcp_client_id` ON `mcp_per_user_header_flows`(`mcp_client_id`);
CREATE INDEX `idx_mcp_library_updated_at` ON `mcp_library`(`updated_at`);
CREATE INDEX `idx_mcp_library_created_at` ON `mcp_library`(`created_at`);
CREATE INDEX `idx_mcp_library_deleted_at` ON `mcp_library`(`deleted_at`);
CREATE INDEX `idx_mcp_library_source` ON `mcp_library`(`source`);
CREATE INDEX `idx_mcp_library_category` ON `mcp_library`(`category`);
CREATE INDEX `idx_skill_versions_skill_id` ON `skill_versions`(`skill_id`);
CREATE INDEX `idx_skill_files_blob_id` ON `skill_files`(`blob_id`);
CREATE INDEX `idx_skill_files_skill_version_id` ON `skill_files`(`skill_version_id`);
CREATE INDEX `idx_oauth2_clients_created_at` ON `oauth2_clients`(`created_at`);
CREATE INDEX `idx_oauth2_authorize_requests_expires_at` ON `oauth2_authorize_requests`(`expires_at`);
CREATE INDEX `idx_oauth2_authorize_requests_status` ON `oauth2_authorize_requests`(`status`);
CREATE INDEX `idx_oauth2_authorize_requests_client_id` ON `oauth2_authorize_requests`(`client_id`);
CREATE INDEX `idx_oauth2_refresh_tokens_last_used_at` ON `oauth2_refresh_tokens`(`last_used_at`);
CREATE INDEX `idx_oauth2_refresh_tokens_revoked_at` ON `oauth2_refresh_tokens`(`revoked_at`);
CREATE INDEX `idx_oauth2_refresh_tokens_client_id` ON `oauth2_refresh_tokens`(`client_id`);
CREATE INDEX `idx_oauth2_refresh_tokens_family_id` ON `oauth2_refresh_tokens`(`family_id`);
CREATE INDEX idx_sidekiq_status_updated ON sidekiq (status, updated_at);
CREATE INDEX idx_sidekiq_runner ON sidekiq (runner_id);
CREATE INDEX idx_sidekiq_kind_status_created ON sidekiq (kind, status, created_at);
CREATE INDEX idx_sidekiq_partitioning_key ON sidekiq (partitioning_key);
CREATE INDEX `idx_config_webhook_endpoints_updated_at` ON `config_webhook_endpoints`(`updated_at`);
CREATE INDEX `idx_config_webhook_endpoints_created_at` ON `config_webhook_endpoints`(`created_at`);
CREATE INDEX `idx_webhook_jobs_next_attempt_at` ON `webhook_jobs`(`next_attempt_at`);
CREATE INDEX `idx_webhook_jobs_endpoint_id` ON `webhook_jobs`(`endpoint_id`);
CREATE INDEX `idx_pricing_override_scope` ON `governance_pricing_overrides`(`scope_kind`,`user_id`,`virtual_key_id`,`provider_id`,`provider_key_id`);
CREATE INDEX `idx_mcp_oauth_tokens_updated_at` ON `mcp_oauth_tokens`(`updated_at`);
CREATE INDEX `idx_mcp_oauth_tokens_created_at` ON `mcp_oauth_tokens`(`created_at`);
CREATE INDEX `idx_mcp_oauth_tokens_last_refreshed_at` ON `mcp_oauth_tokens`(`last_refreshed_at`);
CREATE INDEX `idx_mcp_oauth_tokens_expires_at` ON `mcp_oauth_tokens`(`expires_at`);
CREATE INDEX `idx_mcp_oauth_tokens_user_id` ON `mcp_oauth_tokens`(`user_id`);
CREATE INDEX `idx_mcp_oauth_tokens_virtual_key_id` ON `mcp_oauth_tokens`(`virtual_key_id`);
CREATE INDEX `idx_mcp_oauth_tokens_session_id` ON `mcp_oauth_tokens`(`session_id`);
CREATE INDEX `idx_mcp_oauth_tokens_oauth_config_id` ON `mcp_oauth_tokens`(`oauth_config_id`);
CREATE INDEX `idx_mcp_oauth_tokens_mcp_client_id` ON `mcp_oauth_tokens`(`mcp_client_id`);
CREATE INDEX `idx_mcp_oauth_flows_updated_at` ON `mcp_oauth_flows`(`updated_at`);
CREATE INDEX `idx_mcp_oauth_flows_created_at` ON `mcp_oauth_flows`(`created_at`);
CREATE INDEX `idx_mcp_oauth_flows_expires_at` ON `mcp_oauth_flows`(`expires_at`);
CREATE INDEX `idx_mcp_oauth_flows_status` ON `mcp_oauth_flows`(`status`);
CREATE INDEX `idx_mcp_oauth_flows_user_id` ON `mcp_oauth_flows`(`user_id`);
CREATE INDEX `idx_mcp_oauth_flows_virtual_key_id` ON `mcp_oauth_flows`(`virtual_key_id`);
CREATE INDEX `idx_mcp_oauth_flows_session_id` ON `mcp_oauth_flows`(`session_id`);
CREATE INDEX `idx_mcp_oauth_flows_oauth_config_id` ON `mcp_oauth_flows`(`oauth_config_id`);
CREATE INDEX `idx_mcp_oauth_flows_mcp_client_id` ON `mcp_oauth_flows`(`mcp_client_id`);
CREATE INDEX `idx_notifications_expires_at` ON `notifications`(`expires_at`);
CREATE INDEX `idx_notifications_subject` ON `notifications`(`subject_type`,`subject_id`);
CREATE INDEX `idx_notifications_feed` ON `notifications`(`audience`,`created_at` desc);
CREATE INDEX idx_batch_jobs_runner_id ON batch_jobs (runner_id);
CREATE INDEX idx_batch_jobs_user_id ON batch_jobs (user_id);
CREATE INDEX `idx_enterprise_mcp_tool_groups_updated_at` ON `enterprise_mcp_tool_groups`(`updated_at`);
CREATE INDEX `idx_enterprise_mcp_tool_groups_created_at` ON `enterprise_mcp_tool_groups`(`created_at`);
CREATE INDEX `idx_mcp_tool_groups_created_by_user_id` ON `enterprise_mcp_tool_groups`(`created_by_user_id`);
CREATE INDEX idx_batch_jobs_sweeper_v2 ON batch_jobs (kind, provider, accounting_status, next_check_at);
CREATE INDEX idx_batch_jobs_due ON batch_jobs (kind, next_check_at) WHERE next_check_at IS NOT NULL;
CREATE INDEX `idx_config_agent_registrations_updated_at` ON `config_agent_registrations`(`updated_at`);
CREATE INDEX `idx_config_agent_registrations_created_at` ON `config_agent_registrations`(`created_at`);
CREATE INDEX `idx_governance_virtual_key_agent_grants_agent_name` ON `governance_virtual_key_agent_grants`(`agent_name`);
CREATE INDEX `idx_agent_push_configs_ingress_hash` ON `config_agent_push_configs`(`ingress_token_hash`);
CREATE INDEX `idx_agent_push_deliveries_claimed_until` ON `config_agent_push_deliveries`(`claimed_until`);
CREATE INDEX `idx_agent_push_deliveries_next_attempt` ON `config_agent_push_deliveries`(`next_attempt_at`);
CREATE INDEX `idx_agent_push_deliveries_status` ON `config_agent_push_deliveries`(`status`);
CREATE INDEX `idx_agent_push_deliveries_agent` ON `config_agent_push_deliveries`(`agent_name`);
CREATE INDEX `idx_provider_objects_virtual_key_id` ON `provider_objects`(`virtual_key_id`);
CREATE INDEX `idx_provider_objects_kind_provider` ON `provider_objects`(`kind`,`provider`);
CREATE INDEX idx_batch_jobs_input_file_id ON batch_jobs (input_file_id);
CREATE INDEX idx_batch_jobs_output_file_id ON batch_jobs (output_file_id);
CREATE INDEX idx_batch_jobs_error_file_id ON batch_jobs (error_file_id);
CREATE INDEX idx_provider_objects_kind_object_id ON provider_objects (kind, object_id);
CREATE INDEX `idx_config_relays_updated_at` ON `config_relays`(`updated_at`);
CREATE INDEX `idx_config_relays_created_at` ON `config_relays`(`created_at`);
CREATE INDEX `idx_governance_virtual_key_relay_grants_relay_name` ON `governance_virtual_key_relay_grants`(`relay_name`);
CREATE INDEX `idx_mcp_per_user_discoveries_updated_at` ON `mcp_per_user_discoveries`(`updated_at`);
CREATE INDEX `idx_mcp_per_user_discoveries_created_at` ON `mcp_per_user_discoveries`(`created_at`);
CREATE INDEX `idx_mcp_per_user_discoveries_mcp_client_id` ON `mcp_per_user_discoveries`(`mcp_client_id`);
CREATE INDEX `idx_mcp_per_user_discoveries_user_id` ON `mcp_per_user_discoveries`(`user_id`);
CREATE INDEX `idx_mcp_per_user_discoveries_virtual_key_id` ON `mcp_per_user_discoveries`(`virtual_key_id`);
CREATE INDEX idx_mcp_per_user_discoveries_client_hash
CREATE INDEX `idx_governance_datasheet_overrides_updated_at` ON `governance_datasheet_overrides`(`updated_at`);
CREATE INDEX `idx_governance_datasheet_overrides_created_at` ON `governance_datasheet_overrides`(`created_at`);
CREATE INDEX idx_governance_budgets_business_unit_id ON governance_budgets (business_unit_id);
CREATE INDEX `idx_model_routers_updated_at` ON `model_routers`(`updated_at`);
CREATE INDEX `idx_model_routers_created_at` ON `model_routers`(`created_at`);
CREATE INDEX `idx_model_router_targets_router_id` ON `model_router_targets`(`router_id`);

-- Part 2: SQLite logs.db (logs store)
CREATE TABLE `migrations` (`id` text,`sequence` integer,`applied_at` datetime,`status` text,PRIMARY KEY (`id`));
CREATE TABLE `logs` (`id` varchar(255),`inc_number` integer,`parent_request_id` varchar(255),`timestamp` datetime NOT NULL,`object_type` varchar(255) NOT NULL,`is_passthrough` numeric NOT NULL DEFAULT false,`provider` varchar(255) NOT NULL,`model` varchar(255) NOT NULL,`alias` varchar(255),`canonical_model_name` varchar(255),`alias_model_family` varchar(255),`server_side_fallback_model` varchar(255),`served_model` varchar(255),`number_of_retries` integer DEFAULT 0,`fallback_index` integer DEFAULT 0,`selected_key_id` varchar(255),`selected_key_name` varchar(255),`attempt_trail` text,`virtual_key_id` varchar(255),`virtual_key_name` varchar(255),`routing_engines_used` varchar(255),`tool_call_names` text,`routing_rule_id` varchar(255),`routing_rule_name` varchar(255),`model_router_id` varchar(64),`model_router_name` varchar(255),`complexity_tier` varchar(50),`complexity_mechanism` varchar(50),`complexity_score` real,`session_id` varchar(255),`agent_correlation_id` varchar(255),`selected_prompt_name` varchar(255),`selected_prompt_version` varchar(64),`selected_prompt_id` varchar(36),`user_id` varchar(255),`user_name` varchar(255),`user_email` varchar(255),`team_id` varchar(255),`team_name` varchar(255),`customer_id` varchar(255),`customer_name` varchar(255),`business_unit_id` varchar(255),`business_unit_name` varchar(255),`project_id` varchar(255),`project_name` varchar(255),`team_ids` text,`team_names` text,`customer_ids` text,`customer_names` text,`business_unit_ids` text,`business_unit_names` text,`user_agent` varchar(512),`app` varchar(128),`client_ip` varchar(45),`input_history` text,`responses_input_history` text,`output_message` text,`responses_output` text,`embedding_input` text,`embedding_output` text,`rerank_output` text,`ocr_output` text,`params` text,`tools` text,`tool_calls` text,`speech_input` text,`transcription_input` text,`ocr_input` text,`image_generation_input` text,`image_edit_input` text,`image_variation_input` text,`video_generation_input` text,`video_edit_input` text,`speech_output` text,`transcription_output` text,`image_generation_output` text,`list_models_output` text,`video_generation_output` text,`video_retrieve_output` text,`video_download_output` text,`video_list_output` text,`video_delete_output` text,`live_session` text,`cache_debug` text,`guardrail_debug` text,`routing_metadata` text,`latency` real,`upstream_latency` real,`overhead_latency` real,`overhead_breakdown` text,`token_usage` text,`input_cost` real DEFAULT 0,`output_cost` real DEFAULT 0,`additional_cost` real DEFAULT 0,`cost` real,`status` varchar(50) NOT NULL,`stop_reason` varchar(50),`error_details` text,`stream` numeric DEFAULT false,`content_summary` text,`raw_request` text,`raw_response` text,`passthrough_request_body` text,`passthrough_response_body` text,`routing_engine_logs` text,`plugin_logs` text,`metadata` text,`safeguards` text,`is_large_payload_request` numeric DEFAULT false,`is_large_payload_response` numeric DEFAULT false,`has_object` numeric DEFAULT false,`object_store_id` varchar(64),`content_hidden` numeric DEFAULT false,`redaction_mapping` text,`cluster_node_id` varchar(255),`budget_ids` text,`rate_limit_ids` text,`prompt_tokens` integer DEFAULT 0,`completion_tokens` integer DEFAULT 0,`total_tokens` integer DEFAULT 0,`cached_read_tokens` integer DEFAULT 0,`batch_debug` text,`video_debug` text,`service_tier` varchar(32),`speed` varchar(32),`inference_geo` varchar(32),`created_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE INDEX `idx_logs_created_at` ON `logs`(`created_at`);
CREATE INDEX `idx_logs_total_tokens` ON `logs`(`total_tokens`);
CREATE INDEX `idx_logs_stop_reason` ON `logs`(`stop_reason`);
CREATE INDEX `idx_logs_status` ON `logs`(`status`);
CREATE INDEX `idx_logs_cost` ON `logs`(`cost`);
CREATE INDEX `idx_logs_overhead_latency` ON `logs`(`overhead_latency`);
CREATE INDEX `idx_logs_upstream_latency` ON `logs`(`upstream_latency`);
CREATE INDEX `idx_logs_latency` ON `logs`(`latency`);
CREATE INDEX `idx_logs_app` ON `logs`(`app`);
CREATE INDEX `idx_logs_user_agent` ON `logs`(`user_agent`);
CREATE INDEX `idx_logs_agent_correlation_id` ON `logs`(`agent_correlation_id`) WHERE agent_correlation_id IS NOT NULL;
CREATE INDEX `idx_logs_session_id` ON `logs`(`session_id`) WHERE session_id IS NOT NULL;
CREATE INDEX `idx_logs_complexity_mechanism` ON `logs`(`complexity_mechanism`) WHERE complexity_mechanism IS NOT NULL;
CREATE INDEX `idx_logs_complexity_tier` ON `logs`(`complexity_tier`) WHERE complexity_tier IS NOT NULL;
CREATE INDEX `idx_logs_model_router_id` ON `logs`(`model_router_id`) WHERE model_router_id IS NOT NULL;
CREATE INDEX `idx_logs_alias` ON `logs`(`alias`);
CREATE INDEX `idx_logs_model` ON `logs`(`model`);
CREATE INDEX `idx_logs_provider` ON `logs`(`provider`);
CREATE INDEX `idx_logs_object` ON `logs`(`object_type`);
CREATE INDEX `idx_logs_project_ts` ON `logs`(`project_id`,`timestamp`);
CREATE INDEX `idx_logs_business_unit_ts` ON `logs`(`business_unit_id`,`timestamp`);
CREATE INDEX `idx_logs_customer_ts` ON `logs`(`customer_id`,`timestamp`);
CREATE INDEX `idx_logs_routing_rule_ts` ON `logs`(`routing_rule_id`,`timestamp`);
CREATE INDEX `idx_logs_selected_key_ts` ON `logs`(`selected_key_id`,`timestamp`);
CREATE INDEX `idx_logs_team_ts` ON `logs`(`team_id`,`timestamp`);
CREATE INDEX `idx_logs_user_ts` ON `logs`(`user_id`,`timestamp`);
CREATE INDEX `idx_logs_vk_ts` ON `logs`(`virtual_key_id`,`timestamp`);
CREATE INDEX `idx_logs_session_id_timestamp` ON `logs`(`session_id`,`timestamp`) WHERE session_id IS NOT NULL;
CREATE INDEX `idx_logs_ts_provider_status` ON `logs`(`timestamp`,`provider`,`status`);
CREATE INDEX `idx_logs_timestamp` ON `logs`(`timestamp`);
CREATE INDEX `idx_logs_parent_request_id` ON `logs`(`parent_request_id`);
CREATE INDEX idx_logs_object_type ON logs(object_type);
CREATE INDEX idx_logs_status_timestamp ON logs(status, timestamp);
CREATE INDEX idx_logs_status_created_at ON logs(status, created_at);
CREATE TABLE `mcp_tool_logs` (`user_name` varchar(255),`user_email` varchar(255),`team_name` varchar(255),`customer_name` varchar(255),`business_unit_name` varchar(255),`team_ids` text,`team_names` text,`customer_ids` text,`customer_names` text,`business_unit_ids` text,`business_unit_names` text,`budget_ids` text,`rate_limit_ids` text,`id` varchar(255),`request_id` varchar(255),`llm_request_id` varchar(255),`session_id` varchar(255),`agent_correlation_id` varchar(255),`round_trip_id` varchar(64),`timestamp` datetime NOT NULL,`tool_name` varchar(255) NOT NULL,`server_label` varchar(255),`virtual_key_id` varchar(255),`virtual_key_name` varchar(255),`user_id` varchar(255),`team_id` varchar(255),`customer_id` varchar(255),`business_unit_id` varchar(255),`project_id` varchar(255),`project_name` varchar(255),`user_agent` varchar(512),`app` varchar(128),`client_ip` varchar(45),`arguments` text,`result` text,`error_details` text,`latency` real,`cost` real,`status` varchar(50) NOT NULL,`metadata` text,`plugin_logs` text,`has_object` numeric DEFAULT false,`object_store_id` varchar(64),`created_at` datetime NOT NULL,`redaction_mapping` text,`device_id` varchar(255),`app_key` varchar(64),`decision` varchar(16),`source` varchar(16),`method` varchar(32),PRIMARY KEY (`id`));
CREATE INDEX `idx_mcp_logs_source` ON `mcp_tool_logs`(`source`);
CREATE INDEX `idx_mcp_logs_device_id` ON `mcp_tool_logs`(`device_id`);
CREATE INDEX `idx_mcp_tool_logs_created_at` ON `mcp_tool_logs`(`created_at`);
CREATE INDEX `idx_mcp_logs_status` ON `mcp_tool_logs`(`status`);
CREATE INDEX `idx_mcp_logs_cost` ON `mcp_tool_logs`(`cost`);
CREATE INDEX `idx_mcp_logs_latency` ON `mcp_tool_logs`(`latency`);
CREATE INDEX `idx_mcp_logs_app` ON `mcp_tool_logs`(`app`);
CREATE INDEX `idx_mcp_logs_user_agent` ON `mcp_tool_logs`(`user_agent`);
CREATE INDEX `idx_mcp_logs_project_id` ON `mcp_tool_logs`(`project_id`);
CREATE INDEX `idx_mcp_logs_business_unit_id` ON `mcp_tool_logs`(`business_unit_id`);
CREATE INDEX `idx_mcp_logs_customer_id` ON `mcp_tool_logs`(`customer_id`);
CREATE INDEX `idx_mcp_logs_server_label` ON `mcp_tool_logs`(`server_label`);
CREATE INDEX `idx_mcp_logs_tool_name` ON `mcp_tool_logs`(`tool_name`);
CREATE INDEX `idx_mcp_logs_team_ts` ON `mcp_tool_logs`(`team_id`,`timestamp`);
CREATE INDEX `idx_mcp_logs_user_ts` ON `mcp_tool_logs`(`user_id`,`timestamp`);
CREATE INDEX `idx_mcp_logs_vk_ts` ON `mcp_tool_logs`(`virtual_key_id`,`timestamp`);
CREATE INDEX `idx_mcp_tool_logs_timestamp` ON `mcp_tool_logs`(`timestamp`);
CREATE INDEX `idx_mcp_logs_round_trip_id` ON `mcp_tool_logs`(`round_trip_id`) WHERE round_trip_id IS NOT NULL;
CREATE INDEX `idx_mcp_logs_agent_correlation_id` ON `mcp_tool_logs`(`agent_correlation_id`) WHERE agent_correlation_id IS NOT NULL;
CREATE INDEX `idx_mcp_logs_session_id` ON `mcp_tool_logs`(`session_id`) WHERE session_id IS NOT NULL;
CREATE INDEX `idx_mcp_logs_llm_request_id` ON `mcp_tool_logs`(`llm_request_id`);
CREATE INDEX `idx_mcp_logs_request_id` ON `mcp_tool_logs`(`request_id`);
CREATE TABLE `async_jobs` (`id` varchar(255),`status` varchar(50) NOT NULL,`request_id` varchar(255),`request_type` varchar(50) NOT NULL,`response` text,`status_code` integer DEFAULT 0,`error` text,`virtual_key_id` varchar(255),`webhook_endpoint_id` varchar(36),`result_ttl` integer DEFAULT 3600,`expires_at` datetime,`created_at` datetime NOT NULL,`completed_at` datetime,PRIMARY KEY (`id`));
CREATE INDEX `idx_async_jobs_created_at` ON `async_jobs`(`created_at`);
CREATE INDEX `idx_async_jobs_expires_at` ON `async_jobs`(`expires_at`);
CREATE INDEX `idx_async_jobs_vk_id` ON `async_jobs`(`virtual_key_id`);
CREATE INDEX `idx_async_jobs_request_type` ON `async_jobs`(`request_type`);
CREATE INDEX `idx_async_jobs_status` ON `async_jobs`(`status`);
CREATE INDEX idx_logs_histogram_cover ON logs(
						status, timestamp,
						selected_key_id, virtual_key_id, routing_rule_id, provider, object_type,
						model, cost, prompt_tokens, completion_tokens, total_tokens
					);
CREATE TABLE `webhook_deliveries` (`id` varchar(36),`webhook_id` varchar(36) NOT NULL,`endpoint_id` varchar(36) NOT NULL,`async_job_id` varchar(255) NOT NULL,`request_id` varchar(255),`event` varchar(255) NOT NULL,`attempt_no` integer NOT NULL DEFAULT 0,`outcome` varchar(50) NOT NULL,`status_code` integer DEFAULT 0,`error` text,`created_at` datetime NOT NULL,`expires_at` datetime,PRIMARY KEY (`id`));
CREATE INDEX `idx_webhook_deliveries_expires_at` ON `webhook_deliveries`(`expires_at`);
CREATE INDEX `idx_webhook_deliveries_created_at` ON `webhook_deliveries`(`created_at`);
CREATE INDEX `idx_webhook_deliveries_outcome` ON `webhook_deliveries`(`outcome`);
CREATE INDEX `idx_webhook_deliveries_event` ON `webhook_deliveries`(`event`);
CREATE INDEX `idx_webhook_deliveries_request_id` ON `webhook_deliveries`(`request_id`);
CREATE INDEX `idx_webhook_deliveries_endpoint_created` ON `webhook_deliveries`(`endpoint_id`,`created_at` desc);
CREATE INDEX `idx_webhook_deliveries_endpoint_id` ON `webhook_deliveries`(`endpoint_id`);
CREATE INDEX `idx_webhook_deliveries_webhook_id` ON `webhook_deliveries`(`webhook_id`);
CREATE TABLE `user_agent_mappings` (`id` varchar(36),`pattern` varchar(512) NOT NULL,`match_type` varchar(32) NOT NULL,`app` varchar(128) NOT NULL,`logo` bytea,`logo_mime` varchar(128),`is_active` numeric,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE INDEX `idx_user_agent_mappings_created_at` ON `user_agent_mappings`(`created_at`);
CREATE INDEX `idx_user_agent_mappings_is_active` ON `user_agent_mappings`(`is_active`);
CREATE INDEX `idx_user_agent_mappings_app` ON `user_agent_mappings`(`app`);
CREATE INDEX `idx_user_agent_mappings_match_type` ON `user_agent_mappings`(`match_type`);
CREATE TABLE `warp_conversations` (`id` varchar(36),`owner_id` varchar(255) NOT NULL,`title` varchar(255) NOT NULL,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE INDEX `idx_warp_conversations_updated_at` ON `warp_conversations`(`updated_at` desc);
CREATE INDEX `idx_warp_conversations_owner` ON `warp_conversations`(`owner_id`,`updated_at` desc);
CREATE TABLE `warp_messages` (`id` varchar(36),`conversation_id` varchar(36) NOT NULL,`created_at` datetime NOT NULL,`position` integer NOT NULL,`role` varchar(16) NOT NULL,`content` text,`tool_calls_json` text,`question_json` text,`error` text,`finish_reason` varchar(32),`total_tokens` integer NOT NULL DEFAULT 0,`cost` real NOT NULL DEFAULT 0,PRIMARY KEY (`id`),CONSTRAINT `fk_warp_conversations_messages` FOREIGN KEY (`conversation_id`) REFERENCES `warp_conversations`(`id`) ON DELETE CASCADE);
CREATE INDEX `idx_warp_messages_thread` ON `warp_messages`(`conversation_id`,`created_at`,`position`);
CREATE TABLE `agent_logs` (`id` varchar(255),`timestamp` datetime NOT NULL,`created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,`record_kind` varchar(32) NOT NULL,`operation` varchar(128),`status` varchar(50) NOT NULL,`agent_name` varchar(255) NOT NULL,`user_id` varchar(255),`user_name` varchar(255),`virtual_key_id` varchar(255),`virtual_key_name` varchar(255),`team_id` varchar(255),`team_name` varchar(255),`customer_id` varchar(255),`customer_name` varchar(255),`business_unit_id` varchar(255),`business_unit_name` varchar(255),`project_id` varchar(255),`project_name` varchar(255),`team_ids` text,`team_names` text,`customer_ids` text,`customer_names` text,`business_unit_ids` text,`business_unit_names` text,`budget_ids` text,`rate_limit_ids` text,`request_id` varchar(255) NOT NULL,`trace_id` varchar(255),`task_id` varchar(255),`context_id` varchar(255),`message_id` varchar(255),`request_message_id` varchar(255),`response_message_id` varchar(255),`artifact_id` varchar(255),`push_config_id` varchar(255),`caller_correlation_id` varchar(255),`delivery_id` varchar(255),`attempt_id` varchar(255),`event_sequence` integer,`event_type` varchar(64),`task_state` varchar(64),`downstream_transport` varchar(32),`upstream_transport` varchar(32),`latency` real,`upstream_latency` real,`overhead_latency` real,`overhead_breakdown` text,`content_type` varchar(255),`raw_request` text,`raw_response` text,`request_body` text,`response_body` text,`event_body` text,`error_details` text,`plugin_logs` text,`payload_reference` varchar(1024),`has_object` numeric DEFAULT false,`object_store_id` varchar(64),`content_hidden` numeric DEFAULT false,PRIMARY KEY (`id`));
CREATE INDEX `idx_agent_logs_task_state` ON `agent_logs`(`task_state`);
CREATE INDEX `idx_agent_logs_event_type` ON `agent_logs`(`event_type`);
CREATE INDEX `idx_agent_logs_attempt_id` ON `agent_logs`(`attempt_id`);
CREATE INDEX `idx_agent_logs_delivery_id` ON `agent_logs`(`delivery_id`);
CREATE INDEX `idx_agent_logs_caller_correlation_id` ON `agent_logs`(`caller_correlation_id`) WHERE caller_correlation_id IS NOT NULL;
CREATE INDEX `idx_agent_logs_push_config_id` ON `agent_logs`(`push_config_id`);
CREATE INDEX `idx_agent_logs_artifact_id` ON `agent_logs`(`artifact_id`);
CREATE INDEX `idx_agent_logs_response_message_id` ON `agent_logs`(`response_message_id`);
CREATE INDEX `idx_agent_logs_request_message_id` ON `agent_logs`(`request_message_id`);
CREATE INDEX `idx_agent_logs_message_id` ON `agent_logs`(`message_id`);
CREATE INDEX `idx_agent_logs_context_id` ON `agent_logs`(`context_id`);
CREATE INDEX `idx_agent_logs_task_id` ON `agent_logs`(`task_id`);
CREATE INDEX `idx_agent_logs_trace_id` ON `agent_logs`(`trace_id`);
CREATE INDEX `idx_agent_logs_request_id` ON `agent_logs`(`request_id`);
CREATE INDEX `idx_agent_logs_project_id` ON `agent_logs`(`project_id`);
CREATE INDEX `idx_agent_logs_business_unit_id` ON `agent_logs`(`business_unit_id`);
CREATE INDEX `idx_agent_logs_customer_id` ON `agent_logs`(`customer_id`);
CREATE INDEX `idx_agent_logs_team_id` ON `agent_logs`(`team_id`);
CREATE INDEX `idx_agent_logs_virtual_key_id` ON `agent_logs`(`virtual_key_id`);
CREATE INDEX `idx_agent_logs_user_id` ON `agent_logs`(`user_id`);
CREATE INDEX `idx_agent_logs_agent_name` ON `agent_logs`(`agent_name`);
CREATE INDEX `idx_agent_logs_status` ON `agent_logs`(`status`);
CREATE INDEX `idx_agent_logs_operation` ON `agent_logs`(`operation`);
CREATE INDEX `idx_agent_logs_record_kind` ON `agent_logs`(`record_kind`);
CREATE INDEX `idx_agent_logs_created_at` ON `agent_logs`(`created_at`);
CREATE INDEX `idx_agent_logs_timestamp` ON `agent_logs`(`timestamp`);
CREATE TABLE `warp_topics` (`id` varchar(36),`kind` varchar(16) NOT NULL,`parent_id` varchar(36) NOT NULL,`label` varchar(255) NOT NULL,`centroid` blob,`assign_floor` real NOT NULL,`cohesion` real NOT NULL,`example_log_ids` text,`embedding_signature` varchar(255) NOT NULL,`status` varchar(16) NOT NULL,`merged_into` varchar(36) NOT NULL,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE INDEX `idx_warp_topics_status` ON `warp_topics`(`status`);
CREATE TABLE `warp_topic_assignments` (`log_id` varchar(255),`timestamp` datetime NOT NULL,`topic_id` varchar(36) NOT NULL,`similarity` real NOT NULL,`session_id` varchar(255) NOT NULL,`user_id` varchar(255) NOT NULL,`team_id` varchar(255) NOT NULL,`virtual_key_id` varchar(255) NOT NULL,`customer_id` varchar(255) NOT NULL,`business_unit_id` varchar(255) NOT NULL,`team_ids` text,`customer_ids` text,`business_unit_ids` text,`provider` varchar(255) NOT NULL,`model` varchar(255) NOT NULL,`app` varchar(128) NOT NULL,`status` varchar(50) NOT NULL,`cost` real NOT NULL,`latency` real NOT NULL,`total_tokens` integer NOT NULL,`created_at` datetime NOT NULL,`assigned_at` datetime NOT NULL,PRIMARY KEY (`log_id`));
CREATE INDEX `idx_warp_topic_assignments_created_at` ON `warp_topic_assignments`(`created_at`);
CREATE INDEX `idx_warp_topic_assignments_topic_ts` ON `warp_topic_assignments`(`topic_id`,`timestamp`);
CREATE INDEX `idx_warp_topic_assignments_ts` ON `warp_topic_assignments`(`timestamp`);
CREATE TABLE `warp_topic_unmatched` (`log_id` varchar(255),`timestamp` datetime NOT NULL,`vector` blob,`embedding_signature` varchar(255) NOT NULL,`created_at` datetime NOT NULL,PRIMARY KEY (`log_id`));
CREATE INDEX `idx_warp_topic_unmatched_created_at` ON `warp_topic_unmatched`(`created_at`);
CREATE INDEX `idx_warp_topic_unmatched_ts` ON `warp_topic_unmatched`(`timestamp`);
CREATE TABLE `warp_vector_deletes` (`log_id` varchar(255),`namespace` varchar(255) NOT NULL,`created_at` datetime NOT NULL,PRIMARY KEY (`log_id`));
CREATE INDEX `idx_warp_vector_deletes_created_at` ON `warp_vector_deletes`(`created_at`);
CREATE TABLE `relay_logs` (`id` varchar(255),`timestamp` datetime NOT NULL,`created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,`relay_name` varchar(64) NOT NULL,`kind` varchar(16) NOT NULL DEFAULT "call",`method` varchar(10),`path` text,`route_path` text,`status` varchar(32) NOT NULL,`status_code` integer,`streamed` numeric,`is_large_payload_response` numeric DEFAULT false,`billable` numeric,`model` varchar(255),`latency` real,`upstream_latency` real,`overhead_latency` real,`overhead_breakdown` text,`bytes_out` integer,`cost` real,`cost_per_request` real,`cost_per_unit` real,`extracted_cost` real,`units` real,`billed_units` real,`input_tokens` integer,`output_tokens` integer,`total_tokens` integer,`job_id` text,`job_status` text,`parent_log_id` varchar(255),`job_debug` text,`user_id` varchar(255),`user_name` varchar(255),`user_email` varchar(255),`virtual_key_id` varchar(255),`virtual_key_name` varchar(255),`team_id` varchar(255),`team_name` varchar(255),`customer_id` varchar(255),`customer_name` varchar(255),`business_unit_id` varchar(255),`business_unit_name` varchar(255),`project_id` varchar(255),`project_name` varchar(255),`session_id` varchar(255),`parent_request_id` varchar(255),`agent_correlation_id` varchar(255),`user_agent` varchar(512),`app` varchar(128),`client_ip` varchar(45),`team_ids` text,`team_names` text,`customer_ids` text,`customer_names` text,`business_unit_ids` text,`business_unit_names` text,`budget_ids` text,`rate_limit_ids` text,`request_id` varchar(255) NOT NULL,`metadata` text,`request_headers` text,`request_body` text,`response_body` text,`error_details` text,`content_hidden` numeric DEFAULT false,`payload_reference` varchar(1024),`has_object` numeric DEFAULT false,`object_store_id` varchar(64),`plugin_logs` text,PRIMARY KEY (`id`));
CREATE INDEX `idx_relay_logs_request_id` ON `relay_logs`(`request_id`);
CREATE INDEX `idx_relay_logs_app` ON `relay_logs`(`app`);
CREATE INDEX `idx_relay_logs_user_agent` ON `relay_logs`(`user_agent`);
CREATE INDEX `idx_relay_logs_agent_correlation_id` ON `relay_logs`(`agent_correlation_id`) WHERE agent_correlation_id IS NOT NULL;
CREATE INDEX `idx_relay_logs_parent_request_id` ON `relay_logs`(`parent_request_id`) WHERE parent_request_id IS NOT NULL;
CREATE INDEX `idx_relay_logs_session_id` ON `relay_logs`(`session_id`) WHERE session_id IS NOT NULL;
CREATE INDEX `idx_relay_logs_project_id` ON `relay_logs`(`project_id`);
CREATE INDEX `idx_relay_logs_business_unit_id` ON `relay_logs`(`business_unit_id`);
CREATE INDEX `idx_relay_logs_customer_id` ON `relay_logs`(`customer_id`);
CREATE INDEX `idx_relay_logs_team_id` ON `relay_logs`(`team_id`);
CREATE INDEX `idx_relay_logs_virtual_key_id` ON `relay_logs`(`virtual_key_id`);
CREATE INDEX `idx_relay_logs_user_id` ON `relay_logs`(`user_id`);
CREATE INDEX `idx_relay_logs_parent_log_id` ON `relay_logs`(`parent_log_id`);
CREATE INDEX `idx_relay_logs_job_id` ON `relay_logs`(`job_id`);
CREATE INDEX `idx_relay_logs_cost` ON `relay_logs`(`cost`);
CREATE INDEX `idx_relay_logs_status` ON `relay_logs`(`status`);
CREATE INDEX `idx_relay_logs_method` ON `relay_logs`(`method`);
CREATE INDEX `idx_relay_logs_kind` ON `relay_logs`(`kind`);
CREATE INDEX `idx_relay_logs_relay_name` ON `relay_logs`(`relay_name`);
CREATE INDEX `idx_relay_logs_created_at` ON `relay_logs`(`created_at`);
CREATE INDEX `idx_relay_logs_timestamp` ON `relay_logs`(`timestamp`);
CREATE TABLE `model_routing_suggestions` (`id` varchar(36),`router_id` varchar(64) NOT NULL,`router_version` varchar(64) NOT NULL,`status` varchar(16) NOT NULL,`tier` varchar(16) NOT NULL,`phrases` text,`category` varchar(32) NOT NULL,`reason` text,`confidence` varchar(16) NOT NULL,`request_count` integer NOT NULL,`coverage` real NOT NULL,`nearest_phrase` text,`nearest_tier` varchar(16) NOT NULL,`nearest_similarity` real NOT NULL,`centroid` blob,`example_log_ids` text,`current_routing` text,`embedding_signature` varchar(255) NOT NULL,`run_id` varchar(36) NOT NULL,`last_seen_at` datetime NOT NULL,`resolved_at` datetime,`created_at` datetime NOT NULL,`updated_at` datetime NOT NULL,PRIMARY KEY (`id`));
CREATE INDEX `idx_model_routing_suggestions_router_status` ON `model_routing_suggestions`(`router_id`,`status`);
CREATE TABLE `model_routing_suggestion_runs` (`id` varchar(36),`router_id` varchar(64) NOT NULL,`router_version` varchar(64) NOT NULL,`triggered_by` varchar(16) NOT NULL,`status` varchar(16) NOT NULL,`embedding_signature` varchar(255) NOT NULL,`model` varchar(255) NOT NULL,`prompt_hash` varchar(64) NOT NULL,`stage` varchar(16) NOT NULL DEFAULT "",`requests_read` integer NOT NULL,`requests_clustered` integer NOT NULL DEFAULT 0,`requests_assigned` integer NOT NULL DEFAULT 0,`requests_skipped` integer NOT NULL DEFAULT 0,`requests_grouped` integer NOT NULL DEFAULT 0,`clusters` integer NOT NULL,`clusters_decided` integer NOT NULL DEFAULT 0,`clusters_over_limit` integer NOT NULL DEFAULT 0,`clusters_asked` integer NOT NULL DEFAULT 0,`clusters_done` integer NOT NULL DEFAULT 0,`clusters_failed` integer NOT NULL DEFAULT 0,`clusters_covered` integer NOT NULL DEFAULT 0,`clusters_incoherent` integer NOT NULL DEFAULT 0,`clusters_unreadable` integer NOT NULL DEFAULT 0,`created` integer NOT NULL,`refreshed` integer NOT NULL,`superseded` integer NOT NULL,`cost` real NOT NULL,`error` text,`window_start` datetime NOT NULL,`started_at` datetime NOT NULL,`finished_at` datetime,PRIMARY KEY (`id`));
CREATE INDEX `idx_model_routing_suggestion_runs_started_at` ON `model_routing_suggestion_runs`(`started_at`);
CREATE INDEX `idx_model_routing_suggestion_runs_router_started_at` ON `model_routing_suggestion_runs`(`router_id`,`started_at`);
CREATE TABLE `model_routing_vector_deletes` (`log_id` varchar(255),`namespace` varchar(255),`created_at` datetime NOT NULL,PRIMARY KEY (`log_id`,`namespace`));
CREATE INDEX `idx_model_routing_vector_deletes_created_at` ON `model_routing_vector_deletes`(`created_at`);

-- Part 3: Postgres config store schema (pgvector/pgvector:0.8.0-pg16, dumped with pg_dump --schema-only)
\restrict gl6Nv9vPeYzQbo3h3gm6GUngo96dlbNFlHzINUMqU4BEmdReQCTADYkLlt2JxoD
CREATE TABLE public.batch_jobs (
    id text NOT NULL,
    provider character varying(255) NOT NULL,
    batch_id text NOT NULL,
    model character varying(255),
    endpoint text,
    provider_status text,
    input_file_id character varying(255),
    output_file_id character varying(255),
    error_file_id character varying(255),
    results_url text,
    next_check_at timestamp with time zone,
    poll_attempts integer DEFAULT 0 NOT NULL,
    accounting_status character varying(50) NOT NULL,
    runner_id character varying(255),
    claimed_at timestamp with time zone,
    unpriceable_reason character varying(255),
    last_error text,
    aggregate_log_written_at timestamp with time zone,
    governance_reported_at timestamp with time zone,
    selected_key_id character varying(255),
    virtual_key_id character varying(255),
    budget_ids text,
    rate_limit_ids text,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    user_id character varying(255),
    team_id character varying(255),
    customer_id character varying(255),
    source_log_id character varying(255),
    kind character varying(50) DEFAULT 'batch'::character varying NOT NULL,
    params text
);
CREATE TABLE public.config_agent_push_configs (
    agent_name character varying(255) NOT NULL,
    task_id character varying(255) NOT NULL,
    config_id character varying(255) NOT NULL,
    url text NOT NULL,
    tenant character varying(255),
    token text,
    auth_scheme character varying(64),
    auth_credentials text,
    ingress_token_hash character varying(64) NOT NULL,
    encryption_status character varying(20) DEFAULT 'plain_text'::character varying,
    secret_storage character varying(16),
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);
CREATE TABLE public.config_agent_push_deliveries (
    id character varying(64) NOT NULL,
    agent_name character varying(255) NOT NULL,
    task_id character varying(255) NOT NULL,
    config_id character varying(255) NOT NULL,
    payload text NOT NULL,
    status character varying(16) NOT NULL,
    attempts bigint DEFAULT 0 NOT NULL,
    next_attempt_at timestamp with time zone NOT NULL,
    last_error text,
    claimed_by character varying(255),
    claimed_until timestamp with time zone,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);
CREATE TABLE public.config_agent_registrations (
    name character varying(255) NOT NULL,
    agent_card_url text NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    allow_by_default boolean DEFAULT false NOT NULL,
    forward_accepted_credential boolean DEFAULT false NOT NULL,
    forward_accepted_credential_overrides_auth boolean DEFAULT false NOT NULL,
    discovery_auth text,
    credential_origins text,
    require_public_target boolean DEFAULT false NOT NULL,
    runtime_auth text,
    encryption_status character varying(20) DEFAULT 'plain_text'::character varying,
    config_hash character varying(255),
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);
CREATE TABLE public.config_client (
    id bigint NOT NULL,
    drop_excess_requests boolean DEFAULT false,
    prometheus_labels_json text,
    allowed_origins_json text,
    allowed_headers_json text,
    header_filter_config_json text,
    object_storage_tags_json text,
    metadata_json text,
    initial_pool_size bigint DEFAULT 300,
    enable_logging boolean DEFAULT true,
    disable_content_logging boolean DEFAULT false,
    retain_content_in_object_storage boolean DEFAULT false,
    disable_db_pings_in_health boolean DEFAULT false,
    dump_errors_in_console_logs boolean DEFAULT false,
    log_retention_days bigint DEFAULT 365,
    enforce_auth_on_inference boolean DEFAULT false,
    enforce_governance_header boolean,
    enforce_scim_auth boolean DEFAULT false,
    dual_credential_conflict_behavior character varying(20) DEFAULT 'prefer_idp'::character varying NOT NULL,
    safeguards_classifier text,
    extra_fields_placement character varying(20) DEFAULT 'body'::character varying NOT NULL,
    entity_access_profile_mode character varying(20) DEFAULT 'union'::character varying NOT NULL,
    max_request_body_size_mb bigint DEFAULT 100,
    mcp_agent_depth bigint DEFAULT 10,
    mcp_tool_execution_timeout bigint DEFAULT 30,
    mcp_code_mode_binding_level text DEFAULT 'server'::text,
    mcp_tool_sync_interval bigint DEFAULT 10,
    mcp_max_protocol_version character varying(20) DEFAULT ''::character varying,
    mcp_server_max_protocol_version character varying(20) DEFAULT ''::character varying,
    mcp_disable_auto_tool_inject boolean DEFAULT false,
    mcp_max_instructions_per_client bigint DEFAULT 0,
    mcp_max_instructions_total bigint DEFAULT 0,
    mcp_enable_temp_token_auth boolean DEFAULT false,
    async_job_result_ttl bigint DEFAULT 3600,
    required_headers_json text,
    logging_headers_json text,
    hide_deleted_virtual_keys_in_filters boolean DEFAULT false,
    delete_expired_virtual_keys boolean DEFAULT false,
    enforce_vk_object_ownership boolean DEFAULT true,
    skip_access_profile_user_virtual_key_creation boolean DEFAULT false,
    skip_access_profile_user_virtual_key_deletion boolean DEFAULT false,
    hidden_request_types_json text,
    usage_estimation_tokenizers_json text,
    routing_chain_max_depth bigint DEFAULT 10,
    mcp_external_client_url character varying(512),
    mcp_client_metadata_url character varying(512),
    mcp_oauth_client_name character varying(255),
    mcp_oauth_client_uri character varying(512),
    mcp_oauth_logo_uri character varying(512),
    skills_external_client_url character varying(512),
    a2a_store_raw_request_response boolean DEFAULT false,
    a2_a_external_client_url character varying(512),
    whitelisted_routes_json text,
    allow_per_request_content_storage_override boolean DEFAULT false,
    allow_per_request_raw_override boolean DEFAULT false,
    vk_rotation_cooldown_ns bigint DEFAULT 0,
    compat_convert_text_to_chat boolean DEFAULT false,
    compat_convert_chat_to_responses boolean DEFAULT false,
    compat_should_drop_params boolean DEFAULT false,
    compat_should_convert_params boolean DEFAULT false,
    compat_azure_deepseek boolean DEFAULT false,
    compat_force_reasoning_only_models_to_responses boolean DEFAULT false,
    compat_convert_decision_to_responses boolean DEFAULT false,
    mcp_openapi_max_spec_mb bigint DEFAULT 0,
    bifrost_url character varying(512),
    bifrost_mcp_allow_writes boolean,
    mcp_server_auth_mode character varying(20) DEFAULT 'headers'::character varying NOT NULL,
    oauth2_server_config_json text,
    webhook_config_json text,
    mcp_code_mode_limits_json text,
    mcp_oauth_private_allowlist_json text,
    a2a_private_allowlist_json text,
    config_hash character varying(255),
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    allow_direct_keys boolean DEFAULT false
);
CREATE SEQUENCE public.config_client_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.config_client_id_seq OWNED BY public.config_client.id;
CREATE TABLE public.config_env_keys (
    id bigint NOT NULL,
    env_var character varying(255) NOT NULL,
    provider character varying(50),
    key_type character varying(50) NOT NULL,
    config_path character varying(500) NOT NULL,
    key_id character varying(255),
    created_at timestamp with time zone NOT NULL
);
CREATE SEQUENCE public.config_env_keys_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.config_env_keys_id_seq OWNED BY public.config_env_keys.id;
CREATE TABLE public.config_hashes (
    id bigint NOT NULL,
    hash character varying(255) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);
CREATE SEQUENCE public.config_hashes_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.config_hashes_id_seq OWNED BY public.config_hashes.id;
CREATE TABLE public.config_keys (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    provider_id bigint NOT NULL,
    provider character varying(50),
    key_id character varying(255) NOT NULL,
    value text NOT NULL,
    models_json text,
    blacklisted_models_json text,
    weight numeric,
    enabled boolean DEFAULT true,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    config_hash character varying(255),
    aliases_json text,
    azure_endpoint text,
    azure_client_id text,
    azure_client_secret text,
    azure_tenant_id text,
    azure_scopes text,
    azure_use_speech_endpoints boolean,
    azure_use_voice_live_endpoints boolean,
    vertex_project_id text,
    vertex_project_number text,
    vertex_region text,
    vertex_auth_credentials text,
    vertex_force_single_region boolean,
    vertex_use_session_routing boolean,
    vertex_aws_workload_identity_json text,
    vertex_batch_gcs_config_json text,
    bedrock_access_key text,
    bedrock_secret_key text,
    bedrock_session_token text,
    bedrock_region text,
    bedrock_arn text,
    bedrock_role_arn text,
    bedrock_external_id text,
    bedrock_role_session_name text,
    bedrock_batch_role_arn text,
    bedrock_project_id text,
    bedrock_batch_s3_config_json text,
    bedrock_endpoints_json text,
    bedrock_mantle_access_key text,
    bedrock_mantle_secret_key text,
    bedrock_mantle_session_token text,
    bedrock_mantle_region text,
    bedrock_mantle_role_arn text,
    bedrock_mantle_external_id text,
    bedrock_mantle_role_session_name text,
    bedrock_mantle_project_id text,
    bedrock_mantle_endpoints_json text,
    sagemaker_access_key text,
    sagemaker_secret_key text,
    sagemaker_session_token text,
    sagemaker_region text,
    sagemaker_role_arn text,
    sagemaker_external_id text,
    sagemaker_role_session_name text,
    sagemaker_endpoints_json text,
    vllm_url text,
    vllm_model_name character varying(255),
    replicate_use_deployments_endpoint boolean,
    ollama_url text,
    sgl_url text,
    cloudflare_account_id text,
    anthropic_workload_identity_json text,
    databricks_workspace_url text,
    databricks_client_id text,
    databricks_client_secret text,
    databricks_api_format character varying(50),
    databricks_forward_gateway_tags boolean,
    databricks_scopes text,
    use_for_batch_api boolean DEFAULT false,
    disable_content_logging boolean,
    use_anthropic_endpoints boolean DEFAULT false,
    use_openai_endpoints boolean DEFAULT false,
    service_tier character varying(50),
    status character varying(50) DEFAULT 'unknown'::character varying,
    description text,
    encryption_status character varying(20) DEFAULT 'plain_text'::character varying,
    oauth_token_url text,
    oauth_client_id text,
    oauth_client_secret text,
    oauth_private_key text,
    oauth_settings_json text
);
CREATE SEQUENCE public.config_keys_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.config_keys_id_seq OWNED BY public.config_keys.id;
CREATE TABLE public.config_log_store (
    id bigint NOT NULL,
    enabled boolean,
    type character varying(50) NOT NULL,
    config text,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);
CREATE SEQUENCE public.config_log_store_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.config_log_store_id_seq OWNED BY public.config_log_store.id;
CREATE TABLE public.config_mcp_clients (
    id bigint NOT NULL,
    client_id character varying(255) NOT NULL,
    name character varying(255) NOT NULL,
    description character varying(255) DEFAULT ''::character varying,
    endpoint_slug character varying(255),
    is_code_mode_client boolean DEFAULT false,
    connection_type character varying(20) NOT NULL,
    connection_string text,
    stdio_config_json text,
    tls_config_json text,
    tools_to_execute_json text,
    tools_to_auto_execute_json text,
    prompts_to_expose_json text,
    resources_to_expose_json text,
    headers_json text,
    allowed_extra_headers_json text,
    is_ping_available boolean DEFAULT true,
    needs_session_stickiness boolean,
    require_public_target boolean DEFAULT false,
    tool_pricing_json text,
    tool_sync_interval bigint DEFAULT 0,
    tool_execution_timeout bigint DEFAULT 0,
    max_instructions_length bigint DEFAULT 0,
    per_user_discovery boolean,
    pending_verification boolean DEFAULT false,
    max_protocol_version character varying(20) DEFAULT ''::character varying,
    discovered_tools_json text,
    tool_name_mapping_json text,
    discovered_tool_details_json text,
    discovered_instructions text,
    discovered_resources_json text,
    discovered_resource_templates_json text,
    discovered_prompts_json text,
    auth_type character varying(20) DEFAULT 'headers'::character varying,
    oauth_config_id character varying(255),
    per_user_header_keys_json text,
    token_exchange_json text,
    client_credentials_json text,
    aws_sigv4_json text,
    allow_on_all_virtual_keys boolean DEFAULT false,
    disabled boolean DEFAULT false,
    pending_oauth_config_json text,
    openapi_spec text,
    openapi_config_json text,
    config_hash character varying(255),
    encryption_status character varying(20) DEFAULT 'plain_text'::character varying,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    server_type_on_slug character varying(16) DEFAULT ''::character varying
);
CREATE SEQUENCE public.config_mcp_clients_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.config_mcp_clients_id_seq OWNED BY public.config_mcp_clients.id;
CREATE TABLE public.config_models (
    id text NOT NULL,
    provider_id bigint NOT NULL,
    name text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);
CREATE TABLE public.config_plugins (
    id bigint NOT NULL,
    name character varying(255) NOT NULL,
    enabled boolean,
    path text,
    config_json text,
    created_at timestamp with time zone NOT NULL,
    version smallint DEFAULT 1 NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    is_custom boolean DEFAULT false NOT NULL,
    placement character varying(20),
    exec_order bigint,
    config_hash character varying(255),
    encryption_status character varying(20) DEFAULT 'plain_text'::character varying
);
CREATE SEQUENCE public.config_plugins_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;
ALTER SEQUENCE public.config_plugins_id_seq OWNED BY public.config_plugins.id;
CREATE TABLE public.config_providers (
    id bigint NOT NULL,
    name character varying(50) NOT NULL,
    network_config_json text,
    concurrency_buffer_json text,
    proxy_config_json text,
    custom_provider_config_json text,
    open_ai_config_json text,
    prompt_cache_json text,
    injected_tools_json text,
    passthrough_json text,
