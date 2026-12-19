-- Full MSSQL Schema exported from AresModelShop (Tables, PK/UQ, Indexes, Checks, Foreign Keys)
IF DB_ID(N'AresModelShop') IS NULL CREATE DATABASE [AresModelShop];
GO
USE [AresModelShop];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE dbo.[abandoned_cart] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [email] NVARCHAR(255) NULL,
  [items_json] NVARCHAR(MAX) NULL,
  [last_seen] DATETIME2(6) NULL,
  [name] NVARCHAR(255) NULL,
  [reminded_at] DATETIME2(6) NULL,
  [subtotal] BIGINT NOT NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[address] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [city] NVARCHAR(255) NULL,
  [district] NVARCHAR(255) NULL,
  [is_default] BIT NOT NULL,
  [label] NVARCHAR(255) NULL,
  [line] NVARCHAR(255) NULL,
  [phone] NVARCHAR(255) NULL,
  [receiver_name] NVARCHAR(255) NULL,
  [ward] NVARCHAR(255) NULL,
  [user_id] BIGINT NOT NULL
);

CREATE TABLE dbo.[app_setting] (
  [k] NVARCHAR(255) NOT NULL,
  [v] NVARCHAR(MAX) NULL
);

CREATE TABLE dbo.[auction] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [bid_count] INT NOT NULL,
  [brand_name] NVARCHAR(255) NULL,
  [cancelled] BIT NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [current_price] BIGINT NOT NULL,
  [description] NVARCHAR(3000) NULL,
  [end_time] DATETIME2(6) NULL,
  [finalized] BIT NOT NULL,
  [mileage] NVARCHAR(255) NULL,
  [min_increment] BIGINT NOT NULL,
  [order_code] NVARCHAR(255) NULL,
  [product_id] BIGINT NULL,
  [sku] NVARCHAR(64) NULL,
  [start_price] BIGINT NOT NULL,
  [start_time] DATETIME2(6) NULL,
  [stock_reserved] BIT NULL CONSTRAINT [DF_auction_stock_reserved] DEFAULT (0),
  [title] NVARCHAR(255) NULL,
  [variant_id] BIGINT NULL,
  [model_year] INT NULL,
  [winner_id] BIGINT NULL
);

CREATE TABLE dbo.[auction_images] (
  [auction_id] BIGINT NOT NULL,
  [images] NVARCHAR(255) NULL,
  [images_order] INT NOT NULL
);

CREATE TABLE dbo.[auction_proxy_bid] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [max_amount] BIGINT NOT NULL,
  [updated_at] DATETIME2(6) NULL,
  [auction_id] BIGINT NOT NULL,
  [user_id] BIGINT NOT NULL
);

CREATE TABLE dbo.[auction_specs] (
  [auction_id] BIGINT NOT NULL,
  [spec_value] NVARCHAR(255) NULL,
  [spec_key] NVARCHAR(255) NOT NULL
);

CREATE TABLE dbo.[audit_log] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [actor] NVARCHAR(255) NULL,
  [created_at] DATETIME2(6) NULL,
  [method] NVARCHAR(255) NULL,
  [path] NVARCHAR(255) NULL,
  [role] NVARCHAR(255) NULL,
  [status] INT NULL,
  [summary] NVARCHAR(500) NULL
);

CREATE TABLE dbo.[banner] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [active] BIT NOT NULL,
  [end_at] DATETIME2(6) NULL,
  [image] NVARCHAR(255) NULL,
  [kicker] NVARCHAR(255) NULL,
  [link] NVARCHAR(255) NULL,
  [position] NVARCHAR(255) NULL,
  [sort_order] INT NOT NULL,
  [start_at] DATETIME2(6) NULL,
  [subtitle] NVARCHAR(255) NULL,
  [title] NVARCHAR(255) NULL
);

CREATE TABLE dbo.[bid] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [amount] BIGINT NOT NULL,
  [bidder_name] NVARCHAR(255) NULL,
  [created_at] DATETIME2(6) NULL,
  [auction_id] BIGINT NOT NULL,
  [user_id] BIGINT NOT NULL
);

CREATE TABLE dbo.[bot_channel_links] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [chat_id] NVARCHAR(128) NOT NULL,
  [external_name] NVARCHAR(160) NULL,
  [external_user_id] NVARCHAR(128) NOT NULL,
  [linked_at] DATETIME2(6) NULL,
  [notify_alerts] BIT NULL,
  [notify_auctions] BIT NULL,
  [notify_orders] BIT NULL,
  [platform] NVARCHAR(24) NOT NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[bot_log] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [answer] NVARCHAR(4000) NULL,
  [created_at] DATETIME2(6) NULL,
  [feedback] INT NULL,
  [intent] NVARCHAR(255) NULL,
  [matched] BIT NULL,
  [model_used] NVARCHAR(80) NULL,
  [product_id] BIGINT NULL,
  [question] NVARCHAR(1000) NULL,
  [session] NVARCHAR(255) NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[bot_message_logs] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [action_taken] NVARCHAR(120) NULL,
  [actor_role] NVARCHAR(24) NULL,
  [chat_id] NVARCHAR(128) NULL,
  [created_at] DATETIME2(6) NULL,
  [direction] NVARCHAR(16) NOT NULL,
  [external_user_id] NVARCHAR(128) NULL,
  [message_text] NVARCHAR(4000) NULL,
  [platform] NVARCHAR(24) NOT NULL,
  [sender_name] NVARCHAR(160) NULL
);

CREATE TABLE dbo.[bot_outbox_jobs] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [actor_role] NVARCHAR(24) NULL,
  [attempts] INT NOT NULL,
  [buttons_json] NVARCHAR(2000) NULL,
  [chat_id] NVARCHAR(128) NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [image_url] NVARCHAR(500) NULL,
  [kind] NVARCHAR(64) NULL,
  [last_error] NVARCHAR(500) NULL,
  [max_attempts] INT NOT NULL,
  [next_retry_at] DATETIME2(6) NULL,
  [platform] NVARCHAR(24) NOT NULL,
  [sent_at] DATETIME2(6) NULL,
  [status] NVARCHAR(16) NOT NULL,
  [text] NVARCHAR(4000) NULL
);

CREATE TABLE dbo.[brand] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [country] NVARCHAR(255) NULL,
  [description] NVARCHAR(1000) NULL,
  [logo_url] NVARCHAR(255) NULL,
  [name] NVARCHAR(255) NULL
);

CREATE TABLE dbo.[bundle] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [active] BIT NOT NULL,
  [bundle_price] BIGINT NOT NULL,
  [buy_qty] INT NOT NULL,
  [description] NVARCHAR(1000) NULL,
  [get_qty] INT NOT NULL,
  [kind] NVARCHAR(255) NULL,
  [sort_order] INT NOT NULL,
  [title] NVARCHAR(255) NULL
);

CREATE TABLE dbo.[bundle_product_ids] (
  [bundle_id] BIGINT NOT NULL,
  [product_ids] BIGINT NULL
);

CREATE TABLE dbo.[category] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [code] NVARCHAR(255) NULL,
  [grp] NVARCHAR(255) NULL,
  [image] NVARCHAR(255) NULL,
  [name] NVARCHAR(255) NULL,
  [sort_order] INT NOT NULL
);

