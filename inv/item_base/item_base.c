/* -*- Mode: C++; tab-width: 8; indent-tabs-mode: t; c-basic-offset: 8 -*- */
/*
 * $Id$ 
 * Copyright (C) 2002 Nathan Stitt  
 * See file COPYING for use and distribution permission.
 */

#include "ruby.h"
#include <libpq-fe.h>
 
VALUE cItemBase;
VALUE cDumb_Hash;
VALUE cSku_Hash;

//static PGconn* get_pgconn( VALUE );

char sql[800] = "select " \
"sku.id as sid, " \
"attribute.id as aid, " \
"attribute_value.id as avid, " \
"sku.webonly, " \
"sku.code, " \
"sku.descrip, " \
"sku.um, " \
"sku.price1, sku.level1," \
"sku.price2, sku.level2," \
"sku.price3, sku.level3," \
"sku.price4, sku.level4," \
"sku.price5, sku.level5," \
"sku.price6, sku.level6," \
"attribute.name,  attribute.type_id, " \
"attribute_value.attribute_id, attribute_value.value " \
"from "  \
"attribute right join (attribute_value " \
"  right join (sku_attribute_value " \
"  right join (sku " \
"  join sku_items on ( " \
"sku.id=sku_items.sku and sku_items.item =            ) ) " \
"on " \
"( sku_attribute_value.sku = sku.id ) ) " \
"on " \
"( attribute_value.id=sku_attribute_value.attribute_value ) ) " \
"on " \
"( attribute.id=attribute_value.attribute_id ) order by sku.code,attribute.id" ;

static VALUE
ItemBase_init( self, obj )
    VALUE self,obj;
{
	rb_iv_set( self, "@item_id", obj );
	return self;
}




