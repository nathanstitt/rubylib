/* -*- Mode: C++; tab-width: 8; indent-tabs-mode: t; c-basic-offset: 8 -*- */
/*
 * $Id$ 
 * Copyright (C) 2002 Nathan Stitt  
 * See file COPYING for use and distribution permission.
 */

#include <ruby.h>
#include <libpq-fe.h>
#include <iostream>
#include <list>

#include "combo_gen.h"
#include "item_base.h"

static const size_t HASH_M = 49409;
static const ID db_pk = rb_intern("db_pk");

item_storage::item_storage(){
	attr_order = new attr_order_t;
	sku_attributes = new sku_attributes_t;
	sku_attribute_values = new sku_attribute_values_t;
	attributes = new attributes_t;
	attribute_values_sku = new attribute_values_sku_t;
}



item_storage::~item_storage(){
	delete attr_order;
	delete sku_attributes;
	delete sku_attribute_values;
	delete attributes;
	delete attribute_values_sku;
}

static VALUE cItemBase;

static void
delete_item(item_storage *ptr){
	delete ptr;
}


static VALUE
ItemBase_new( VALUE argc, VALUE *argv, VALUE self ){
	item_storage *item=new item_storage;
	VALUE obj =  Data_Wrap_Struct(self, 0, delete_item, item);
	rb_obj_call_init(obj, argc, argv);
	return obj;
}

static VALUE
ItemBase_init( VALUE self, VALUE obj )
{
  	item_storage *item;
 	Data_Get_Struct(self, item_storage, item);
 	item->id = FIX2INT(obj);
	return self;
}


static VALUE
get_attribute( attributes_t *hash, int val ){
	attributes_t::iterator it = hash->find(val);
	if ( hash->end() == it  )
		return 0;
	else
		return it->second;
}


static VALUE
ItemBase_sku_attributes( VALUE obj )
{
	item_storage *item;

	Data_Get_Struct(obj, item_storage, item );

	VALUE ret = rb_ary_new();


	for ( attr_order_t::iterator it = item->attr_order->begin();
	      item->attr_order->end() != it; ++it ){

		for ( set_value_t::iterator attr = it->begin();
		      it->end() != attr; ++attr ){

			rb_ary_push(ret, *attr );
		}

	}
	
	return ret;
}

