\c template1

drop database nas;

create database nas;

\c nas;

CREATE SEQUENCE item_seq;
CREATE TABLE item (
   id int default nextval('item_seq') primary key,
   title text NOT NULL,
   short_descrip text NOT NULL,
   long_descrip text NOT NULL,
   qty int null
);
CREATE INDEX item_index1 ON item(qty);

CREATE SEQUENCE file_type_seq;
CREATE TABLE file_type (
	id int default nextval('file_type_seq') primary key,
	name text NOT NULL
);
CREATE UNIQUE INDEX file_type_index1 ON file_type(name);

insert into file_type(name) values ( 'Navigation Element' );
insert into file_type(name) values ( 'RGB Thumbnail' );
insert into file_type(name) values ( 'RGB Medium' );
insert into file_type(name) values ( 'Emblem' );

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
	present_order  numeric(2,1) default 0
);
CREATE INDEX web_file_index1 ON web_file(file_type);
CREATE INDEX web_file_index2 ON web_file(descrip);

insert into web_file ( file_type,descrip,location,bytes,height,width ) values ( 1,'Delete','del.gif',596,16,16 );
insert into web_file ( file_type,descrip,location,bytes,height,width ) values ( 2,'No Thumbnail Available','blank.gif',131,70,70 );
insert into web_file ( file_type,descrip,location,bytes,height,width ) values ( 3,'Add','plus.gif',574,16,16 );
insert into web_file ( file_type,descrip,location,bytes,height,width ) values ( 1,'Move Up','up.gif',564,16,16 );
insert into web_file ( file_type,descrip,location,bytes,height,width ) values ( 1,'Move Down','down.gif',569,16,16 );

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
   emblem_id int NULL REFERENCES web_file(id),
	MATCH FULL
	ON DELETE SET NULL
	ON UPDATE CASCADE,
   short_descrip text NULL,
   long_descrip text NULL,
   present_order numeric(2,1) default 0
);
CREATE INDEX category_index ON category(parent_id);

insert into category ( id,parent_id,name,short_descrip,present_order ) values ( 0,null,'Catalog','Catalog Home',0 );
insert into category ( id,parent_id,name,short_descrip,present_order ) values ( 1,null,'Surplus','Surplus Inventory',0 );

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
	ON UPDATE CASCADE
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
   price1 numeric(9,2) NOT NULL,
   level1 text NULL,
   price2 numeric(9,2) NOT NULL,
   level2 text NULL,
   price3 numeric(9,2) NOT NULL,
   level3 text NULL,
   price4 numeric(9,2) NOT NULL,
   level4 text NULL,
   price5 numeric(9,2) NOT NULL,
   level5 text NULL,
   price6 numeric(9,2) NOT NULL,
   level6 text NULL
);
CREATE UNIQUE INDEX sku_index1 ON sku(code);

copy sku (id, webonly,code,descrip,um,price1,level1,price2,level2,price3,level3,price4,level4,price5,level5,price6,level6 ) from stdin;
1	't'	'NOT EXISTENT'	'Sorry, we no longer sell this item.'	0	0	0	0	0	0	0	0	0	0	0	0
\.

SELECT pg_catalog.setval ('sku_seq', 1, true);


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

insert into attribute_type ( id,name ) values ( 1,'Multiple Choice' );
insert into attribute_type ( id,name ) values ( 2,'Numberic Entry' );
insert into attribute_type ( id,name ) values ( 3,'Textual Entry' );

CREATE SEQUENCE attribute_seq;
CREATE TABLE attribute (
   id int default nextval('attribute_seq')  primary key,
   type_id int NOT NULL
	REFERENCES attribute_type(id)
	MATCH FULL
	ON DELETE CASCADE
	ON UPDATE CASCADE,
   name text NOT NULL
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
   value text NOT NULL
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
   present_order numeric(2,1) default 0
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


--CREATE SEQUENCE attribute_depends_seq;
--CREATE TABLE attribute_depends (
--   id int default nextval('attribute_depends_seq')  primary key,
--   item int NOT NULL
--	REFERENCES item(id)
--	MATCH FULL
--	ON DELETE CASCADE
--	ON UPDATE CASCADE,
--   attribute_id int NOT NULL
--	REFERENCES attribute(id)
--	MATCH FULL
--	ON DELETE CASCADE
--	ON UPDATE CASCADE,
--   depends_id int NOT NULL
--	REFERENCES attribute_value(id)
--	MATCH FULL
--	ON DELETE CASCADE
--	ON UPDATE CASCADE
--);
--CREATE INDEX attributes_depends_index1 ON attribute_depends(item);
--CREATE UNIQUE INDEX attribute_depends_index2 ON attribute_depends(item,attribute_id,depends_id);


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


CREATE SEQUENCE users_seq;
CREATE TABLE users (
  id int default nextval('users_seq')  primary key,
  login text NOT NULL,
  password text NOT NULL,
  ticket text NULL,
  timeout int NULL,
  company text NOT NULL,
  name text NOT NULL,
  address1 text not null,
  address2 text null,
  city text not null,
  state text not null,
  zip text not null,
  phone text not null,
  email text not null,
  country text not null,
  disabled boolean null,
  createdon timestamp not null default now()
);

CREATE UNIQUE INDEX users_index1 ON users( login );
CREATE UNIQUE INDEX users_index2 ON users( ticket,disabled );
CREATE UNIQUE INDEX users_index3 ON users( lower(login),disabled );
CREATE UNIQUE INDEX users_index4 ON users( lower(login) );

copy users (id,login,password,ticket,company,name,address1,address2,city,state,zip,phone,country,disabled ) from stdin;
1	nas	FMkkIT6WPZq0Y	\N	Alliance Medical	Nathan Stitt	35227 Blank Rd	\N	Russellville	MO	65074	(573) 782-3466	US	\N
2	holiday	86xNec5TtlPZo	\N	Alliance Medical	Holly Stitt	35227 Blank Rd	\N	Russellville	MO	65074	(573) 782-3466	US	\N
\.
SELECT pg_catalog.setval ('users_seq', 2, true);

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
	ON UPDATE CASCADE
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

copy roles (id,name,description ) from stdin;
1	MASTER_MODIFY	perform all privleged functions to site
2	ITEM_MODIFY	modify items
3	SKU_MODIFY	modify skus and set up new skus
4	CATEGORY_MODIFY	modify item categories and set up new ones
5	ATTR_MODIFY	modify item and sku attributes
6	USER_MODIFY	create or modify users
7	SKU_CREATE	create skus
\.

SELECT pg_catalog.setval ('roles_seq', 7, true);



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
copy users_roles (role_id,user_id ) from stdin;
1	1
2	1
3	1
4	1
5	1
6	1
\.



CREATE SEQUENCE sku_collection_seq;
CREATE TABLE sku_collection (
  id int default nextval('sku_collection_seq') primary key,
  qty int NOT NULL DEFAULT 1,
  present_order numeric(2,1) default 1,
  sku_id int NOT NULL DEFAULT 1
	REFERENCES sku(id)
	MATCH FULL
	ON DELETE SET DEFAULT
	ON UPDATE CASCADE,
  item_id int NULL
	REFERENCES item(id)
	MATCH FULL
	ON DELETE SET NULL
	ON UPDATE CASCADE,
  category_id int NULL
	REFERENCES category(id)
	MATCH FULL
	ON DELETE SET NULL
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

create table my_list_collection(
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