CREATE TABLE dbo.[chat_intent] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [active] BIT NULL,
  [answer] NVARCHAR(3000) NULL,
  [hits] INT NULL,
  [keywords] NVARCHAR(1000) NULL,
  [name] NVARCHAR(255) NULL,
  [quick_replies] NVARCHAR(500) NULL,
  [sort_order] INT NULL,
  [updated_at] DATETIME2(6) NULL
);

CREATE TABLE dbo.[chat_message] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [content] NVARCHAR(2000) NULL,
  [created_at] DATETIME2(6) NULL,
  [customer_name] NVARCHAR(255) NULL,
  [from_admin] BIT NOT NULL,
  [session_id] NVARCHAR(255) NULL
);

CREATE TABLE dbo.[customer_order_timeline] (
  [customer_order_id] BIGINT NOT NULL,
  [timeline] DATETIME2(6) NULL,
  [timeline_key] NVARCHAR(255) NOT NULL
);

CREATE TABLE dbo.[email_log] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [body] NVARCHAR(MAX) NULL,
  [created_at] DATETIME2(6) NULL,
  [delivery_status] NVARCHAR(255) NULL,
  [kind] NVARCHAR(255) NULL,
  [sent_at] DATETIME2(6) NULL,
  [subject] NVARCHAR(255) NULL,
  [to_addr] NVARCHAR(255) NULL
);

CREATE TABLE dbo.[flash_sale] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [active] BIT NOT NULL,
  [end_time] DATETIME2(6) NULL,
  [product_id] BIGINT NULL,
  [product_name] NVARCHAR(255) NULL,
  [quota] INT NOT NULL,
  [sale_price] BIGINT NOT NULL,
  [sold] INT NOT NULL,
  [start_time] DATETIME2(6) NULL,
  [variant_id] BIGINT NULL
);

CREATE TABLE dbo.[garage_item] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [acquired_date] DATE NULL,
  [brand_name] NVARCHAR(255) NULL,
  [condition_grade] NVARCHAR(32) NULL,
  [created_at] DATETIME2(6) NULL,
  [edition_number] NVARCHAR(255) NULL,
  [estimated_value] BIGINT NOT NULL,
  [for_trade] BIT NOT NULL,
  [image_url] NVARCHAR(255) NULL,
  [notes] NVARCHAR(1000) NULL,
  [order_code] NVARCHAR(255) NULL,
  [product_id] BIGINT NULL,
  [purchase_price] BIGINT NOT NULL,
  [scale] NVARCHAR(255) NULL,
  [shelf_name] NVARCHAR(255) NULL,
  [title] NVARCHAR(255) NOT NULL,
  [user_id] BIGINT NOT NULL
);

CREATE TABLE dbo.[gift_card] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [active] BIT NOT NULL,
  [balance] BIGINT NOT NULL,
  [buyer_user_id] BIGINT NULL,
  [code] NVARCHAR(255) NULL,
  [created_at] DATETIME2(6) NULL,
  [expires_at] DATETIME2(6) NULL,
  [initial] BIGINT NOT NULL,
  [message] NVARCHAR(255) NULL,
  [payment_ref] NVARCHAR(255) NULL,
  [recipient_email] NVARCHAR(255) NULL,
  [redeemed_by_user_id] BIGINT NULL
);

CREATE TABLE dbo.[job_run] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [job] NVARCHAR(255) NULL,
  [ms] BIGINT NULL,
  [ok] BIT NULL,
  [result] NVARCHAR(1000) NULL,
  [started_at] DATETIME2(6) NULL,
  [trigger] NVARCHAR(255) NULL
);

CREATE TABLE dbo.[journal_articles] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [author_name] NVARCHAR(120) NULL,
  [category] NVARCHAR(32) NULL,
  [content] NVARCHAR(MAX) NULL,
  [cover_image] NVARCHAR(500) NULL,
  [created_at] DATETIME2(6) NULL,
  [excerpt] NVARCHAR(1000) NULL,
  [featured] BIT NOT NULL,
  [issue_number] INT NULL,
  [likes_count] INT NOT NULL,
  [published] BIT NOT NULL,
  [published_at] DATETIME2(6) NULL,
  [slug] NVARCHAR(160) NOT NULL,
  [tagged_product_ids] NVARCHAR(500) NULL,
  [title] NVARCHAR(220) NOT NULL,
  [updated_at] DATETIME2(6) NULL,
  [video_url] NVARCHAR(500) NULL,
  [views_count] INT NOT NULL
);

CREATE TABLE dbo.[journal_comments] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [article_id] BIGINT NOT NULL,
  [author_name] NVARCHAR(120) NULL,
  [content] NVARCHAR(1500) NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[lookbook] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [accent] NVARCHAR(255) NULL,
  [active] BIT NULL,
  [cover] NVARCHAR(255) NULL,
  [created_at] DATETIME2(6) NULL,
  [description] NVARCHAR(3000) NULL,
  [slug] NVARCHAR(255) NULL,
  [sort_order] INT NULL,
  [subtitle] NVARCHAR(255) NULL,
  [title] NVARCHAR(255) NULL
);

CREATE TABLE dbo.[lookbook_product_ids] (
  [lookbook_id] BIGINT NOT NULL,
  [product_ids] BIGINT NULL,
  [product_ids_order] INT NOT NULL
);

CREATE TABLE dbo.[mission_claims] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [badge_title] NVARCHAR(120) NULL,
  [claimed_at] DATETIME2(6) NULL,
  [mission_code] NVARCHAR(64) NOT NULL,
  [reward_points] INT NOT NULL,
  [user_id] BIGINT NOT NULL
);

CREATE TABLE dbo.[notification] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [body] NVARCHAR(1000) NULL,
  [created_at] DATETIME2(6) NULL,
  [kind] NVARCHAR(255) NULL,
  [link] NVARCHAR(255) NULL,
  [read] BIT NOT NULL,
  [title] NVARCHAR(255) NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[order_item] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [flash_sale] BIT NOT NULL,
  [image] NVARCHAR(255) NULL,
  [options] NVARCHAR(500) NULL,
  [product_id] BIGINT NULL,
  [product_name] NVARCHAR(255) NULL,
  [quantity] INT NOT NULL,
  [sku] NVARCHAR(255) NULL,
  [unit_price] BIGINT NOT NULL,
  [variant_id] BIGINT NULL,
  [variant_name] NVARCHAR(255) NULL,
  [warranty_months] INT NOT NULL,
  [order_id] BIGINT NULL
);

CREATE TABLE dbo.[order_note] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [author] NVARCHAR(255) NULL,
  [created_at] DATETIME2(6) NULL,
  [order_id] BIGINT NULL,
  [text] NVARCHAR(2000) NULL
);

CREATE TABLE dbo.[order_risk_reviews] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [decision] NVARCHAR(24) NULL,
  [order_code] NVARCHAR(40) NULL,
  [order_id] BIGINT NOT NULL,
  [reasons] NVARCHAR(1500) NULL,
  [review_note] NVARCHAR(1000) NULL,
  [reviewed_by] NVARCHAR(120) NULL,
  [risk_level] NVARCHAR(16) NULL,
  [risk_score] INT NOT NULL,
  [updated_at] DATETIME2(6) NULL
);