static VALUE
ItemBase_read_skus( VALUE obj, VALUE db )
{
	PGconn *conn;
	int i,row,field;
	item_storage *item;
	char dest[10];

	Data_Get_Struct(obj, item_storage, item );

	Data_Get_Struct(db, PGconn, conn);

	snprintf( dest,10,"%i",item->id );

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
 			sql[566+i] = dest[i];
 		else
 			break;
 	}


 	for ( i=0; i<10; ++i ){
 		if ( dest[i] != '\0' )
 			sql[812+i] = dest[i];
 		else
 			break;
 	}

 	PGresult *res = PQexec(conn, sql );
 	if ( PQresultStatus(res) != PGRES_TUPLES_OK )
 		rb_raise(rb_eStandardError, "query failed");

 	VALUE cur_sku;
	set_value_t *sku_attr_vals;
	set_value_t *sku_attrs;
 	char *aid="";
 	char *sid="";

 	rb_hash_aset( hash,id, rb_str_new2("1" ) );
 	rb_hash_aset( hash,name, rb_str_new2("test" ) );
 	rb_hash_aset( hash,type_id, INT2FIX(1) );

	VALUE skus = rb_ary_new();

	gnu::hash_map<int,bool> dup_check;

	std::list<size_t> sku_values;

 	for ( row=0; row<PQntuples(res); ++row ){
 	       	rb_funcall( hash,hash_clear,0 );
   		if ( PQgetvalue(res,row,3)[0] == 'f' ) {
			rb_hash_aset( hash,webonly,Qfalse );
 		} else {
			rb_hash_aset( hash,webonly,Qtrue );
  		}

 		rb_hash_aset( hash,code, rb_str_new2(PQgetvalue(res,row,4 ) ) );
 		rb_hash_aset( hash,descrip,rb_str_new2(PQgetvalue(res,row,5 ) ) );

 		rb_hash_aset( hash,um,rb_str_new2(PQgetvalue(res,row,6 ) ) );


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
 			if ( ! sku_values.empty() ){
				std::vector<size_t> elements( sku_values.begin(), sku_values.end() );
				std::vector<size_t> results( sku_values.size() + 1, 0);

				for ( int num = 1; num < sku_values.size()+1; ++num ){
					combo_gen<size_t> CG(elements, num);
					while (CG.NextCombination(results)) {
						size_t hash = 0;
						for ( std::vector<size_t>::const_iterator val = results.begin(); results.end() != val; ++val ){
							hash += ( *val * HASH_M );
							item->attribute_values_sku->insert( attribute_values_sku_t::value_type( hash,cur_sku ) );
						}
					}
					results.clear();
				}
 				sku_values.clear();
 			}

   			sid=PQgetvalue(res,row,0);
			rb_hash_aset( hash,id, INT2FIX( atoi( sid ) ) );
  			cur_sku=rb_funcall( sku, new_method,1,hash );

			// create an entry in our sku_attribute_values hash
			std::pair<sku_attribute_values_t::iterator, bool> tmp1 = 
				item->sku_attribute_values->insert( sku_attribute_values_t::value_type( cur_sku,set_value_t() ) );
			sku_attr_vals = &(tmp1.first->second);

			// create an entry in our sku_attributes hash
			std::pair<sku_attributes_t::iterator, bool> tmp2 = 
				item->sku_attributes->insert( sku_attributes_t::value_type( cur_sku,set_value_t() ) );
			sku_attrs = &(tmp2.first->second);

			rb_ary_push(skus,cur_sku);
			
    		}

		//  if field isn't null then we have to assign the attribute to a sku
		if ( ! PQgetisnull( res,row,1) ) {

			// convert attribute id to int
			int i_aid = atoi( PQgetvalue(res,row,1) );

			// check and see if we've created it already
			VALUE tmp_attr=get_attribute(item->attributes, i_aid );
			// nope
			if ( ! tmp_attr ) {
				// set our hash id for the use of the new attribute
				rb_hash_aset( hash,id, INT2FIX( i_aid ) );
				// and create it
				cur_attr=rb_funcall( attr, find_method,1,hash );
				// now we insert it into our attributes hash so we don't create it again for a different sku
				item->attributes->insert( attributes_t::value_type(i_aid, cur_attr ) );
				// see if this attribute has an order associated with it
				// if it does not then we default to one
				int element=1;
				// yes it does so reset our element varible to the proper order
				if ( ! PQgetisnull( res,row,23 ) ) {
					element = atoi( PQgetvalue(res,row,23 ) );
				}
				// check and see if we need to enlarge our attr_order vector
				if ( item->attr_order->size() <= element ) {
					item->attr_order->resize( element+1 );
				}
				// and insert it into the vector
				(*(item->attr_order))[element].insert( cur_attr );
			} else {
				cur_attr=tmp_attr;
			}
			// insert it into the std::set of attributes for the current sku
			sku_attrs->insert( cur_attr );
		}

		if (! PQgetisnull( res,row,2) ) {
			int avid =  atoi( PQgetvalue(res,row,2) );
			rb_hash_aset( hash,id, INT2FIX( avid ) );

			av = rb_funcall( attr_val, new_method,1,hash );

			sku_values.push_back( avid );
			sku_attr_vals->insert( av );
			rb_funcall( av, set_attribute,1,cur_attr );
			rb_funcall( cur_sku, push_attribute_val,1,av );
   		}
	}

	PQclear(res);
	return skus;
}

static VALUE
compute_hash(VALUE attr_val,size_t *hash )
{
	(*hash) += ( FIX2INT( rb_funcall( attr_val, db_pk,0 ) ) * HASH_M );
	return Qnil;
}


