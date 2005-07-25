-- TO ADD A COLUMN
--  	alter table <table> add column <column> <type>
--	alter table <table> alter column <column> set not null
--	alter table <table> alter column <column> set default <val>


SET SESSION AUTHORIZATION 'allmed';

-- \c template1
-- drop database allmed;
-- create database allmed;
-- \c allmed;


create table error_log (
  id serial not null primary key,
  emailed bool not null default 'f',
  type text not null,
  occured timestamp not null default now(),
  message text not null
);

CREATE INDEX error_log_indx1 on error_log(emailed);
CREATE INDEX error_log_indx2 on error_log(occured);


create table general_log (
  id serial not null primary key,
  type text not null,
  occured timestamp not null default now(),
  message text not null
);
CREATE INDEX general_log_indx2 on general_log(occured);



create table table_update (
  id int not null primary key,
  date_entered timestamp not null default now(),
  completed bool not null default 'f',
  commands text not null
);


create sequence address_seq;
create table address (
  id int default nextval('address_seq')  primary key,
  name text not null,
  company text null,
  line1 text null,
  line2 text null,
  city text null,
  state text null,
  zip text null,
  country text null,
  unparsable text null
);

create sequence payment_types_seq;
create table payment_types (
  id int default nextval('payment_types_seq') primary key,
  name text NOT NULL
);

-- insert into payment_types( name ) values ( 'Credit Card' );
-- insert into payment_types( name ) values ( 'Cash' );
-- insert into payment_types( name ) values ( 'Check' );
-- insert into payment_types( name ) values ( 'Billing Account' );
-- insert into payment_types( name ) values ( 'Gift Certificate' );

create sequence item_display_handlers_seq;
create table item_display_handlers (
   id int default nextval('item_display_handlers_seq') primary key,
   url text not null,
   descrip text not null
);

create table tax_rates (
	zip int not null primary key,
	rate numeric not null
);


-- insert into item_display_handlers ( url, descrip ) values ( '/catalog/item','Default item display' );
-- insert into item_display_handlers ( url, descrip ) values ( '/catalog/badges', 'Special Display for badges' );