CREATE TABLE dbo.[orders] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [bundle_discount] BIGINT NULL,
  [buyer_name] NVARCHAR(255) NULL,
  [cancel_reason] NVARCHAR(255) NULL,
  [carrier_name] NVARCHAR(255) NULL,
  [cash_change] BIGINT NULL,
  [cash_given] BIGINT NULL,
  [channel] NVARCHAR(255) NULL,
  [city] NVARCHAR(255) NULL,
  [code] NVARCHAR(255) NULL,
  [commission_amount] BIGINT NULL,
  [commission_rate] FLOAT NULL,
  [commission_status] NVARCHAR(255) NULL,
  [company_address] NVARCHAR(255) NULL,
  [company_email] NVARCHAR(255) NULL,
  [company_name] NVARCHAR(255) NULL,
  [company_tax_code] NVARCHAR(255) NULL,
  [created_at] DATETIME2(6) NULL,
  [credit_used] BIGINT NULL,
  [discount] BIGINT NOT NULL,
  [email] NVARCHAR(255) NULL,
  [eta_from] DATE NULL,
  [eta_to] DATE NULL,
  [gift_fee] BIGINT NULL,
  [gift_message] NVARCHAR(300) NULL,
  [gift_wrap] BIT NULL,
  [guest] BIT NULL,
  [has_hazardous] BIT NULL,
  [hazardous_fee] BIGINT NULL,
  [hazardous_note] NVARCHAR(500) NULL,
  [installment_months] INT NOT NULL,
  [manager_approved_by] NVARCHAR(255) NULL,
  [manager_discount_amount] BIGINT NULL,
  [manager_discount_reason] NVARCHAR(255) NULL,
  [monthly_installment] BIGINT NOT NULL,
  [note] NVARCHAR(1000) NULL,
  [paid_amount] BIGINT NOT NULL,
  [paid_at] DATETIME2(6) NULL,
  [payment_method] NVARCHAR(32) NULL,
  [payment_status] NVARCHAR(255) NULL,
  [phone] NVARCHAR(255) NULL,
  [points_discount] BIGINT NOT NULL,
  [points_earned] INT NOT NULL,
  [points_used] INT NOT NULL,
  [pos_payment_method] NVARCHAR(255) NULL,
  [promo_code] NVARCHAR(255) NULL,
  [refunded_amount] BIGINT NULL,
  [require_vat_invoice] BIT NULL,
  [shift_id] BIGINT NULL,
  [shipping_address] NVARCHAR(255) NULL,
  [shipping_distance_km] FLOAT NULL,
  [shipping_fee] BIGINT NOT NULL,
  [shipping_method] NVARCHAR(255) NULL,
  [staff_id] BIGINT NULL,
  [staff_name] NVARCHAR(255) NULL,
  [status] NVARCHAR(255) NULL,
  [subtotal] BIGINT NOT NULL,
  [total] BIGINT NOT NULL,
  [transaction_ref] NVARCHAR(255) NULL,
  [vat_amount] BIGINT NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[password_reset_token] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [code] NVARCHAR(12) NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [email] NVARCHAR(255) NOT NULL,
  [expires_at] DATETIME2(6) NOT NULL,
  [used] BIT NOT NULL
);

CREATE TABLE dbo.[payment_transactions] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [amount] BIGINT NOT NULL,
  [content] NVARCHAR(500) NULL,
  [created_at] DATETIME2(6) NULL,
  [external_id] NVARCHAR(120) NOT NULL,
  [order_code] NVARCHAR(255) NULL,
  [provider] NVARCHAR(20) NOT NULL,
  [raw_payload] NVARCHAR(MAX) NULL,
  [result] NVARCHAR(40) NULL
);

CREATE TABLE dbo.[point_tx] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [delta] INT NOT NULL,
  [reason] NVARCHAR(255) NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[pos_shifts] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [bank_qr_sales] BIGINT NOT NULL,
  [card_sales] BIGINT NOT NULL,
  [cash_difference] BIGINT NULL,
  [cash_sales] BIGINT NOT NULL,
  [closing_cash] BIGINT NULL,
  [created_at] DATETIME2(6) NULL,
  [end_time] DATETIME2(6) NULL,
  [expected_cash] BIGINT NOT NULL,
  [item_count] INT NOT NULL,
  [notes] NVARCHAR(2000) NULL,
  [opening_cash] BIGINT NOT NULL,
  [order_count] INT NOT NULL,
  [other_sales] BIGINT NOT NULL,
  [shift_code] NVARCHAR(255) NOT NULL,
  [staff_email] NVARCHAR(255) NULL,
  [staff_id] BIGINT NULL,
  [staff_name] NVARCHAR(255) NULL,
  [start_time] DATETIME2(6) NULL,
  [status] NVARCHAR(255) NULL,
  [total_sales] BIGINT NOT NULL
);

CREATE TABLE dbo.[pre_order] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [deposit] BIGINT NULL,
  [email] NVARCHAR(255) NULL,
  [name] NVARCHAR(255) NULL,
  [note] NVARCHAR(255) NULL,
  [notified_at] DATETIME2(6) NULL,
  [phone] NVARCHAR(255) NULL,
  [product_id] BIGINT NULL,
  [product_name] NVARCHAR(255) NULL,
  [qty] INT NULL,
  [status] NVARCHAR(255) NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[price_history] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [old_price] BIGINT NULL,
  [price] BIGINT NOT NULL,
  [product_id] BIGINT NOT NULL,
  [recorded_at] DATETIME2(6) NULL,
  [source] NVARCHAR(32) NULL
);

CREATE TABLE dbo.[product] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [active] BIT NOT NULL,
  [age_min] INT NOT NULL,
  [base_color] NVARCHAR(255) NULL,
  [created_at] DATETIME2(6) NULL,
  [description] NVARCHAR(3000) NULL,
  [featured] BIT NOT NULL,
  [grp] NVARCHAR(255) NULL,
  [has_variants] BIT NOT NULL,
  [hazardous] BIT NULL,
  [hazardous_fee] BIGINT NULL,
  [is_new] BIT NOT NULL,
  [material] NVARCHAR(255) NULL,
  [name] NVARCHAR(255) NULL,
  [old_price] BIGINT NULL,
  [preorder] BIT NULL,
  [preorder_deposit] BIGINT NULL,
  [price] BIGINT NOT NULL,
  [rating] FLOAT NOT NULL,
  [release_date] DATE NULL,
  [review_count] INT NOT NULL,
  [scale] NVARCHAR(255) NULL,
  [sku] NVARCHAR(64) NULL,
  [sold] INT NOT NULL,
  [stock] INT NOT NULL,
  [type] NVARCHAR(255) NULL,
  [video_url] NVARCHAR(255) NULL,
  [view360] NVARCHAR(255) NULL,
  [warranty_months] INT NOT NULL,
  [brand_id] BIGINT NULL
);

CREATE TABLE dbo.[product_images] (
  [product_id] BIGINT NOT NULL,
  [images] NVARCHAR(255) NULL,
  [images_order] INT NOT NULL
);

CREATE TABLE dbo.[product_specs] (
  [product_id] BIGINT NOT NULL,
  [spec_value] NVARCHAR(255) NULL,
  [spec_key] NVARCHAR(255) NOT NULL
);

CREATE TABLE dbo.[product_variant] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [active] BIT NOT NULL,
  [color] NVARCHAR(255) NULL,
  [image] NVARCHAR(255) NULL,
  [name] NVARCHAR(255) NULL,
  [old_price] BIGINT NULL,
  [price] BIGINT NOT NULL,
  [stock] INT NOT NULL,
  [product_id] BIGINT NOT NULL
);