static VALUE
ItemBase_attributes_for_pass( VALUE obj, VALUE pass_num, VALUE selected_values )
{
	item_storage *item;
	int pass = FIX2INT( pass_num );
	Data_Get_Struct(obj, item_storage, item );

	std::cout << "Have " << item->attr_order->size() << " paes recorded; currently trying " <<  pass_num << std::endl;
	if ( item->attr_order->size() <= pass ){
		return 	rb_ary_new();
	}

	set_value_t *attributes = &(*(item->attr_order))[pass];

	VALUE ret = rb_ary_new2( attributes->size() );

	std::cerr << "Found: " << attributes->size() << " attributes for pass " << pass << std::endl;
	
	// if it's the first pass, shortcut the process and just return all attributes for that pass
	if ( 1 == pass ) {
		for ( set_value_t::const_iterator it = attributes->begin(); attributes->end() != it; ++it ){
			rb_ary_push(ret, *it );
		}
	} else {

		std::set<VALUE> tmp_attributes;

		// find all the attributes that are possible for the given pass
		
		//  compute our hash by looking at each attribute values id
		size_t hash = 0;
		rb_iterate(RB_METHOD(rb_each), selected_values, RB_METHOD(compute_hash), (VALUE)&hash );

		// now find all the skus that have those attribute values 
		std::pair<attribute_values_sku_t::const_iterator,attribute_values_sku_t::const_iterator> skus = item->attribute_values_sku->equal_range( hash );
		if ( skus.first == skus.second ){
			// raise exception.. didn't find any skus with selected values
		}
		std::cerr << "Found " << item->attribute_values_sku->count( hash ) << " elements out of " << item->attribute_values_sku->size() << std::endl;
		std::cerr << "attributes has " << attributes->size() << " elements" << std::endl;

		// now that we've found the skus, we need to narrow the attributes returned to only the one's held by the remaining skus
		for ( attribute_values_sku_t::const_iterator sku=skus.first; skus.second != sku; ++sku ){

			// look up the attributes that the sku holds
			sku_attributes_t::iterator it = item->sku_attributes->find( sku->second );
			
			// find the intersection of the attributes already found and the attributes held by the sku
			std::set_intersection( attributes->begin(), attributes->end(), it->second.begin(),it->second.end(),
					       std::insert_iterator<std::set<VALUE> >( tmp_attributes, tmp_attributes.begin() ) );

			// swap them for the next sku loop
			(*attributes) = tmp_attributes;
			tmp_attributes.clear();
//			std::cerr << "attributes has " << attributes->size() << " elements" << std::endl;
		}
		
		for ( std::set<VALUE>::const_iterator it = attributes->begin(); attributes->end() != it; ++it ){
			rb_ary_push(ret, *it );
		}
	}

	
	return ret;
}


static VALUE
ItemBase_invalid_skus( VALUE obj )
{
	item_storage *item;
	Data_Get_Struct(obj, item_storage, item );

	VALUE ret = rb_ary_new();

	//  first we loop through each sku.
	for ( sku_attribute_values_t::iterator sku = item->sku_attribute_values->begin(); item->sku_attribute_values->end() != sku; ++sku ) {

		// now loop through each pass.
		for ( int pass=0; pass < item->attr_order->size(); ++pass ){

			// get all the attributes that are possible for that pass
			set_value_t *attributes = &(*(item->attr_order))[pass];

			// if it's the first pass, just ensure that the sku has the attributes for that pass
			if ( 1==pass ){
				sku_attributes_t::iterator sku_attribs_it = item->sku_attributes->find( sku->first );
				if ( item->sku_attributes->end() == sku_attribs_it ){
					// throw exception??? should always be here
					std::cerr << sku->first << " Didn't find sku from item->sku_attribute_values in item->sku_attributes" << std::endl;
				} else {
					if ( ! std::includes( sku_attribs_it->second.begin(), sku_attribs_it->second.end(),
							      attributes->begin(), attributes->end() ) ){

						VALUE array=rb_ary_new2(2);
						rb_ary_push(array,sku->first);
						rb_ary_push(array,rb_str_new2("Doesn't have all attributes needed to be selected on pass 1") );
						rb_ary_push(ret,array);

					}
				}
			}
			// FIXME finish other passes
			
		}

	}
	return ret;
}



static VALUE
ItemBase_skus_with_values( VALUE obj, VALUE values )
{
	item_storage *item;
	Data_Get_Struct(obj, item_storage, item );
	size_t hash = 0;

	rb_iterate(RB_METHOD(rb_each), values, RB_METHOD(compute_hash), (VALUE)&hash );


	std::pair<attribute_values_sku_t::const_iterator,attribute_values_sku_t::const_iterator> skus = item->attribute_values_sku->equal_range( hash );
	VALUE ret=rb_ary_new();
	for ( attribute_values_sku_t::const_iterator sku=skus.first; skus.second != sku; ++sku ){
		rb_ary_push(ret, sku->second );
	}
	return ret;
}


extern "C"
void
Init_ItemBase(){
	cItemBase = rb_define_class("ItemBase", rb_cObject);
	rb_define_singleton_method(cItemBase, "new", RB_METHOD(ItemBase_new),-1);
	rb_define_method(cItemBase, "initialize", RB_METHOD(ItemBase_init), 1 );
	rb_define_method(cItemBase, "read_skus", RB_METHOD(ItemBase_read_skus), 1 );
	rb_define_method(cItemBase, "sku_attributes", RB_METHOD(ItemBase_sku_attributes), 0 );
	rb_define_method(cItemBase, "skus_with_values", RB_METHOD(ItemBase_skus_with_values ), 1 );
	rb_define_method(cItemBase, "attributes_for_pass", RB_METHOD(ItemBase_attributes_for_pass), 2 );
	rb_define_method(cItemBase, "invalid_skus", RB_METHOD(ItemBase_invalid_skus), 0 );
}