static VALUE
ItemBase_read_skus( self, db )
	VALUE self, db;
{
	PGconn *conn;
	int i,row,field;
	char dest[10];
	Data_Get_Struct(db, PGconn, conn);
	snprintf( dest,10,"%i",NUM2INT( rb_iv_get(self, "@item_id") ) );

	VALUE 	cur_attr;

	VALUE 	hash_c 	    = rb_eval_string("Hash");
	VALUE 	inv 	    = rb_eval_string("INV");
	ID 	sku_id 	    = rb_intern("SKU");
	ID 	attr_val_id = rb_intern("AttributeValue");
	ID 	attr_id     = rb_intern("Attribute");

	VALUE 	sku = rb_const_get(inv,sku_id);
	VALUE 	attr 	 = rb_const_get(inv,attr_id);
	VALUE 	attr_val = rb_const_get(inv,attr_val_id);
	VALUE 	av;

	ID 	hs 		   = rb_intern("[]=");
	ID 	new_method 	   = rb_intern("new");
	ID 	find_method 	   = rb_intern("find");
	ID 	reindex 	   = rb_intern("rehash");
	ID 	hash_clear 	   = rb_intern("clear");
	ID 	set_attribute 	   = rb_intern("attribute=");
	ID 	push_attribute_val = rb_intern("push_attribute_value");


	VALUE 	id	     = rb_str_new2("id");
	VALUE 	webonly	     = rb_str_new2("webonly");
	VALUE 	code 	     = rb_str_new2("code");
	VALUE 	descrip      = rb_str_new2("descrip" );
	VALUE 	um 	     = rb_str_new2("um");
	VALUE 	price1 	     = rb_str_new2("price1");
	VALUE 	level1 	     = rb_str_new2("level1");
	VALUE 	price2 	     = rb_str_new2("price2");
	VALUE 	level2 	     = rb_str_new2("level2");
	VALUE 	price3	     = rb_str_new2("price3");
	VALUE 	level3	     = rb_str_new2("level3");
	VALUE 	price4	     = rb_str_new2("prcice4");
	VALUE 	level4	     = rb_str_new2("level4");
	VALUE 	price5	     = rb_str_new2("price5");
	VALUE 	level5	     = rb_str_new2("level5");
	VALUE 	price6	     = rb_str_new2("price6");
	VALUE 	level6	     = rb_str_new2("level6");
	VALUE 	name	     = rb_str_new2("name");
	VALUE 	type_id	     = rb_str_new2("type_id");
	VALUE 	attribute_id = rb_str_new2("attribute_id");
	VALUE 	value	     = rb_str_new2("value");


	VALUE hash = rb_hash_new();

 	for ( i=0; i<10; ++i ){
 		if ( dest[i] != '\0' )
 			sql[500+i] = dest[i];
 		else
 			break;
 	}

 	PGresult *res = PQexec(conn, sql );
 	if ( PQresultStatus(res) != PGRES_TUPLES_OK )
 		rb_raise(rb_eStandardError, "query failed");


 	VALUE cur_sku;
 	char *aid="";
 	char *sid="";

 	rb_hash_aset( hash,id, rb_str_new2("1" ) );
 	rb_hash_aset( hash,name, rb_str_new2("test" ) );
 	rb_hash_aset( hash,type_id, INT2FIX(1) );

	VALUE skus = rb_ary_new();

 	for ( row=0; row<PQntuples(res); ++row ){
 	       	rb_funcall( hash,hash_clear,0 );
   		if ( PQgetvalue(res,row,3)[0] == 'f' ) {
 			rb_funcall( hash,hs,2,webonly, Qfalse );
 		} else {
			rb_funcall( hash,hs,2,webonly, Qtrue );
  		}

 		rb_hash_aset( hash,code, rb_str_new2(PQgetvalue(res,row,4 ) ) );
 		rb_hash_aset( hash,descrip,rb_str_new2(PQgetvalue(res,row,5 ) ) );
		rb_funcall( hash,hs,2,um,rb_str_new2(PQgetvalue(res,row,6 ) ) );
		rb_hash_aset( hash,price1,rb_float_new( strtod( PQgetvalue(res,row,7 ),NULL) ) );
		rb_hash_aset( hash,level1,INT2FIX( atoi( PQgetvalue(res,row,8 ) ) ) );
		rb_hash_aset( hash,price2,rb_float_new( strtod( PQgetvalue(res,row,9 ),NULL) ) );
		rb_hash_aset( hash,level2,INT2FIX( atoi( PQgetvalue(res,row,10 ) ) ) );
		rb_hash_aset( hash,price3,rb_float_new( strtod( PQgetvalue(res,row,11 ),NULL) ) );
		rb_hash_aset( hash,level3,INT2FIX( atoi( PQgetvalue(res,row,12 ) ) ) );
		rb_hash_aset( hash,price4,rb_float_new( strtod( PQgetvalue(res,row,13 ),NULL) ) );
		rb_hash_aset( hash,level4,INT2FIX( atoi( PQgetvalue(res,row,14 ) ) ) );
		rb_hash_aset( hash,price5,rb_float_new( strtod( PQgetvalue(res,row,15 ),NULL) ) );
		rb_hash_aset( hash,level5,INT2FIX( atoi( PQgetvalue(res,row,16 ) ) ) );
		rb_hash_aset( hash,price6,rb_float_new( strtod( PQgetvalue(res,row,17 ),NULL) ) );
		rb_hash_aset( hash,level6,INT2FIX( atoi( PQgetvalue(res,row,18 ) ) ) );
		rb_hash_aset( hash,name,rb_str_new2(PQgetvalue(res,row,19 ) ) );
		rb_hash_aset( hash,type_id,INT2FIX( atoi( PQgetvalue(res,row,20 ) ) ) );
		rb_hash_aset( hash,attribute_id,INT2FIX( atoi( PQgetvalue(res,row,21 ) ) ) );
		rb_hash_aset( hash,value,rb_str_new2(PQgetvalue(res,row,22 ) ) );

  		if ( strncmp( PQgetvalue(res,row,0), sid, 15 ) ) {
   			sid=PQgetvalue(res,row,0);
			rb_hash_aset( hash,id, INT2FIX( atoi( sid ) ) );
  			rb_funcall( hash,hs,2,id,INT2FIX( atoi( sid ) ) );
  			cur_sku=rb_funcall( sku, new_method,1,hash );
			rb_ary_push(skus,cur_sku);
    		}


  		if ( ( ! PQgetisnull( res,row,1) ) &&
 		     strncmp( PQgetvalue(res,row,1), aid,15 ) ) {
  			aid=PQgetvalue(res,row,1);
 			rb_funcall( hash,hs,2,id,
 				    INT2FIX( atoi( aid) ) );
 			cur_attr=rb_funcall( attr, find_method,1,hash );
   		}

  		if (! PQgetisnull( res,row,2) ) {
  			rb_funcall( hash,hs,2,id,
  				    INT2FIX( atoi(PQgetvalue(res,row,2) ) ) );
			av = rb_funcall( attr_val, new_method,1,hash );
			rb_funcall( av, set_attribute,1,cur_attr );
			rb_funcall( cur_sku, push_attribute_val,1,av );
   		}
	}
	
	return skus;

// 	//	rb_funcall(hash, hash_set_method,2,rb_str_new2("id"), rb_str_new2("glory") );

// 	return Data_Wrap_Struct(cur_attr, 0, 0, 0); ///w/INT2FIX( row );//hash;
// 	//return  	rb_str_new2( sql );
// 	//	strncat(sql, const char *src, size_t n);

//     //    if (conn == 0) rb_raise(rb_ePGError, "closed connection");//
//     //PGconn *conn = get_pgconn(db);
// 	//return INT2NUM( strlen( sql ) );
// 		//	return 
}

Init_ItemBase(){
	cItemBase = rb_define_class("ItemBase", rb_cObject);
	rb_define_method(cItemBase, "initialize", ItemBase_init, 1 );
	rb_define_method(cItemBase, "read_skus", ItemBase_read_skus, 1 );

	
}




#if 0

	cDumb_Hash = rb_define_class("DumbHash", rb_cObject );
	rb_define_method(cDumb_Hash, "get_value", Dumb_Hash_get_value, 1);

	cSku_Hash = rb_define_class("SkuHash", cDumb_Hash );
	rb_define_method(cDumb_Hash, "get_value", Sku_Hash_get_value, 1);


static VALUE
Dumb_Hash_get_value( VALUE self, VALUE value ) {
	return Qfalse;
}

struct sku_vals {
	

};

static VALUE
Sku_Hash_get_value( VALUE self, VALUE value ) {
	char* val = STR2CSTR(value);
	struct sku_vals *vals;
	Data_Get_Struct(self, sku_vals , vals );

	if ( ! strncmp( val, "webonly" ) )
		return vals->webonly;
	

, :code, :descrip, :um, :price1, :level1, :price2, :level2, :price3, :level3, :price4, :level4, :price5, :level5, :price6, :level6
	

}
 
#endif