CREATE TABLE dbo.[product_view] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [count] INT NULL,
  [product_id] BIGINT NULL,
  [user_id] BIGINT NULL,
  [viewed_at] DATETIME2(6) NULL
);

CREATE TABLE dbo.[promotion] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [active] BIT NOT NULL,
  [amount] BIGINT NOT NULL,
  [banner_color] NVARCHAR(255) NULL,
  [code] NVARCHAR(255) NULL,
  [description] NVARCHAR(1000) NULL,
  [discount_percent] INT NOT NULL,
  [end_date] DATE NULL,
  [is_public] BIT NOT NULL,
  [kind] NVARCHAR(255) NULL,
  [max_discount] BIGINT NOT NULL,
  [min_order] BIGINT NOT NULL,
  [start_date] DATE NULL,
  [title] NVARCHAR(255) NULL,
  [usage_limit] INT NOT NULL,
  [used_count] INT NOT NULL
);

CREATE TABLE dbo.[purchase_order] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [items_json] NVARCHAR(MAX) NULL,
  [note] NVARCHAR(255) NULL,
  [received_at] DATETIME2(6) NULL,
  [status] NVARCHAR(255) NULL,
  [supplier] NVARCHAR(255) NULL,
  [total_cost] BIGINT NOT NULL
);

CREATE TABLE dbo.[question] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [answer] NVARCHAR(2000) NULL,
  [answered_at] DATETIME2(6) NULL,
  [answered_by] NVARCHAR(255) NULL,
  [author_name] NVARCHAR(255) NULL,
  [created_at] DATETIME2(6) NULL,
  [product_id] BIGINT NULL,
  [product_name] NVARCHAR(255) NULL,
  [question] NVARCHAR(1000) NULL,
  [visible] BIT NOT NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[rc_custom_builds] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [author_name] NVARCHAR(120) NULL,
  [battery_product_id] BIGINT NULL,
  [bundle_discount] BIGINT NOT NULL,
  [chassis_product_id] BIGINT NULL,
  [compatibility_summary] NVARCHAR(1000) NULL,
  [created_at] DATETIME2(6) NULL,
  [estimated_top_speed_kmh] INT NOT NULL,
  [is_public] BIT NOT NULL,
  [likes_count] INT NOT NULL,
  [part_product_id] BIGINT NULL,
  [power_rating] NVARCHAR(40) NULL,
  [remote_product_id] BIGINT NULL,
  [share_code] NVARCHAR(32) NOT NULL,
  [title] NVARCHAR(180) NOT NULL,
  [total_price] BIGINT NOT NULL,
  [user_id] BIGINT NULL,
  [wheel_product_id] BIGINT NULL
);

CREATE TABLE dbo.[referral] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [code] NVARCHAR(255) NULL,
  [created_at] DATETIME2(6) NULL,
  [max_uses] INT NOT NULL,
  [owner_user_id] BIGINT NULL,
  [reward_points] INT NOT NULL,
  [uses] INT NOT NULL
);

CREATE TABLE dbo.[return_request] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [admin_note] NVARCHAR(1000) NULL,
  [created_at] DATETIME2(6) NULL,
  [customer_name] NVARCHAR(255) NULL,
  [kind] NVARCHAR(255) NULL,
  [order_code] NVARCHAR(255) NULL,
  [reason] NVARCHAR(1000) NULL,
  [refund_amount] BIGINT NOT NULL,
  [status] NVARCHAR(255) NULL,
  [updated_at] DATETIME2(6) NULL,
  [order_id] BIGINT NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[return_request_images] (
  [return_request_id] BIGINT NOT NULL,
  [images] NVARCHAR(255) NULL,
  [images_order] INT NOT NULL
);

CREATE TABLE dbo.[review] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [approved] BIT NOT NULL,
  [author_name] NVARCHAR(255) NULL,
  [comment] NVARCHAR(2000) NULL,
  [created_at] DATETIME2(6) NULL,
  [helpful] INT NULL,
  [product_id] BIGINT NULL,
  [product_name] NVARCHAR(255) NULL,
  [rating] INT NOT NULL,
  [variant_name] NVARCHAR(255) NULL,
  [verified] BIT NOT NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[review_images] (
  [review_id] BIGINT NOT NULL,
  [images] NVARCHAR(255) NULL,
  [images_order] INT NOT NULL
);

CREATE TABLE dbo.[review_vote] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [helpful] BIT NOT NULL,
  [review_id] BIGINT NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[saved_cart] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [items_json] NVARCHAR(MAX) NULL,
  [name] NVARCHAR(255) NULL,
  [updated_at] DATETIME2(6) NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[staff_commission_tx] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [amount] BIGINT NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [created_by] NVARCHAR(255) NULL,
  [note] NVARCHAR(1000) NULL,
  [order_code] NVARCHAR(255) NULL,
  [order_id] BIGINT NULL,
  [rate] FLOAT NOT NULL,
  [staff_id] BIGINT NULL,
  [staff_name] NVARCHAR(255) NULL,
  [tx_type] NVARCHAR(255) NULL
);

CREATE TABLE dbo.[staff_debts] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [amount] BIGINT NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [created_by] NVARCHAR(255) NULL,
  [debt_type] NVARCHAR(255) NULL,
  [due_date] DATE NULL,
  [paid_amount] BIGINT NOT NULL,
  [payment_history_json] NVARCHAR(4000) NULL,
  [reason] NVARCHAR(2000) NULL,
  [remaining_amount] BIGINT NOT NULL,
  [staff_email] NVARCHAR(255) NULL,
  [staff_id] BIGINT NULL,
  [staff_name] NVARCHAR(255) NULL,
  [status] NVARCHAR(255) NULL,
  [updated_at] DATETIME2(6) NULL
);

CREATE TABLE dbo.[stock_movement] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [after] INT NOT NULL,
  [by_user] NVARCHAR(255) NULL,
  [created_at] DATETIME2(6) NULL,
  [delta] INT NOT NULL,
  [product_id] BIGINT NULL,
  [product_name] NVARCHAR(255) NULL,
  [reason] NVARCHAR(255) NULL,
  [variant_id] BIGINT NULL
);

CREATE TABLE dbo.[stock_notify] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [email] NVARCHAR(255) NULL,
  [product_id] BIGINT NULL,
  [sent] BIT NULL
);

CREATE TABLE dbo.[subscriber] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [email] NVARCHAR(255) NULL
);

CREATE TABLE dbo.[ticket] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [category] NVARCHAR(255) NULL,
  [code] NVARCHAR(255) NULL,
  [created_at] DATETIME2(6) NULL,
  [order_code] NVARCHAR(255) NULL,
  [status] NVARCHAR(255) NULL,
  [subject] NVARCHAR(255) NULL,
  [updated_at] DATETIME2(6) NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[ticket_message] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [author] NVARCHAR(255) NULL,
  [content] NVARCHAR(3000) NULL,
  [created_at] DATETIME2(6) NULL,
  [from_staff] BIT NOT NULL,
  [ticket_id] BIGINT NULL
);

CREATE TABLE dbo.[ticket_message_attachments] (
  [ticket_message_id] BIGINT NOT NULL,
  [attachments] NVARCHAR(255) NULL
);

