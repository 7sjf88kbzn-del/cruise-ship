CREATE TABLE "add_cabin_batch" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"itinerary_id" bigint NOT NULL,
	"supplier_id" bigint,
	"supplier_name" varchar(160),
	"operator_name" varchar(120),
	"total_qty" integer DEFAULT 0 NOT NULL,
	"total_cost" numeric(14, 2) DEFAULT '0' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"attachments" text[],
	"cost_status" varchar(16) DEFAULT 'pending' NOT NULL,
	"cost_note" text,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"cost_finalized_at" timestamp with time zone,
	CONSTRAINT "add_cabin_batch_cost_status_check" CHECK ((cost_status)::text = ANY ((ARRAY['pending'::character varying, 'estimated'::character varying, 'final'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "add_cabin_cost_revision" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"batch_id" bigint NOT NULL,
	"before_total_cost" numeric(14, 2) DEFAULT '0' NOT NULL,
	"after_total_cost" numeric(14, 2) DEFAULT '0' NOT NULL,
	"before_status" varchar(16) NOT NULL,
	"after_status" varchar(16) NOT NULL,
	"reason" text,
	"revised_by" varchar(120),
	"item_snapshot" jsonb DEFAULT '[]'::jsonb NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "add_cabin_item" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"batch_id" bigint NOT NULL,
	"cabin_id" bigint NOT NULL,
	"quantity" integer DEFAULT 0 NOT NULL,
	"unit_price" numeric(14, 2) DEFAULT '0' NOT NULL,
	"channel_type" varchar(12) DEFAULT 'fit' NOT NULL,
	CONSTRAINT "add_cabin_item_channel_check" CHECK ((channel_type)::text = ANY ((ARRAY['bl'::character varying, 'buyout'::character varying, 'fit'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "base_permission" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"code" varchar(120) NOT NULL,
	"name_key" varchar(120),
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "base_permission_code_key" UNIQUE("code")
);
--> statement-breakpoint
CREATE TABLE "booking_application" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"itinerary_id" bigint NOT NULL,
	"customer_type" varchar(20) NOT NULL,
	"leader_name" varchar(80) NOT NULL,
	"leader_contact" varchar(80) NOT NULL,
	"party_size" integer DEFAULT 0 NOT NULL,
	"cabin_total_count" integer DEFAULT 0 NOT NULL,
	"total_price" numeric(14, 2) DEFAULT '0' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"operator_name" varchar(80),
	"confirmation_attachments" text[],
	CONSTRAINT "booking_application_customer_type_check" CHECK ((customer_type)::text = ANY ((ARRAY['direct'::character varying, 'peer'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "booking_cabin" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"booking_application_id" bigint NOT NULL,
	"cabin_id" bigint NOT NULL,
	"quantity" integer DEFAULT 0 NOT NULL,
	"unit_price" numeric(14, 2) DEFAULT '0' NOT NULL,
	"is_assigned" boolean DEFAULT false NOT NULL,
	"remark" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"channel_type" varchar(12) DEFAULT 'fit' NOT NULL,
	CONSTRAINT "booking_cabin_channel_check" CHECK ((channel_type)::text = ANY ((ARRAY['bl'::character varying, 'buyout'::character varying, 'fit'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "booking_cost_item" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"booking_application_id" bigint NOT NULL,
	"cost_name" varchar(120) NOT NULL,
	"amount" numeric(14, 2) DEFAULT '0' NOT NULL,
	"attachments" text[],
	"remark" text,
	"sort_order" integer DEFAULT 0 NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "booking_extra_fee" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"booking_application_id" bigint NOT NULL,
	"fee_name" varchar(120) NOT NULL,
	"amount" numeric(14, 2) DEFAULT '0' NOT NULL,
	"attachments" text[],
	"remark" text,
	"sort_order" integer DEFAULT 0 NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "booking_guest" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"booking_application_id" bigint NOT NULL,
	"name" varchar(80) NOT NULL,
	"contact" varchar(80),
	"id_card" varchar(40),
	"passport" varchar(40),
	"attachments" text[],
	"remark" text,
	"sort_order" integer DEFAULT 0 NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "company" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"name" varchar(120) NOT NULL,
	"status" varchar(20) DEFAULT 'active' NOT NULL,
	"access_scope" varchar(20) DEFAULT 'custom' NOT NULL,
	"permission_codes" text[] DEFAULT '{""}' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "company_name_key" UNIQUE("name"),
	CONSTRAINT "company_access_scope_check" CHECK ((access_scope)::text = ANY ((ARRAY['all'::character varying, 'own'::character varying])::text[])),
	CONSTRAINT "company_status_check" CHECK ((status)::text = ANY ((ARRAY['active'::character varying, 'disabled'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "cruise" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"name" varchar(120) NOT NULL,
	"english_name" varchar(120),
	"supplier" varchar(120),
	"short_code" varchar(40),
	"depart_city" varchar(120),
	"return_city" varchar(120),
	"tonnage" numeric(12, 2),
	"passenger_capacity" integer,
	"length" numeric(10, 2),
	"width" numeric(10, 2),
	"room_count" integer,
	"deck_count" integer,
	"speed" numeric(8, 2),
	"maiden_voyage_date" date,
	"refurbish_date" date,
	"description" text,
	"status" varchar(20) DEFAULT 'normal' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"image_urls" text[],
	"company_id" bigint,
	CONSTRAINT "cruise_status_check" CHECK ((status)::text = ANY ((ARRAY['normal'::character varying, 'disabled'::character varying, 'closed'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "cruise_cabin" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"cruise_id" bigint NOT NULL,
	"name" varchar(120) NOT NULL,
	"short_code" varchar(40),
	"cabin_type" varchar(20) NOT NULL,
	"window_type" varchar(20) NOT NULL,
	"area" numeric(10, 2),
	"balcony_area" numeric(10, 2),
	"capacity_max" integer,
	"capacity_min" integer,
	"deck" varchar(20),
	"status" varchar(20) DEFAULT 'normal' NOT NULL,
	"sort_order" integer DEFAULT 0 NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"image_urls" text[],
	"base_price" numeric(12, 2),
	CONSTRAINT "cruise_cabin_cabin_type_check" CHECK ((cabin_type)::text = ANY ((ARRAY['interior'::character varying, 'ocean_view'::character varying, 'balcony'::character varying, 'suite'::character varying, 'premium_suite'::character varying, 'other'::character varying])::text[])),
	CONSTRAINT "cruise_cabin_status_check" CHECK ((status)::text = ANY ((ARRAY['normal'::character varying, 'disabled'::character varying, 'closed'::character varying])::text[])),
	CONSTRAINT "cruise_cabin_window_type_check" CHECK ((window_type)::text = ANY ((ARRAY['window'::character varying, 'no_window'::character varying, 'balcony'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "cruise_dining" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"cruise_id" bigint NOT NULL,
	"name" varchar(120) NOT NULL,
	"english_name" varchar(120),
	"capacity" integer,
	"cost_type" varchar(20) NOT NULL,
	"status" varchar(20) DEFAULT 'normal' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"image_urls" text[],
	CONSTRAINT "cruise_dining_cost_type_check" CHECK ((cost_type)::text = ANY ((ARRAY['free'::character varying, 'paid'::character varying, 'ordered'::character varying, 'other'::character varying])::text[])),
	CONSTRAINT "cruise_dining_status_check" CHECK ((status)::text = ANY ((ARRAY['normal'::character varying, 'disabled'::character varying, 'closed'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "cruise_entertainment" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"cruise_id" bigint NOT NULL,
	"name" varchar(120) NOT NULL,
	"english_name" varchar(120),
	"capacity" integer,
	"cost_type" varchar(20) NOT NULL,
	"status" varchar(20) DEFAULT 'normal' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"image_urls" text[],
	CONSTRAINT "cruise_entertainment_cost_type_check" CHECK ((cost_type)::text = ANY ((ARRAY['free'::character varying, 'paid'::character varying, 'ordered'::character varying, 'other'::character varying])::text[])),
	CONSTRAINT "cruise_entertainment_status_check" CHECK ((status)::text = ANY ((ARRAY['normal'::character varying, 'disabled'::character varying, 'closed'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "cruise_itinerary" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"name" varchar(160) NOT NULL,
	"cruise_id" bigint NOT NULL,
	"route_id" bigint NOT NULL,
	"depart_date" date NOT NULL,
	"return_date" date NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"cabin_total_cost" numeric(14, 2),
	"cabin_cost_files" text[]
);
--> statement-breakpoint
CREATE TABLE "cruise_remittance" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"itinerary_id" bigint NOT NULL,
	"supplier_id" bigint,
	"transaction_time" timestamp with time zone NOT NULL,
	"credit_amount" numeric(14, 2) DEFAULT '0' NOT NULL,
	"debit_amount" numeric(14, 2) DEFAULT '0' NOT NULL,
	"summary" varchar(200),
	"counterparty_name" varchar(160) NOT NULL,
	"counterparty_account" varchar(120) NOT NULL,
	"remark" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"is_linked" boolean DEFAULT false NOT NULL,
	"linked_at" timestamp with time zone
);
--> statement-breakpoint
CREATE TABLE "cruise_route" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"cruise_id" bigint NOT NULL,
	"name" varchar(160) NOT NULL,
	"status" varchar(20) DEFAULT 'normal' NOT NULL,
	"description" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"duration_days" integer,
	"duration_nights" integer,
	CONSTRAINT "cruise_route_status_check" CHECK ((status)::text = ANY ((ARRAY['normal'::character varying, 'disabled'::character varying, 'closed'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "cruise_route_node" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"route_id" bigint NOT NULL,
	"name" varchar(160) NOT NULL,
	"node_type" varchar(30) NOT NULL,
	"location" varchar(200),
	"arrival_time" timestamp with time zone,
	"depart_time" timestamp with time zone,
	"meal_provided" boolean DEFAULT false NOT NULL,
	"lodging_provided" boolean DEFAULT false NOT NULL,
	"transport_provided" boolean DEFAULT false NOT NULL,
	"image_urls" text[],
	"description" text,
	"sort_order" integer DEFAULT 0 NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "cruise_route_node_node_type_check" CHECK ((node_type)::text = ANY ((ARRAY['departure'::character varying, 'sea_cruise'::character varying, 'shore_excursion'::character varying, 'return'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "cruise_service" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"cruise_id" bigint NOT NULL,
	"name" varchar(120) NOT NULL,
	"cost_type" varchar(20) NOT NULL,
	"deck" varchar(20),
	"status" varchar(20) DEFAULT 'normal' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"image_urls" text[],
	CONSTRAINT "cruise_service_cost_type_check" CHECK ((cost_type)::text = ANY ((ARRAY['free'::character varying, 'paid'::character varying, 'ordered'::character varying, 'other'::character varying])::text[])),
	CONSTRAINT "cruise_service_status_check" CHECK ((status)::text = ANY ((ARRAY['normal'::character varying, 'disabled'::character varying, 'closed'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "customer_payment" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"itinerary_id" bigint NOT NULL,
	"customer_name" varchar(120) NOT NULL,
	"payment_date" date NOT NULL,
	"amount" numeric(14, 2) DEFAULT '0' NOT NULL,
	"project" varchar(40) NOT NULL,
	"remark" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "customer_payment_link" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"payment_id" bigint NOT NULL,
	"order_confirmation_id" bigint NOT NULL,
	"amount" numeric(14, 2) DEFAULT '0' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "customer_payment_link_payment_id_order_confirmation_id_key" UNIQUE("order_confirmation_id","payment_id")
);
--> statement-breakpoint
CREATE TABLE "itinerary_cabin_allocation" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"itinerary_id" bigint NOT NULL,
	"cabin_id" bigint NOT NULL,
	"quantity" integer DEFAULT 0 NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"channel_type" varchar(12) DEFAULT 'fit' NOT NULL,
	CONSTRAINT "itinerary_cabin_allocation_itinerary_id_cabin_id_channel_key" UNIQUE("cabin_id","channel_type","itinerary_id"),
	CONSTRAINT "itinerary_cabin_allocation_channel_check" CHECK ((channel_type)::text = ANY ((ARRAY['bl'::character varying, 'buyout'::character varying, 'fit'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "order_confirmation" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"itinerary_id" bigint NOT NULL,
	"booking_application_id" bigint NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "order_confirmation_booking_application_id_key" UNIQUE("booking_application_id")
);
--> statement-breakpoint
CREATE TABLE "role" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"name" varchar(80) NOT NULL,
	"description" text,
	"status" varchar(20) DEFAULT 'active' NOT NULL,
	"permission_codes" text[] DEFAULT '{""}' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "role_name_key" UNIQUE("name"),
	CONSTRAINT "role_status_check" CHECK ((status)::text = ANY ((ARRAY['active'::character varying, 'disabled'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "role_base_permission" (
	"role_id" bigint NOT NULL,
	"base_permission_id" bigint NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "role_base_permission_pkey" PRIMARY KEY("base_permission_id","role_id")
);
--> statement-breakpoint
CREATE TABLE "supplier" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"supplier_name" varchar(120) NOT NULL,
	"company_name" varchar(160) NOT NULL,
	"bank_name" varchar(160) NOT NULL,
	"bank_account" varchar(80) NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "user_account" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"name" varchar(80) NOT NULL,
	"account" varchar(80) NOT NULL,
	"password_hash" text NOT NULL,
	"status" varchar(20) DEFAULT 'active' NOT NULL,
	"system_role" varchar(20) DEFAULT 'user' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	"company_id" bigint,
	"phone" varchar(40),
	"email" varchar(120),
	"bio" text,
	"avatar_url" text,
	CONSTRAINT "user_account_account_key" UNIQUE("account"),
	CONSTRAINT "user_account_status_check" CHECK ((status)::text = ANY ((ARRAY['active'::character varying, 'disabled'::character varying])::text[])),
	CONSTRAINT "user_account_system_role_check" CHECK ((system_role)::text = ANY ((ARRAY['admin'::character varying, 'user'::character varying])::text[]))
);
--> statement-breakpoint
CREATE TABLE "user_role" (
	"user_id" bigint NOT NULL,
	"role_id" bigint NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "user_role_pkey" PRIMARY KEY("role_id","user_id")
);
--> statement-breakpoint
CREATE TABLE "user_session" (
	"id" bigserial PRIMARY KEY NOT NULL,
	"user_id" bigint NOT NULL,
	"token" varchar(128) NOT NULL,
	"expires_at" timestamp with time zone NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "user_session_token_key" UNIQUE("token")
);
--> statement-breakpoint
ALTER TABLE "add_cabin_batch" ADD CONSTRAINT "add_cabin_batch_itinerary_id_fkey" FOREIGN KEY ("itinerary_id") REFERENCES "public"."cruise_itinerary"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "add_cabin_batch" ADD CONSTRAINT "add_cabin_batch_supplier_id_fkey" FOREIGN KEY ("supplier_id") REFERENCES "public"."supplier"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "add_cabin_cost_revision" ADD CONSTRAINT "add_cabin_cost_revision_batch_id_fkey" FOREIGN KEY ("batch_id") REFERENCES "public"."add_cabin_batch"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "add_cabin_item" ADD CONSTRAINT "add_cabin_item_batch_id_fkey" FOREIGN KEY ("batch_id") REFERENCES "public"."add_cabin_batch"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "add_cabin_item" ADD CONSTRAINT "add_cabin_item_cabin_id_fkey" FOREIGN KEY ("cabin_id") REFERENCES "public"."cruise_cabin"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "booking_application" ADD CONSTRAINT "booking_application_itinerary_id_fkey" FOREIGN KEY ("itinerary_id") REFERENCES "public"."cruise_itinerary"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "booking_cabin" ADD CONSTRAINT "booking_cabin_booking_application_id_fkey" FOREIGN KEY ("booking_application_id") REFERENCES "public"."booking_application"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "booking_cabin" ADD CONSTRAINT "booking_cabin_cabin_id_fkey" FOREIGN KEY ("cabin_id") REFERENCES "public"."cruise_cabin"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "booking_cost_item" ADD CONSTRAINT "booking_cost_item_booking_application_id_fkey" FOREIGN KEY ("booking_application_id") REFERENCES "public"."booking_application"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "booking_extra_fee" ADD CONSTRAINT "booking_extra_fee_booking_application_id_fkey" FOREIGN KEY ("booking_application_id") REFERENCES "public"."booking_application"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "booking_guest" ADD CONSTRAINT "booking_guest_booking_application_id_fkey" FOREIGN KEY ("booking_application_id") REFERENCES "public"."booking_application"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cruise" ADD CONSTRAINT "cruise_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "public"."company"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cruise_cabin" ADD CONSTRAINT "cruise_cabin_cruise_id_fkey" FOREIGN KEY ("cruise_id") REFERENCES "public"."cruise"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cruise_dining" ADD CONSTRAINT "cruise_dining_cruise_id_fkey" FOREIGN KEY ("cruise_id") REFERENCES "public"."cruise"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cruise_entertainment" ADD CONSTRAINT "cruise_entertainment_cruise_id_fkey" FOREIGN KEY ("cruise_id") REFERENCES "public"."cruise"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cruise_itinerary" ADD CONSTRAINT "cruise_itinerary_cruise_id_fkey" FOREIGN KEY ("cruise_id") REFERENCES "public"."cruise"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cruise_itinerary" ADD CONSTRAINT "cruise_itinerary_route_id_fkey" FOREIGN KEY ("route_id") REFERENCES "public"."cruise_route"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cruise_remittance" ADD CONSTRAINT "cruise_remittance_itinerary_id_fkey" FOREIGN KEY ("itinerary_id") REFERENCES "public"."cruise_itinerary"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cruise_remittance" ADD CONSTRAINT "cruise_remittance_supplier_id_fkey" FOREIGN KEY ("supplier_id") REFERENCES "public"."supplier"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cruise_route" ADD CONSTRAINT "cruise_route_cruise_id_fkey" FOREIGN KEY ("cruise_id") REFERENCES "public"."cruise"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cruise_route_node" ADD CONSTRAINT "cruise_route_node_route_id_fkey" FOREIGN KEY ("route_id") REFERENCES "public"."cruise_route"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "cruise_service" ADD CONSTRAINT "cruise_service_cruise_id_fkey" FOREIGN KEY ("cruise_id") REFERENCES "public"."cruise"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "customer_payment" ADD CONSTRAINT "customer_payment_itinerary_id_fkey" FOREIGN KEY ("itinerary_id") REFERENCES "public"."cruise_itinerary"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "customer_payment_link" ADD CONSTRAINT "customer_payment_link_order_confirmation_id_fkey" FOREIGN KEY ("order_confirmation_id") REFERENCES "public"."order_confirmation"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "customer_payment_link" ADD CONSTRAINT "customer_payment_link_payment_id_fkey" FOREIGN KEY ("payment_id") REFERENCES "public"."customer_payment"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "itinerary_cabin_allocation" ADD CONSTRAINT "itinerary_cabin_allocation_cabin_id_fkey" FOREIGN KEY ("cabin_id") REFERENCES "public"."cruise_cabin"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "itinerary_cabin_allocation" ADD CONSTRAINT "itinerary_cabin_allocation_itinerary_id_fkey" FOREIGN KEY ("itinerary_id") REFERENCES "public"."cruise_itinerary"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "order_confirmation" ADD CONSTRAINT "order_confirmation_booking_application_id_fkey" FOREIGN KEY ("booking_application_id") REFERENCES "public"."booking_application"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "order_confirmation" ADD CONSTRAINT "order_confirmation_itinerary_id_fkey" FOREIGN KEY ("itinerary_id") REFERENCES "public"."cruise_itinerary"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "role_base_permission" ADD CONSTRAINT "role_base_permission_base_permission_id_fkey" FOREIGN KEY ("base_permission_id") REFERENCES "public"."base_permission"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "role_base_permission" ADD CONSTRAINT "role_base_permission_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "public"."role"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_account" ADD CONSTRAINT "user_account_company_id_fkey" FOREIGN KEY ("company_id") REFERENCES "public"."company"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_role" ADD CONSTRAINT "user_role_role_id_fkey" FOREIGN KEY ("role_id") REFERENCES "public"."role"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_role" ADD CONSTRAINT "user_role_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."user_account"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "user_session" ADD CONSTRAINT "user_session_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "public"."user_account"("id") ON DELETE cascade ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "idx_add_cabin_batch_itinerary_id" ON "add_cabin_batch" USING btree ("itinerary_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_add_cabin_cost_revision_batch_id" ON "add_cabin_cost_revision" USING btree ("batch_id" int8_ops,"created_at" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_add_cabin_item_batch_id" ON "add_cabin_item" USING btree ("batch_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_add_cabin_item_channel" ON "add_cabin_item" USING btree ("channel_type" text_ops);--> statement-breakpoint
CREATE INDEX "idx_booking_application_itinerary_id" ON "booking_application" USING btree ("itinerary_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_booking_cabin_booking_id" ON "booking_cabin" USING btree ("booking_application_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_booking_cabin_cabin_id" ON "booking_cabin" USING btree ("cabin_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_booking_cabin_channel" ON "booking_cabin" USING btree ("channel_type" text_ops);--> statement-breakpoint
CREATE INDEX "idx_booking_cost_item_booking_id" ON "booking_cost_item" USING btree ("booking_application_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_booking_extra_fee_booking_id" ON "booking_extra_fee" USING btree ("booking_application_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_booking_guest_booking_id" ON "booking_guest" USING btree ("booking_application_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_company_id" ON "cruise" USING btree ("company_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_status" ON "cruise" USING btree ("status" text_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_cabin_cruise_id" ON "cruise_cabin" USING btree ("cruise_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_dining_cruise_id" ON "cruise_dining" USING btree ("cruise_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_entertainment_cruise_id" ON "cruise_entertainment" USING btree ("cruise_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_itinerary_cruise_id" ON "cruise_itinerary" USING btree ("cruise_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_itinerary_depart_date" ON "cruise_itinerary" USING btree ("depart_date" date_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_itinerary_route_id" ON "cruise_itinerary" USING btree ("route_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_remittance_is_linked" ON "cruise_remittance" USING btree ("is_linked" bool_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_remittance_itinerary_id" ON "cruise_remittance" USING btree ("itinerary_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_route_cruise_id" ON "cruise_route" USING btree ("cruise_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_route_node_order" ON "cruise_route_node" USING btree ("route_id" int4_ops,"sort_order" int4_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_route_node_route_id" ON "cruise_route_node" USING btree ("route_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_cruise_service_cruise_id" ON "cruise_service" USING btree ("cruise_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_customer_payment_itinerary_id" ON "customer_payment" USING btree ("itinerary_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_customer_payment_link_order_id" ON "customer_payment_link" USING btree ("order_confirmation_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_customer_payment_link_payment_id" ON "customer_payment_link" USING btree ("payment_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_itinerary_cabin_allocation_channel" ON "itinerary_cabin_allocation" USING btree ("itinerary_id" text_ops,"channel_type" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_itinerary_cabin_allocation_itinerary_id" ON "itinerary_cabin_allocation" USING btree ("itinerary_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_order_confirmation_itinerary_id" ON "order_confirmation" USING btree ("itinerary_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_role_base_permission_base_permission_id" ON "role_base_permission" USING btree ("base_permission_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_user_account_company_id" ON "user_account" USING btree ("company_id" int8_ops);--> statement-breakpoint
CREATE INDEX "idx_user_session_token" ON "user_session" USING btree ("token" text_ops);--> statement-breakpoint
CREATE INDEX "idx_user_session_user_id" ON "user_session" USING btree ("user_id" int8_ops);