CREATE SEQUENCE item_seq;
CREATE TABLE item (
   id int default nextval('item_seq') primary key,
   title text NOT NULL,
   short_descrip text NOT NULL,
   long_descrip text NOT NULL,
   webonly boolean NULL,
   drawer_id int not null default 1
	REFERENCES item_display_handlers(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
   qty int null
);
CREATE INDEX item_index1 ON item(qty);

CREATE SEQUENCE file_type_seq;
CREATE TABLE file_type (
	id int default nextval('file_type_seq') primary key,
	name text NOT NULL
);
CREATE UNIQUE INDEX file_type_index1 ON file_type(name);

-- insert into file_type(name) values ( 'Navigation Element' );
-- insert into file_type(name) values ( 'RGB Thumbnail' );
-- insert into file_type(name) values ( 'RGB Medium' );
-- insert into file_type(name) values ( 'Emblem' );

create table badge_entries (
  item_id int NOT NULL
    REFERENCES item(id)
    MATCH FULL
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  entry text not null
);
CREATE UNIQUE INDEX badge_entries_indx1 on badge_entries(item_id);

CREATE SEQUENCE web_file_seq;
CREATE TABLE web_file (
	id int default nextval('web_file_seq') primary key,
	file_type int NOT NULL
		REFERENCES file_type(id)
		MATCH FULL
		ON DELETE CASCADE
		ON UPDATE CASCADE,
	descrip text null,
	location text not null,
	bytes int not null,
	height int null,
	width int null,
	present_order  numeric(5,1) default 0
);
CREATE INDEX web_file_index1 ON web_file(file_type);
CREATE INDEX web_file_index2 ON web_file(descrip);

-- insert into web_file ( file_type,descrip,location,bytes,height,width ) values ( 1,'Delete','del.gif',596,16,16 );
-- insert into web_file ( file_type,descrip,location,bytes,height,width ) values ( 2,'No Thumbnail Available','blank.gif',131,70,70 );
-- insert into web_file ( file_type,descrip,location,bytes,height,width ) values ( 3,'Add','plus.gif',574,16,16 );
-- insert into web_file ( file_type,descrip,location,bytes,height,width ) values ( 1,'Move Up','up.gif',564,16,16 );
-- insert into web_file ( file_type,descrip,location,bytes,height,width ) values ( 1,'Move Down','down.gif',569,16,16 );
-- insert into web_file ( file_type,descrip,location,bytes,height,width ) values ( 1,'Waving Money','waving-money.gif',58432,150,88 );
-- insert into web_file ( file_type,descrip,location,bytes,height,width ) values ( 1,'Star','star_lg.gif',1226,32,32 );
-- insert into web_file ( file_type,descrip,location,bytes,height,width ) values ( 1,'Small Star','star_sm.gif',932,16,16 );

CREATE TABLE item_file (
  web_file int not null
    REFERENCES web_file(id)
    MATCH FULL
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  item int NOT NULL
    REFERENCES item(id)
    MATCH FULL
    ON DELETE CASCADE
    ON UPDATE CASCADE
);
create index item_file_indx1 on item_file(item);
create unique index item_file_indx2 on item_file(web_file,item);

CREATE SEQUENCE category_seq;
CREATE TABLE category (
   id int default nextval('category_seq') primary key,
   parent_id int NULL default 0
	REFERENCES category(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
   name text NOT NULL,
   emblem_id int NULL
        REFERENCES web_file(id)
	MATCH FULL
	ON DELETE SET NULL
	ON UPDATE CASCADE,
   short_descrip text NULL,
   long_descrip text NULL,
   present_order numeric(5,1) default 0
);
CREATE INDEX category_index ON category(parent_id);

-- insert into category ( id,parent_id,name,short_descrip,present_order ) values ( 0,null,'Catalog','Catalog Home',0 );
-- insert into category ( id,parent_id,name,short_descrip,present_order ) values ( 1,null,'Surplus','Surplus Inventory',0 );

CREATE TABLE item_category (
   id int default nextval('category_seq') primary key,
   item int NOT NULL
	REFERENCES item(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
   category int NOT NULL
	REFERENCES category(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
   present_order numeric(5,1) null
);
CREATE INDEX item_category_index1 ON item_category(item);
CREATE INDEX item_category_index2 ON item_category(category);

CREATE SEQUENCE sku_seq;
CREATE TABLE sku (
   id int default nextval('sku_seq') primary key,
   webonly boolean NULL,
   code text NOT NULL,
   descrip text NOT NULL,
   um text NOT NULL,
   price1 numeric(7,2) NOT NULL,
   level1 text NULL,
   price2 numeric(7,2) NOT NULL,
   level2 text NULL,
   price3 numeric(7,2) NOT NULL,
   level3 text NULL,
   price4 numeric(7,2) NOT NULL,
   level4 text NULL,
   price5 numeric(7,2) NOT NULL,
   level5 text NULL,
   price6 numeric(7,2) NOT NULL,
   level6 text NULL,
   last_order date not null,
   order_point int not null,
   on_hand int not null,
   isbn text null,
   category text null,
);
CREATE UNIQUE INDEX sku_index1 ON sku(code);

-- insert into sku (webonly,code,descrip,um,price1,level1,price2,level2,price3,level3,price4,level4,price5,level5,price6,level6 ) values 
-- ('t','NOT EXISTENT','Sorry, we no longer sell this item.','none',0.0,0,0,0,0,0,0,0,0,0,0,0);

-- insert into sku (webonly,code,descrip,um,price1,level1,price2,level2,price3,level3,price4,level4,price5,level5,price6,level6 ) values 
-- ('t','RETURN','Returned Item.','none',0,0,0,0,0,0,0,0,0,0,0,0);

CREATE TABLE barcode (
  sku_id int NOT NULL
	REFERENCES sku(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  value text not null,
  times_tried int not null default 1
);

CREATE INDEX barcode_index1 ON barcode(sku_id,value);
CREATE INDEX barcode_index2 ON barcode(value);
CREATE INDEX barcode_index3 ON barcode(sku_id);

create table discontinued_sku_types (
  id smallint primary key,
  name text not null
);
insert into discontinued_sku_types ( id, name ) values ( 1,'Xed->Do NOT USE, no stock' );
insert into discontinued_sku_types ( id, name ) values ( 2,'MD ->Manufacture discountinued, stock remaining');
insert into discontinued_sku_types ( id, name ) values ( 3,'AD ->Alliance discountinued, stock remaining');
  
create table discontinued_skus (
  sku_id int not null
	REFERENCES sku(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  type smallint not null
	REFERENCES discontinued_sku_types(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  occured date not null default now()
);
create unique index discontinued_skus_indx1 on discontinued_skus (sku_id,type);


CREATE TABLE sku_weight (
  sku_id int NOT NULL
	REFERENCES sku(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  weight real not null,
  times_tried int not null default 1
);

CREATE UNIQUE INDEX sku_weight_index1 ON sku_weight(sku_id);



CREATE TABLE sku_items (
   sku int NOT NULL
	REFERENCES sku(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
   item int NOT NULL
	REFERENCES item(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);
CREATE UNIQUE INDEX sku_items_index1 ON sku_items(sku,item);
CREATE INDEX sku_items_index2 ON sku_items(sku);
CREATE INDEX sku_items_index3 ON sku_items(item);


CREATE TABLE attribute_type (
   id int not null  primary key,
   name text NOT NULL
);
CREATE UNIQUE INDEX attribute_type_indx1 ON attribute_type(name);

-- insert into attribute_type ( id,name ) values ( 1,'Multiple Choice' );
-- insert into attribute_type ( id,name ) values ( 2,'Numberic Entry' );
-- insert into attribute_type ( id,name ) values ( 3,'Textual Entry' );

CREATE SEQUENCE attribute_seq;
CREATE TABLE attribute (
   id int default nextval('attribute_seq')  primary key,
   type_id int NOT NULL
	REFERENCES attribute_type(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
   name text NOT NULL,
   present_order numeric(5,1)
);
CREATE INDEX attribute_indx1 ON attribute(name);
CREATE UNIQUE INDEX attribute_indx2 ON attribute(name,type_id);


CREATE SEQUENCE attribute_value_seq;
CREATE TABLE attribute_value (
   id int default nextval('attribute_value_seq') primary key,
   attribute_id int NOT NULL
	REFERENCES attribute(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
   value text NOT NULL,
   present_order numeric(5,1)
);
CREATE INDEX attribute_value_index1 ON attribute_value( attribute_id );
CREATE UNIQUE INDEX attribute_value_index2 ON attribute_value( attribute_id,value );



CREATE SEQUENCE item_attributes_seq;
CREATE TABLE item_attributes (
   id int default nextval('item_attributes_seq')  primary key,
   item_id int NOT NULL
	REFERENCES item(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
   attribute_id int NOT NULL
	REFERENCES attribute(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
   present_order numeric(5,1) default 0
);
CREATE INDEX item_attributes_index1 ON item_attributes( item_id );


CREATE TABLE sku_attribute_value (
   sku int NOT NULL
	REFERENCES sku(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
   attribute_value int NOT NULL
	REFERENCES attribute_value(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);
CREATE UNIQUE INDEX sku_attribute_value_index1 ON sku_attribute_value( sku, attribute_value );

create table web_items_map (
	old_id int not null,
	new_id int not null
		REFERENCES item(id)
		MATCH FULL
		ON DELETE CASCADE
		ON UPDATE CASCADE
);



CREATE TABLE attribute_order (
   item int NOT NULL
	REFERENCES item(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
   attribute_id int NOT NULL
	REFERENCES attribute(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
   display_order int NOT NULL
);
CREATE INDEX attribute_order_index1 ON attribute_order(item);
CREATE UNIQUE INDEX attribute_order_index2 ON attribute_order(item,attribute_id);

create sequence users_seq;
CREATE TABLE users (
  id int default nextval('users_seq') primary key,
  email text null,
  code text not null,
  password text NULL,
  ticket text NULL,
  title text NULL,
  timeout int null,
  created_on timestamp not null default now(),
  company text NULL,
  name text NULL,
  address1 text not null,
  address2 text null,
  city text not null,
  state text not null,
  zip text not null,
  phone text null,
  country text null,
  pricelevel int not null default 1,
  skulevel int not null default 0,
  credit_limit numeric(10,2) not null default '0',
  acct_balance numeric(10,2) not null default '0',
  comments text null,
  tax_rate real not null,
  salesman text not null,
  tax_cert_expiration date not null,
  web_only boolean not null,
  due_days int null default 0
);

CREATE UNIQUE INDEX users_index1 ON users( upper(code) );
CREATE UNIQUE INDEX users_index2 ON users( ticket );

create sequence drawing_seq;
create table drawing (
  id int default nextval('drawing_seq') primary key,
  winner boolean null,
  name text not null,
  email text not null,
  address text not null,
  city text not null,
  state text not null,
  zip text not null,
  country text null,
  visit_interval text not null,
  promo_email_ok text not null,
  found_via text null,
  suggestions text null,
  ip_address text not null,
  entered_on timestamp not null default now()
);


create sequence lit_request_seq;
create table lit_request (
  id int default nextval('lit_request_seq') primary key,
  name text not null,
  title text not null,
  email text not null,
  address text not null,
  city text not null,
  state text not null,
  zip text not null,
  country text null,
  entered_on timestamp not null default now(),
  sent_on timestamp null
);

create sequence sales_seq;
create table sales (
  id int default nextval('sales_seq')  primary key,
  user_id int not null
	REFERENCES users(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  subtotal numeric(7,2) not null,
  tax numeric(7,2) not null,
  occured timestamp not null default now()
);
create index sales_index1 on sales( 	date_trunc('day', occured ) );

create sequence payments_seq;
create table payments (
  id int default nextval('payments_seq')  primary key,
  amount numeric(7,2) not null,
  change numeric(7,2) null,
  transaction_id text null,
  sale_id int null
	REFERENCES sales(id)
	MATCH FULL
	ON DELETE set null
	ON UPDATE set null,
  user_id int not null
	REFERENCES users(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  method_id int NOT NULL
	REFERENCES payment_types(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);

CREATE SEQUENCE sale_skus_seq;
create table sale_skus (
  id int default nextval('sale_skus_seq') primary key,
  sale_id int not null
	REFERENCES sales(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  code text NOT NULL,
  descrip text NOT NULL,
  um text NOT NULL,
  returned boolean NOT NULL default 'f',
  price numeric(7,2) NOT NULL,
  qty int NOT NULL default 1,
  tax numeric(7,2) not null,
  discount int NOT NULL default 0
);

CREATE SEQUENCE sale_sku_returns_seq;
create table sale_sku_returns (
  id int default nextval('sale_sku_returns_seq') primary key,
  sale_sku_id int not null
	REFERENCES sale_skus(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  reason text not null,
  occured timestamp not null default now()
);
create  index sale_sku_returns_indx1 on sale_sku_returns( sale_sku_id );



CREATE SEQUENCE options_seq;
create table options (
  id int default nextval('options_seq')  primary key,
  name text not null,
  description text not null,
  convertor text not null
);



CREATE SEQUENCE user_options_seq;
create table user_options (
   id int default nextval('user_options_seq')  primary key,
   value text not null,
   option_id int not null
	REFERENCES options(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
    user_id int not null
	REFERENCES users(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);


CREATE SEQUENCE roles_seq;
CREATE TABLE roles (
    id int default nextval('roles_seq')  primary key,
    name text not null,
    description text not null
);
CREATE UNIQUE INDEX roles_index1 ON roles( name );

-- copy roles (id,name,description ) from stdin;
-- 1	MASTER_MODIFY	perform all privleged functions to site
-- 2	ITEM_MODIFY	modify items
-- 3	SKU_MODIFY	modify skus and set up new skus
-- 4	CATEGORY_MODIFY	modify item categories and set up new ones
-- 5	ATTR_MODIFY	modify item and sku attributes
-- 6	USER_MODIFY	modify user accounts
-- 7	USER_CREATE	create user accounts
-- 8	USER_ROLES	assign user different roles
-- 9	SKU_CREATE	create skus
-- 10	CORP_MASTER	Administer Corporate Accounts
-- 11	MAKE_DISCOUNT_CODES	Create Discount Codes
-- 12	MARK_DISCOUNT_CODES	Mark Discount Codes as Used
-- 13	CUSTOM_DISCOUNT_CODES	Create Discount Codes with customized rules
-- \.

-- SELECT pg_catalog.setval ('roles_seq', 13, true);



CREATE SEQUENCE users_roles_seq;
CREATE TABLE users_roles (
    role_id int NOT NULL
	REFERENCES roles(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
    user_id int not null
	REFERENCES users(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);
CREATE INDEX users_roles_index1 ON users_roles( role_id );
CREATE INDEX users_roles_index2 ON users_roles( user_id );
CREATE UNIQUE INDEX users_roles_index3 ON users_roles( role_id,user_id );

-- copy users_rolesn (role_id,user_id ) from stdin;
-- 1	1
-- 2	1
-- 3	1
-- 4	1
-- 5	1
-- 6	1
-- \.



CREATE SEQUENCE sku_collection_seq;
CREATE TABLE sku_collection (
  id int default nextval('sku_collection_seq') primary key,
  qty int NOT NULL DEFAULT 1,
  present_order numeric(5,1) not null default 1,
  extra_info text null,
  sku_id int NOT NULL DEFAULT 1
	REFERENCES sku(id)
	MATCH FULL
	ON DELETE SET DEFAULT
	ON UPDATE CASCADE,
  item_id int NOT NULL default 2536
	REFERENCES item(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  category_id int NOT NULL default 3304
	REFERENCES category(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);

CREATE INDEX sku_collection_index2 ON sku_collection( sku_id );


create table anon_cart_collection (
  ticket text NOT NULL,
  collection_id int not null
  	REFERENCES sku_collection(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);
CREATE INDEX anon_cart_collection_index1 ON anon_cart_collection(ticket);


create table user_cart_collection(
  user_id int not null
	REFERENCES users(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  collection_id int not null
  	REFERENCES sku_collection(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);
CREATE INDEX user_cart_collection_index1 ON user_cart_collection(user_id);

create table my_list_collection (
  user_id int not null
	REFERENCES users(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  collection_id int not null
  	REFERENCES sku_collection(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);

create table quick_list_collection (
  user_id int not null
	REFERENCES users(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  collection_id int not null
  	REFERENCES sku_collection(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);

create SEQUENCE corp_accounts_seq;
create table corp_accounts (
  id int default nextval('corp_accounts_seq')  primary key,
  name text not null
);


create table corp_account_admins (
  corp_id int not null
	REFERENCES corp_accounts(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
    user_id int not null
	REFERENCES users(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);

create table corp_users (
  corp_id int not null
	REFERENCES corp_accounts(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  user_id int not null
	REFERENCES users(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);


create table corp_list_collection (
  corp_id int not null
	REFERENCES corp_accounts(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  collection_id int not null
  	REFERENCES sku_collection(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  only_state text null,
  max_qty int null,
  interval int null
);


create sequence discount_code_seq;
create table discount_code (
  id int default nextval('discount_code_seq')  primary key,
  code text not null,
  amount_gt  numeric(7,2) null,
  percent_of boolean not null,
  amount text not null,
  one_time boolean not null,
  begin_date date null,
  end_date date null,
  custom_logic text null
);
create unique index discount_code_indx1 on discount_code(code);


create SEQUENCE so_proc_step_seq;
create table so_proc_step (
   id int default nextval('so_proc_step_seq')  primary key,
   processor text not null,
   occured timestamp not null
);
CREATE index so_proc_step_indx1 on so_proc_step(id,occured);
CREATE index so_proc_step_indx2 on so_proc_step(occured);


create sequence web_order_category_seq;
create table web_order_category (
   id int default nextval('web_order_category_seq')  primary key,
   name text not null
);

create sequence web_order_msgs_seq;
create table web_order_msgs (
   id int default nextval('web_order_msgs_seq')  primary key,
   name text not null,
   message text not null
);


create sequence web_order_seq;
create table web_order (
  id int default nextval('web_order_seq')  primary key,
  dupskilla int null,
  category_id int null
	REFERENCES web_order_category(id)
	MATCH FULL
	ON DELETE SET NULL
	ON UPDATE CASCADE,
  user_id int not null
	REFERENCES users(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  bill_addr_id int not null
  	REFERENCES address(id)
	MATCH FULL
	ON DELETE SET NULL
	ON UPDATE SET NULL,
  ship_addr_id int null
  	REFERENCES address(id)
	MATCH FULL
	ON DELETE SET NULL
	ON UPDATE SET NULL,
  discount_code_id int null
  	REFERENCES discount_code(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  payment_method text not null,
  ship_type text not null,
  ip_addr text not null,
  contact text not null,
  email text not null,
  phone text not null,
  discount_amount numeric(7,2) not null default '0',
  received_on timestamp not null default now(),
  comments text null,
  ship_type text not null,
  sono text null
);

create index web_order_indx1 on web_order( category_id );
CREATE INDEX web_order_indx2 on web_order( category_id, received_on );
create unique index web_order_indx3 on web_order( dupskilla,category_id );

create table web_order_charges(
  web_order_id int not null
	REFERENCES web_order(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  name text not null,
  amount numeric(7,2) not null
);

create unique index web_order_charges_indx1 on web_order_charges(web_order_id,name);

-- insert into web_order_charges ( select id, 'Shipping', shipping_charged  from web_order where shipping_charged>0 );
-- ALTER TABLE web_order DROP COLUMN shipping_charged ;
-- insert into web_order_charges ( select id, 'Tax', tax_charged  from web_order where tax_charged>0 );
-- ALTER TABLE web_order DROP COLUMN tax_charged ;
-- insert into web_order_charges ( select id, 'Handling', handling_charged  from web_order where handling_charged>0 );
-- ALTER TABLE web_order DROP COLUMN handling_charged ;


create sequence background_authorizations_seq;
create table background_authorizations (
  id int default nextval('background_authorizations_seq')  primary key,
  pid int not null,
  started_on timestamp not null default now(),
  web_order_id int not null
	REFERENCES web_order(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  authorization_id int null
	REFERENCES cc_authorizations(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);

create table web_order_authorizations (
  web_order_id int not null
	REFERENCES web_order(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  authorization_id int not null
	REFERENCES cc_authorizations(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  started_on timestamp not null default now()
);

create sequence web_order_sku_seq;
create table web_order_sku (
  id int default nextval('sales_order_seq')  primary key,
  web_order_id int not null
	REFERENCES web_order(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  qty int not null,
  code text not null,
  descrip text not null,
  um text not null,
  price numeric(7,2) not null
);



create sequence discount_code_use_seq;
create table  discount_code_use (
  id int default nextval('discount_code_useage_seq') primary key,
  time_used timestamp not null default now(),
  code_id int not null
  	REFERENCES discount_code(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  user_id int not null
  	REFERENCES web_order(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);

create index discount_code_use_indx1 on discount_code_use(code_id);

create sequence sales_order_seq;
create table sales_order (
  id int default nextval('sales_order_seq')  primary key,
  custno text not null,
  bill_addr_id int null
  	REFERENCES address(id)
	MATCH FULL
	ON DELETE SET NULL
	ON UPDATE SET NULL,
  ship_addr_id int null
  	REFERENCES address(id)
	MATCH FULL
	ON DELETE SET NULL
	ON UPDATE SET NULL,
  taken_on date null,
  ship_method text null,
  number text not null,
  payment_terms text null,
  ponum text null,
  sales_territory text null,
  non_tax_subtotal text null,
  taxable_subtotal text null,
  tax_percentage text null,
  tax_amount text null,
  total text null,
  comments text null,
  partial boolean null,
  printed int null
	REFERENCES so_proc_step(id)
	on update set null
	on delete set null,
  picked int null
	references so_proc_step(id)
	on update set null
	on delete set null,
  shipped int null
	references so_proc_step(id)
	on update set null
	on delete set null
);
create  index sales_order_indx1 on sales_order(custno);
CREATE INDEX sales_order_indx2 on sales_order(picked);


CREATE SEQUENCE so_sku_seq;
create table so_sku (
  id int default nextval('so_sku_seq') primary key,
  bin text NULL,
  code text NULL,
  descrip text NULL,
  unit_price text NULL,
  ext_price text NULL
);
create unique index so_sku_indx1 on so_sku(bin,req,code,descrip,unit_price,ext_price);



-- ALTER TABLE so_sku_xref add column req_qty int;
-- update so_sku set req = '0' where req = '';
-- UPDATE so_sku_xref set req_qty = ( select cast(b.req as int) from so_sku b where b.id = sales_sku_id );
-- ALTER TABLE so_sku_xref ALTER column req_qty set not null;
-- ALTER TABLE so_sku DROP COLUMN req;


create sequence so_sku_xref_seq;
create table so_sku_xref(
  id int default nextval('so_sku_xref_seq') primary key,
  req_qty int not null,
  sales_order_id int null
	REFERENCES sales_order(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  sales_sku_id int null
	REFERENCES so_sku(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);
CREATE INDEX so_sku_xref_indx1 ON so_sku_xref(sales_order_id,sales_sku_id);

create table so_sku_pickrec (
  id serial primary key,
  sku_xref_id int null
	REFERENCES  so_sku_xref(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  person text not null,
  qty int not null,
  occured timestamp not null default now()
);

CREATE INDEX so_sku_pickrec_indx1 on so_sku_pickrec(sku_xref_id);

CREATE SEQUENCE so_tracking_seq;
create table so_tracking (
  sales_order_id int not null
	REFERENCES sales_order(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  weight real null,
  tracking_number text null
);

create sequence shipped_packages_seq;
create table shipped_packages (
  id int default nextval('shipped_packages_seq') primary key,
  sales_order_id int null
	REFERENCES sales_order(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  package_number int null,
  voided  char(1) not null,
  sono text,
  weight text,
  cost text,
  print_id text,
  workstation text not null default current_user,
  tracking text,
  occured timestamp not null default now()
);
CREATE index shipped_packages_indx1 on shipped_packages (occured);

create sequence package_insurance_seq;
create table package_insurance (
  id int default nextval('package_insurance_seq') primary key,
  number text not null,
  sales_order_id int not null
	REFERENCES sales_order(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  package_number int not null
);


create sequence ups_packages_seq;
create table ups_packages (
  id int default nextval('ups_packages_seq') primary key,
  voided char(1) not null,
  sono text,
  weight text,
  cost text,
  print_id text,
  workstation text not null default current_user,
  tracking text,
  occured timestamp not null default now()
);
CREATE index ups_packages_indx1 on ups_packages (occured);


create sequence so_sku_shipment_seq;
create table so_sku_shipment (
   id int default nextval('so_sku_shipment_seq') primary key,
   sales_order_id int null
	REFERENCES sales_order(id)
	MATCH FULL
	ON DELETE CASCADE 
	ON UPDATE CASCADE,
  so_sku_id int not null
	REFERENCES so_sku(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  package_id int null
  	REFERENCES ups_packages(id)
	MATCH FULL
	ON DELETE set null
	ON UPDATE set null,
  pkg_number int not null,
  shipped int not null
);
create index so_sku_shipment_indx1 on so_sku_shipment(sales_order_id,so_sku_id);

create sequence credit_cards_seq;
create table credit_cards (
  id int default nextval('credit_cards_seq') primary key,
  name text not null,
  address1 text null,
  address2 text null,
  city  text null,
  state text null,
  zip text null,
  card_num text null,
  ccv text null,
  mon text null,
  year text null,
  via text null,
  comments text null,
  country text null,
  international boolean null,
  recorded timestamp not null default now()
);

CREATE INDEX credit_cards_indx1 on credit_cards(recorded);

CREATE SEQUENCE cc_authorizations_seq;
create table cc_authorizations (
	id int default nextval('cc_authorizations_seq') primary key,
	should_charge numeric(7,2) not null,
	transaction text not null,
	sono text not null,
	amount numeric(7,2) not null,
	name text not null,
	avs text not null,
	descrip text not null,
	code text not null,
	allmed_approved boolean not null,
	charged_by text not null,
	charged_from text not null,
	date_recorded timestamp not null,
	comments text null,
	card_id int not null
		REFERENCES credit_cards(id)
		MATCH FULL
		ON DELETE CASCADE
		ON UPDATE CASCADE,
	used boolean not null default 'f',
	status text not null,
	processor_approved boolean not null,
	forced boolean null
);
create unique index cc_authorizations_indx1 on cc_authorizations( id );
create unique index cc_authorizations_indx2 on cc_authorizations( transaction );
create index cc_authorizations_indx3 on cc_authorizations( sono );
create index cc_authorizations_indx4 on cc_authorizations( sono,amount,used );

CREATE SEQUENCE cc_pending_charges_seq;
create table cc_pending_charges (
	id int default nextval('cc_pending_charges_seq') primary key,
	amount numeric(7,2) not null,
	authorization_id int not null
		REFERENCES cc_authorizations(id)
		MATCH FULL
		ON DELETE CASCADE
		ON UPDATE CASCADE
);
create index cc_pending_charges_indx1 on cc_pending_charges( authorization_id );


create sequence cc_batch_seq;
create table cc_batch (
  id int default nextval('cc_batch_seq') primary key,
  status text null,
  amount numeric(7,2) not null,
  batch_number text not null,
  time_queued timestamp not null,
  charging_authorization_id int not null
	REFERENCES cc_authorizations(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  transaction text not null,
  authorization_id int not null
	REFERENCES cc_authorizations(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  complete boolean not null
);

create index cc_batch_indx1 on cc_batch(complete);



-------------- end credit cards --------


-------------- begin forum -------------


create sequence forums_seq;
create table forums (
  id int default nextval('forums_seq') primary key,
  name text,
  descrip text
);

create sequence forum_post_seq;
create table forum_post (
 id bigint default nextval('forum_post_seq') primary key,
 parent_id bigint null
	REFERENCES forum_post(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
 poster text not null,
 subject text not null,
 body text not null,
 internal boolean null
);
create index forum_post_indx1 on forum_post( parent_id );


create sequence forum_post_parents_seq;
create table forum_post_parents (
  id bigint default nextval('forum_post_parents_seq') primary key,
  post_id bigint not null
	REFERENCES forum_post(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
  parent_id bigint not null
	REFERENCES forum_post(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE
);
create index forum_post_parents_indx1 on forum_post_parents( parent_id );


CREATE FUNCTION beginning_of_last_month() RETURNS date STABLE AS
        'SELECT (( now() - ( extract( DAY from  now() )-1 ||'' day'')::interval )::date-''1 month''::interval)::date'
LANGUAGE 'sql';

CREATE FUNCTION end_of_last_month() RETURNS date STABLE AS
    'SELECT ( now() - ( extract( DAY from  now() ) ||'' day'')::interval )::date'
LANGUAGE 'sql';



CREATE FUNCTION sbt_date( text ) returns date IMMUTABLE  AS 'select to_date( $1, ''MM/DD/YY'' )' language 'SQL';


create FUNCTION web_onhand( text ) returns integer AS 'select on_hand from sku where code = substr( $1,4)' language 'SQL';
create FUNCTION web_isbn( text ) returns integer AS 'select on_hand from sku where code = substr( $1,4)' language 'SQL';
----------------  end forum ------------