CREATE TABLE dbo.[trade_listings] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [admin_note] NVARCHAR(1000) NULL,
  [asking_price] BIGINT NOT NULL,
  [brand_name] NVARCHAR(100) NULL,
  [condition_grade] NVARCHAR(32) NULL,
  [created_at] DATETIME2(6) NULL,
  [description] NVARCHAR(2000) NULL,
  [desired_trade] NVARCHAR(500) NULL,
  [garage_item_id] BIGINT NULL,
  [image_url] NVARCHAR(500) NULL,
  [listing_type] NVARCHAR(24) NULL,
  [scale] NVARCHAR(32) NULL,
  [status] NVARCHAR(32) NULL,
  [title] NVARCHAR(200) NOT NULL,
  [updated_at] DATETIME2(6) NULL,
  [verified_grade] NVARCHAR(120) NULL,
  [seller_id] BIGINT NULL
);

CREATE TABLE dbo.[trade_offers] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [cash_top_up] BIGINT NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [listing_id] BIGINT NOT NULL,
  [message] NVARCHAR(1000) NULL,
  [offer_type] NVARCHAR(24) NULL,
  [offered_item_title] NVARCHAR(200) NULL,
  [status] NVARCHAR(24) NULL,
  [buyer_id] BIGINT NULL
);

CREATE TABLE dbo.[user_pref] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [k] NVARCHAR(255) NULL,
  [updated_at] DATETIME2(6) NULL,
  [user_id] BIGINT NULL,
  [v] NVARCHAR(4000) NULL
);

CREATE TABLE dbo.[user_tags] (
  [user_id] BIGINT NOT NULL,
  [tags] NVARCHAR(255) NULL
);

CREATE TABLE dbo.[users] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [auto_assign_orders] BIT NULL,
  [avatar_url] NVARCHAR(255) NULL,
  [birthday] DATE NULL,
  [birthday_year_claimed] INT NULL,
  [checkin_streak] INT NULL,
  [commission_rate] FLOAT NULL,
  [created_at] DATETIME2(6) NULL,
  [department] NVARCHAR(255) NULL,
  [email] NVARCHAR(255) NOT NULL,
  [employment_status] NVARCHAR(255) NULL,
  [facebook_id] NVARCHAR(128) NULL,
  [full_name] NVARCHAR(255) NULL,
  [garage_bio] NVARCHAR(500) NULL,
  [garage_public] BIT NULL,
  [garage_slug] NVARCHAR(64) NULL,
  [garage_title] NVARCHAR(120) NULL,
  [google_id] NVARCHAR(128) NULL,
  [hire_date] DATE NULL,
  [last_checkin] DATE NULL,
  [last_spin] DATE NULL,
  [locked] BIT NOT NULL,
  [monthly_sales_target] BIGINT NULL,
  [password] NVARCHAR(255) NULL,
  [phone] NVARCHAR(255) NULL,
  [points] INT NOT NULL,
  [preferred_payment] NVARCHAR(255) NULL,
  [provider] NVARCHAR(255) NULL,
  [referred_by] BIGINT NULL,
  [role] NVARCHAR(255) NULL,
  [staff_code] NVARCHAR(255) NULL,
  [staff_note] NVARCHAR(2000) NULL,
  [store_credit] BIGINT NULL,
  [tier] NVARCHAR(255) NULL,
  [total_commission_paid] BIGINT NULL,
  [totp_enabled] BIT NULL,
  [totp_secret] NVARCHAR(255) NULL,
  [vip_card_number] NVARCHAR(255) NULL,
  [email_verified] BIT NULL,
  [token_version] INT NULL,
  [base_salary] BIGINT NULL,
  [hourly_rate] BIGINT NULL,
  [meal_allowance] BIGINT NULL,
  [standard_work_days] INT NULL,
  [default_shift] NVARCHAR(32) NULL
);

CREATE TABLE dbo.[warehouse_stock] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [product_id] BIGINT NULL,
  [qty] INT NULL,
  [warehouse] NVARCHAR(255) NULL
);

CREATE TABLE dbo.[watch_alert] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [base_price] BIGINT NULL,
  [created_at] DATETIME2(6) NULL,
  [fired] BIT NULL,
  [kind] NVARCHAR(255) NULL,
  [product_id] BIGINT NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[workshop_bookings] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [code] NVARCHAR(32) NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [customer_name] NVARCHAR(120) NOT NULL,
  [estimated_cost] BIGINT NOT NULL,
  [final_cost] BIGINT NOT NULL,
  [model_name] NVARCHAR(200) NOT NULL,
  [notes] NVARCHAR(1500) NULL,
  [phone] NVARCHAR(32) NOT NULL,
  [preferred_date] DATE NULL,
  [preferred_slot] NVARCHAR(40) NULL,
  [service_type] NVARCHAR(40) NULL,
  [status] NVARCHAR(32) NULL,
  [technician_note] NVARCHAR(1500) NULL,
  [updated_at] DATETIME2(6) NULL,
  [user_id] BIGINT NULL
);

CREATE TABLE dbo.[staff_attendance] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [adjusted_by] NVARCHAR(255) NULL,
  [check_in_at] DATETIME2(6) NULL,
  [check_in_ip] NVARCHAR(255) NULL,
  [check_out_at] DATETIME2(6) NULL,
  [checkout_note] NVARCHAR(500) NULL,
  [created_at] DATETIME2(6) NULL,
  [early_leave_minutes] INT NULL,
  [late_minutes] INT NULL,
  [note] NVARCHAR(500) NULL,
  [overtime_minutes] INT NULL,
  [role] NVARCHAR(255) NULL,
  [shift_type] NVARCHAR(255) NULL,
  [staff_code] NVARCHAR(255) NULL,
  [staff_id] BIGINT NULL,
  [staff_name] NVARCHAR(255) NULL,
  [status] NVARCHAR(255) NULL,
  [work_date] DATE NULL,
  [work_mode] NVARCHAR(255) NULL,
  [work_units] FLOAT NULL,
  [worked_minutes] INT NULL
);

CREATE TABLE dbo.[staff_bonus_penalty] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [amount] BIGINT NOT NULL,
  [category] NVARCHAR(255) NULL,
  [created_at] DATETIME2(6) NULL,
  [created_by] NVARCHAR(255) NULL,
  [kind] NVARCHAR(255) NULL,
  [period_month] NVARCHAR(255) NULL,
  [reason] NVARCHAR(1000) NULL,
  [staff_id] BIGINT NULL,
  [staff_name] NVARCHAR(255) NULL
);

CREATE TABLE dbo.[staff_payrolls] (
  [id] BIGINT IDENTITY(1,1) NOT NULL,
  [allowance_amount] BIGINT NOT NULL,
  [attendance_bonus] BIGINT NOT NULL,
  [base_salary_config] BIGINT NOT NULL,
  [code] NVARCHAR(255) NULL,
  [commission_amount] BIGINT NOT NULL,
  [created_at] DATETIME2(6) NULL,
  [debt_deduction] BIGINT NOT NULL,
  [department] NVARCHAR(255) NULL,
  [kpi_bonus] BIGINT NOT NULL,
  [late_count] INT NOT NULL,
  [late_minutes] INT NOT NULL,
  [late_penalty] BIGINT NOT NULL,
  [manual_bonus] BIGINT NOT NULL,
  [manual_penalty] BIGINT NOT NULL,
  [monthly_sales] BIGINT NOT NULL,
  [net_salary] BIGINT NOT NULL,
  [note] NVARCHAR(1000) NULL,
  [overtime_hours] FLOAT NOT NULL,
  [overtime_pay] BIGINT NOT NULL,
  [paid_at] DATETIME2(6) NULL,
  [paid_by] NVARCHAR(255) NULL,
  [payment_method] NVARCHAR(255) NULL,
  [period_month] NVARCHAR(255) NULL,
  [prorated_base_salary] BIGINT NOT NULL,
  [role] NVARCHAR(255) NULL,
  [sales_target] BIGINT NOT NULL,
  [staff_code] NVARCHAR(255) NULL,
  [staff_id] BIGINT NULL,
  [staff_name] NVARCHAR(255) NULL,
  [standard_days] INT NOT NULL,
  [status] NVARCHAR(255) NULL,
  [worked_days] FLOAT NOT NULL,
  [worked_hours] FLOAT NOT NULL
);

ALTER TABLE dbo.[abandoned_cart] ADD CONSTRAINT [PK__abandone__3213E83F1696E998] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[address] ADD CONSTRAINT [PK__address__3213E83FED47FF61] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[app_setting] ADD CONSTRAINT [PK__app_sett__3BD01990DB26F54F] PRIMARY KEY CLUSTERED ([k]);
ALTER TABLE dbo.[auction] ADD CONSTRAINT [PK__auction__3213E83F047890DF] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[auction_images] ADD CONSTRAINT [PK__auction___02330F2DF8C89355] PRIMARY KEY CLUSTERED ([auction_id], [images_order]);
ALTER TABLE dbo.[auction_proxy_bid] ADD CONSTRAINT [PK__auction___3213E83F60AD2CD7] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[auction_proxy_bid] ADD CONSTRAINT [UK1maxsxmfscokv1nma7ax24rex] UNIQUE NONCLUSTERED ([auction_id], [user_id]);
ALTER TABLE dbo.[auction_specs] ADD CONSTRAINT [PK__auction___69C56A58374A6523] PRIMARY KEY CLUSTERED ([auction_id], [spec_key]);
ALTER TABLE dbo.[audit_log] ADD CONSTRAINT [PK__audit_lo__3213E83FC389A4F3] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[banner] ADD CONSTRAINT [PK__banner__3213E83FB0DC8262] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[bid] ADD CONSTRAINT [PK__bid__3213E83F7399F616] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[bot_channel_links] ADD CONSTRAINT [PK__bot_channel_links] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[bot_channel_links] ADD CONSTRAINT [uk_bot_link_platform_user] UNIQUE ([platform], [external_user_id]);
ALTER TABLE dbo.[bot_log] ADD CONSTRAINT [PK__bot_log__3213E83F356A0771] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[bot_message_logs] ADD CONSTRAINT [PK__bot_message_logs] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[bot_outbox_jobs] ADD CONSTRAINT [PK__bot_outbox_jobs] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[brand] ADD CONSTRAINT [PK__brand__3213E83F8C2E50B2] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[bundle] ADD CONSTRAINT [PK__bundle__3213E83F81EEAB24] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[category] ADD CONSTRAINT [PK__category__3213E83F0114FB91] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[chat_intent] ADD CONSTRAINT [PK__chat_int__3213E83F53F035E2] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[chat_message] ADD CONSTRAINT [PK__chat_mes__3213E83F142C6520] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[customer_order_timeline] ADD CONSTRAINT [PK__customer__242CD29295FE8EB9] PRIMARY KEY CLUSTERED ([customer_order_id], [timeline_key]);
ALTER TABLE dbo.[email_log] ADD CONSTRAINT [PK__email_lo__3213E83F5B0502C0] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[flash_sale] ADD CONSTRAINT [PK__flash_sa__3213E83F5BB3D768] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[garage_item] ADD CONSTRAINT [PK__garage_i__3213E83F75A4A9A7] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[gift_card] ADD CONSTRAINT [PK__gift_car__3213E83F1346F7A1] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[job_run] ADD CONSTRAINT [PK__job_run__3213E83FED33A00C] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[journal_articles] ADD CONSTRAINT [PK__journal___3213E83FB590D924] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[journal_comments] ADD CONSTRAINT [PK__journal___3213E83FAD998AB0] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[lookbook] ADD CONSTRAINT [PK__lookbook__3213E83F6B29819E] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[lookbook_product_ids] ADD CONSTRAINT [PK__lookbook__A5385CC98B7D9FD0] PRIMARY KEY CLUSTERED ([lookbook_id], [product_ids_order]);
ALTER TABLE dbo.[mission_claims] ADD CONSTRAINT [PK__mission___3213E83FC6D8C58D] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[mission_claims] ADD CONSTRAINT [UKoylerb455o40jot1pradi0sp5] UNIQUE NONCLUSTERED ([user_id], [mission_code]);
ALTER TABLE dbo.[notification] ADD CONSTRAINT [PK__notifica__3213E83FCC1F159F] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[order_item] ADD CONSTRAINT [PK__order_it__3213E83F2AA7CFC7] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[order_note] ADD CONSTRAINT [PK__order_no__3213E83FABFFB5B5] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[order_risk_reviews] ADD CONSTRAINT [PK__order_ri__3213E83FF817DC89] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[orders] ADD CONSTRAINT [PK__orders__3213E83F20DAC3E0] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[password_reset_token] ADD CONSTRAINT [PK__password__3213E83F8510E949] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[payment_transactions] ADD CONSTRAINT [PK__payment___3213E83F8BFADCEB] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[payment_transactions] ADD CONSTRAINT [uk_payment_tx_provider_ext] UNIQUE NONCLUSTERED ([provider], [external_id]);
ALTER TABLE dbo.[point_tx] ADD CONSTRAINT [PK__point_tx__3213E83FA06AB962] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[pos_shifts] ADD CONSTRAINT [PK__pos_shif__3213E83F9FBD1B12] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[pos_shifts] ADD CONSTRAINT [UK29vrv2gidgffjs7gn8l4oph10] UNIQUE NONCLUSTERED ([shift_code]);
ALTER TABLE dbo.[pre_order] ADD CONSTRAINT [PK__pre_orde__3213E83F94BC4DDE] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[price_history] ADD CONSTRAINT [PK__price_hi__3213E83FC2A17FD0] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[product] ADD CONSTRAINT [PK__product__3213E83FBC5CDDFC] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[product_images] ADD CONSTRAINT [PK__product___6AC6F498634191AC] PRIMARY KEY CLUSTERED ([product_id], [images_order]);
ALTER TABLE dbo.[product_specs] ADD CONSTRAINT [PK__product___013091ED21021589] PRIMARY KEY CLUSTERED ([product_id], [spec_key]);
ALTER TABLE dbo.[product_variant] ADD CONSTRAINT [PK__product___3213E83FD590448A] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[product_view] ADD CONSTRAINT [PK__product___3213E83F52852410] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[promotion] ADD CONSTRAINT [PK__promotio__3213E83F87DDCCA3] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[purchase_order] ADD CONSTRAINT [PK__purchase__3213E83FF25D65B7] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[question] ADD CONSTRAINT [PK__question__3213E83F01D440F6] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[rc_custom_builds] ADD CONSTRAINT [PK__rc_custo__3213E83FB32642A1] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[referral] ADD CONSTRAINT [PK__referral__3213E83FC7EF45B9] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[return_request] ADD CONSTRAINT [PK__return_r__3213E83FBA9C4613] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[return_request_images] ADD CONSTRAINT [PK__return_r__E992438CD988166B] PRIMARY KEY CLUSTERED ([return_request_id], [images_order]);
ALTER TABLE dbo.[review] ADD CONSTRAINT [PK__review__3213E83FFF807269] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[review_images] ADD CONSTRAINT [PK__review_i__4D4CB4FD9A18489B] PRIMARY KEY CLUSTERED ([review_id], [images_order]);
ALTER TABLE dbo.[review_vote] ADD CONSTRAINT [PK__review_v__3213E83F9C671900] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[saved_cart] ADD CONSTRAINT [PK__saved_ca__3213E83F25933B27] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[staff_commission_tx] ADD CONSTRAINT [PK__staff_co__3213E83F4172D0B4] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[staff_debts] ADD CONSTRAINT [PK__staff_de__3213E83FFA606A69] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[staff_attendance] ADD CONSTRAINT [PK_staff_attendance] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[staff_bonus_penalty] ADD CONSTRAINT [PK_staff_bonus_penalty] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[staff_payrolls] ADD CONSTRAINT [PK_staff_payrolls] PRIMARY KEY CLUSTERED ([id]);
CREATE UNIQUE INDEX [ux_staff_payrolls_code_notnull] ON dbo.[staff_payrolls] ([code]) WHERE ([code] IS NOT NULL);
CREATE INDEX [idx_staff_attendance_staff_date] ON dbo.[staff_attendance] ([staff_id], [work_date]);
CREATE INDEX [idx_staff_bp_staff_month] ON dbo.[staff_bonus_penalty] ([staff_id], [period_month]);
CREATE INDEX [idx_staff_payrolls_month] ON dbo.[staff_payrolls] ([period_month], [staff_id]);
ALTER TABLE dbo.[stock_movement] ADD CONSTRAINT [PK__stock_mo__3213E83F9B60F91E] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[stock_notify] ADD CONSTRAINT [PK__stock_no__3213E83F5BEA227D] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[subscriber] ADD CONSTRAINT [PK__subscrib__3213E83F3C0DF668] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[ticket] ADD CONSTRAINT [PK__ticket__3213E83F3F4436EE] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[ticket_message] ADD CONSTRAINT [PK__ticket_m__3213E83F9B18E4AA] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[trade_listings] ADD CONSTRAINT [PK__trade_li__3213E83FB05609ED] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[trade_offers] ADD CONSTRAINT [PK__trade_of__3213E83FC263DA0C] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[user_pref] ADD CONSTRAINT [PK__user_pre__3213E83FAA118274] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[users] ADD CONSTRAINT [PK__users__3213E83FDC7F8018] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[users] ADD CONSTRAINT [UK6j5t70rd2eub907qysjvvd76n] UNIQUE NONCLUSTERED ([email]);
ALTER TABLE dbo.[warehouse_stock] ADD CONSTRAINT [PK__warehous__3213E83F1EB7B6EA] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[watch_alert] ADD CONSTRAINT [PK__watch_al__3213E83F1A147FCE] PRIMARY KEY CLUSTERED ([id]);
ALTER TABLE dbo.[workshop_bookings] ADD CONSTRAINT [PK__workshop__3213E83F878A8806] PRIMARY KEY CLUSTERED ([id]);
CREATE INDEX [IDX3tij0p6y4x6g6nm9n35umhcjh] ON dbo.[bot_log] ([session]);
CREATE UNIQUE INDEX [UK3dka3ivrrjjsrhmqh2pxiiq5v] ON dbo.[brand] ([name]) WHERE ([name] IS NOT NULL);
CREATE UNIQUE INDEX [UKbawdtycxog3xnkc0pfnc7qyg6] ON dbo.[category] ([code]) WHERE ([code] IS NOT NULL);
CREATE INDEX [idx_garage_user] ON dbo.[garage_item] ([user_id]);
CREATE UNIQUE INDEX [UKccx1h4cyqyoxgjwl5wsactopg] ON dbo.[gift_card] ([code]) WHERE ([code] IS NOT NULL);
CREATE UNIQUE INDEX [UK6q9a4t1vm0vaus64yj6ycu5r0] ON dbo.[lookbook] ([slug]) WHERE ([slug] IS NOT NULL);
CREATE UNIQUE INDEX [UKhd14tyjog3c0pdpxadnw0krtw] ON dbo.[orders] ([code]) WHERE ([code] IS NOT NULL);
CREATE INDEX [idx_price_history_prod] ON dbo.[price_history] ([product_id], [recorded_at]);
CREATE UNIQUE INDEX [ux_product_sku_notnull] ON dbo.[product] ([sku]) WHERE ([sku] IS NOT NULL);
CREATE UNIQUE INDEX [UK94fwmvf4jp3wn3gfgawo5j5g8] ON dbo.[product_view] ([user_id], [product_id]) WHERE ([user_id] IS NOT NULL AND [product_id] IS NOT NULL);
CREATE UNIQUE INDEX [UKsctw9lt2oum85ovsnrcs0k3rm] ON dbo.[promotion] ([code]) WHERE ([code] IS NOT NULL);
CREATE UNIQUE INDEX [UK858bukg6vv9j5jipbf5qjqu4v] ON dbo.[referral] ([code]) WHERE ([code] IS NOT NULL);
CREATE UNIQUE INDEX [UKoeppjoyj81pavi82idbaih46s] ON dbo.[review_vote] ([review_id], [user_id]) WHERE ([review_id] IS NOT NULL AND [user_id] IS NOT NULL);
CREATE UNIQUE INDEX [UK9n4vn5upvm11em2s1e01rqij2] ON dbo.[subscriber] ([email]) WHERE ([email] IS NOT NULL);
CREATE UNIQUE INDEX [UK3vdccuvohgvxbe8fbvbykihty] ON dbo.[ticket] ([code]) WHERE ([code] IS NOT NULL);
CREATE UNIQUE INDEX [UKtdu4jrnuu5vxtbdwc4vcehdjq] ON dbo.[user_pref] ([user_id], [k]) WHERE ([user_id] IS NOT NULL AND [k] IS NOT NULL);
CREATE UNIQUE INDEX [ux_users_facebook_id_notnull] ON dbo.[users] ([facebook_id]) WHERE ([facebook_id] IS NOT NULL);
CREATE UNIQUE INDEX [ux_users_garage_slug_notnull] ON dbo.[users] ([garage_slug]) WHERE ([garage_slug] IS NOT NULL);
CREATE UNIQUE INDEX [ux_users_google_id_notnull] ON dbo.[users] ([google_id]) WHERE ([google_id] IS NOT NULL);
CREATE UNIQUE INDEX [UKa053c46799flarvym9wmerj3a] ON dbo.[warehouse_stock] ([product_id], [warehouse]) WHERE ([product_id] IS NOT NULL AND [warehouse] IS NOT NULL);
ALTER TABLE dbo.[orders] ADD CONSTRAINT [CK__orders__payment___3B40CD36] CHECK ([payment_method]='INSTALLMENT' OR [payment_method]='ONEPAY' OR [payment_method]='ZALOPAY' OR [payment_method]='VNPAY' OR [payment_method]='MOMO' OR [payment_method]='BANK_QR' OR [payment_method]='COD');
ALTER TABLE dbo.[orders] ADD CONSTRAINT [CK__orders__payment___3C34F16F] CHECK ([payment_status]='REFUNDED' OR [payment_status]='PARTIAL' OR [payment_status]='PAID' OR [payment_status]='UNPAID');
ALTER TABLE dbo.[orders] ADD CONSTRAINT [CK__orders__status__3D2915A8] CHECK ([status]='RETURNED' OR [status]='CANCELLED' OR [status]='COMPLETED' OR [status]='SHIPPING' OR [status]='CONFIRMED' OR [status]='PENDING');
ALTER TABLE dbo.[promotion] ADD CONSTRAINT [CK__promotion__kind__08B54D69] CHECK ([kind]='FREESHIP' OR [kind]='FIXED' OR [kind]='PERCENT');
ALTER TABLE dbo.[return_request] ADD CONSTRAINT [CK__return_re__statu__114A936A] CHECK ([status]='REFUNDED' OR [status]='REJECTED' OR [status]='APPROVED' OR [status]='PENDING');
ALTER TABLE dbo.[ticket] ADD CONSTRAINT [CK__ticket__status__236943A5] CHECK ([status]='CLOSED' OR [status]='ANSWERED' OR [status]='OPEN');
ALTER TABLE dbo.[users] ADD CONSTRAINT [CK__users__role__51300E55] CHECK ([role]='ADMIN' OR [role]='STAFF' OR [role]='USER');
ALTER TABLE dbo.[address] ADD CONSTRAINT [FK1hq0iesrqmdflbm9crjnn0x8c] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[auction] ADD CONSTRAINT [FKgfuaj4k8ahukbba3yk1u6eibw] FOREIGN KEY ([winner_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[auction_images] ADD CONSTRAINT [FK6ky17nxrui4ab495q1m5tqxsx] FOREIGN KEY ([auction_id]) REFERENCES dbo.[auction] ([id]);
ALTER TABLE dbo.[auction_proxy_bid] ADD CONSTRAINT [FK3q1bgfoixfxssne2gglph0kmp] FOREIGN KEY ([auction_id]) REFERENCES dbo.[auction] ([id]);
ALTER TABLE dbo.[auction_proxy_bid] ADD CONSTRAINT [FKlw4nd2nm9a5bvyxsbkpc3noto] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[auction_specs] ADD CONSTRAINT [FK8slabrgoc8h39gppo8y7h6xyk] FOREIGN KEY ([auction_id]) REFERENCES dbo.[auction] ([id]);
ALTER TABLE dbo.[bid] ADD CONSTRAINT [FK8bionoaffltkwey0xqcwa5g2d] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[bid] ADD CONSTRAINT [FKoajtnu0rmwoxkq41s9tcorstm] FOREIGN KEY ([auction_id]) REFERENCES dbo.[auction] ([id]);
ALTER TABLE dbo.[bot_channel_links] ADD CONSTRAINT [FK13mmo8q11tu9s8i1awwufkic4] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[bundle_product_ids] ADD CONSTRAINT [FKcx3nu8ytptfegc2jk99dm6qb3] FOREIGN KEY ([bundle_id]) REFERENCES dbo.[bundle] ([id]);
ALTER TABLE dbo.[customer_order_timeline] ADD CONSTRAINT [FKngkxgbjsb4pabjp0vle9ml47y] FOREIGN KEY ([customer_order_id]) REFERENCES dbo.[orders] ([id]);
ALTER TABLE dbo.[garage_item] ADD CONSTRAINT [FK3j0se6ng1k3w6dlneu67n2l75] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[lookbook_product_ids] ADD CONSTRAINT [FK14iufnbxtjl88h4v2cnsvtchn] FOREIGN KEY ([lookbook_id]) REFERENCES dbo.[lookbook] ([id]);
ALTER TABLE dbo.[notification] ADD CONSTRAINT [FK3ip71j5m7mv747scbwfteyb5v] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[order_item] ADD CONSTRAINT [FKgudsl0va08p9mc381uwy0xpkt] FOREIGN KEY ([order_id]) REFERENCES dbo.[orders] ([id]);
ALTER TABLE dbo.[orders] ADD CONSTRAINT [FKitd0598xtxfyrro0df4ey8kdd] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[point_tx] ADD CONSTRAINT [FKn8wjj5i6qx2b8r7ra73yfaqq2] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[product] ADD CONSTRAINT [FKh2s69uoa44voy2jsqov3oid7r] FOREIGN KEY ([brand_id]) REFERENCES dbo.[brand] ([id]);
ALTER TABLE dbo.[product_images] ADD CONSTRAINT [FK5ixdq9vnjvwbjimq0lgkuvfol] FOREIGN KEY ([product_id]) REFERENCES dbo.[product] ([id]);
ALTER TABLE dbo.[product_specs] ADD CONSTRAINT [FKhn8pvnl0rxn7rvwupgtdq5spb] FOREIGN KEY ([product_id]) REFERENCES dbo.[product] ([id]);
ALTER TABLE dbo.[product_variant] ADD CONSTRAINT [FKfo1t5mt5qekv9tgkpcsqx0o1c] FOREIGN KEY ([product_id]) REFERENCES dbo.[product] ([id]);
ALTER TABLE dbo.[question] ADD CONSTRAINT [FKdc941vrxe60n8md8mbglg1e1g] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[return_request] ADD CONSTRAINT [FKkau5rogn8pi1pp4ayrqr3kk47] FOREIGN KEY ([order_id]) REFERENCES dbo.[orders] ([id]);
ALTER TABLE dbo.[return_request] ADD CONSTRAINT [FKl9muk8556wxfehmikmf5d23t2] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[return_request_images] ADD CONSTRAINT [FK4qntmgfj3cgadpvlcxqp4ondq] FOREIGN KEY ([return_request_id]) REFERENCES dbo.[return_request] ([id]);
ALTER TABLE dbo.[review] ADD CONSTRAINT [FK4u2f8vw6idhct8jq63ckiwdgv] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[review_images] ADD CONSTRAINT [FKqvxl955vkv2o3d9ou4u64dw88] FOREIGN KEY ([review_id]) REFERENCES dbo.[review] ([id]);
ALTER TABLE dbo.[ticket] ADD CONSTRAINT [FKgn7f8646lh27rfc1lxuv3v9j7] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[ticket_message] ADD CONSTRAINT [FK758poap9ryg56kycin54r4rwe] FOREIGN KEY ([ticket_id]) REFERENCES dbo.[ticket] ([id]);
ALTER TABLE dbo.[ticket_message_attachments] ADD CONSTRAINT [FKgaqg5p98boyp9upu6vdvlb69n] FOREIGN KEY ([ticket_message_id]) REFERENCES dbo.[ticket_message] ([id]);
ALTER TABLE dbo.[trade_listings] ADD CONSTRAINT [FK3lvhgaqr4aavqx2fs2cfufpo0] FOREIGN KEY ([seller_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[trade_offers] ADD CONSTRAINT [FKnjo41ykvis6i2rgelyl10jbh3] FOREIGN KEY ([buyer_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[user_tags] ADD CONSTRAINT [FK85e9n2kw94vyjax5o767ad0my] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
ALTER TABLE dbo.[watch_alert] ADD CONSTRAINT [FK6gg1oduonaqp4ih8t4tew4gge] FOREIGN KEY ([user_id]) REFERENCES dbo.[users] ([id]);
