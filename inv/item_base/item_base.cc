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
#include <map>
#include <sstream>
#include "combo_gen.h"
#include "item_base.h"

static const size_t HASH_M = 49409;
static const ID rb_method_db_pk = rb_intern("db_pk");
static const ID rb_method_to_s = rb_intern("to_s");
static const ID rb_method_type = rb_intern("type");
static const ID rb_method_attribute = rb_intern("attribute");

item_storage::item_storage(){
	attr_order = new attr_order_t;
	sku_attribute_values = new sku_attribute_values_t;
	
	attribute_values_sku = new attribute_values_sku_t;
	values_attribute = new values_attribute_t;
	attribute_values = new attribute_values_t;
}



item_storage::~item_storage(){
	delete attr_order;

	delete sku_attribute_values;
	delete attribute_values;
	delete attribute_values_sku;
	delete values_attribute;
}


std::set<VALUE>
item_storage::sku_attributes( const sku_attribute_values_t::iterator &attr_values ){

	std::set<VALUE> ret;

	// did we find any?
	if ( sku_attribute_values->end() != attr_values ){

		// loop through each value
		for ( set_value_t::iterator attr_value = attr_values->second.begin(); attr_values->second.end() != attr_value; ++attr_value ){

			// look up the attribute for the value
			values_attribute_t::iterator attr = values_attribute->find( *attr_value );
			if ( values_attribute->end() != attr ){
				ret.insert( attr->second );
			}
		}

	}
	return ret;
}



std::set<VALUE>
item_storage::sku_attributes( VALUE sku ){

	// find the values that the sku holds
	return sku_attributes( sku_attribute_values->find( sku ) );

}

VALUE
item_storage::sku_attribute_value_for_attribute( VALUE sku, VALUE attribute ){
	VALUE ret = 0;
	// first find the attribute values the sku holds
	sku_attribute_values_t::iterator it = sku_attribute_values->find( sku );
	// did we find anything?
	if ( sku_attribute_values->end() != it ){

		// loop through each attribute_value.. 
		for ( set_value_t::iterator attr_val = it->second.begin(); it->second.end() != attr_val; ++attr_val ){

			// does the attribute value's attribute equal the one that we were passed?
			values_attribute_t::iterator attr = values_attribute->find( *attr_val );

			if ( attribute == attr->second ){
				ret = *attr_val;
				break;
			}
		}
	}

	return ret;
}



static VALUE cItemBase;

static void
delete_item(item_storage *ptr){
	delete ptr;
}


static void
skus_mark( item_storage *storage )
{

	rb_gc_mark( storage->skus );

}


static VALUE
ItemBase_new( VALUE argc, VALUE *argv, VALUE self ){
	item_storage *item=new item_storage;
	VALUE obj =  Data_Wrap_Struct(self, skus_mark, delete_item, item);
	rb_obj_call_init(obj, argc, argv);
	return obj;
}

static VALUE
ItemBase_init( VALUE self, VALUE obj )
{
  	item_storage *item;
 	Data_Get_Struct(self, item_storage, item);
 	item->id = FIX2INT(obj);
	read_skus( item );
	return self;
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
compute_hash(VALUE attr_val,size_t *hash )
{
	(*hash) += ( FIX2INT( rb_funcall( attr_val, rb_method_db_pk,0 ) ) * HASH_M );
	return Qnil;
}



static VALUE
ItemBase_attribute_values_for_attribute( VALUE obj, VALUE attribute, VALUE selected_values ){
	item_storage *item;
	Data_Get_Struct(obj, item_storage, item );

	VALUE ret = rb_ary_new();
	std::pair<attribute_values_sku_t::const_iterator,attribute_values_sku_t::const_iterator> skus;

	if ( RARRAY(selected_values)->len ){
		//  compute our hash by looking at each attribute values id
		size_t hash = 0;

		rb_iterate(RB_METHOD(rb_each), selected_values, RB_METHOD(compute_hash), (VALUE)&hash );

		// now find all the skus that have the attribute values 
		skus = item->attribute_values_sku->equal_range( hash );
	} else {
		skus = std::pair<attribute_values_sku_t::const_iterator,attribute_values_sku_t::const_iterator>( item->attribute_values_sku->begin(), item->attribute_values_sku->end() );
	}

	std::set<VALUE> found;
	// loop through each one, inserting the value they have for the attribute into our return array
	for ( attribute_values_sku_t::const_iterator sku=skus.first; skus.second != sku; ++sku ){
		VALUE av = item->sku_attribute_value_for_attribute( sku->second, attribute );
		if ( ( av ) && ( ! found.count( av ) ) ) {
			found.insert( av );
			rb_ary_push(ret,av);
		}
	}
	return ret;
}


static VALUE
ItemBase_attributes_for_pass( VALUE obj, VALUE pass_num, VALUE selected_values )
{
	item_storage *item;
	int pass = FIX2INT( pass_num );
	Data_Get_Struct(obj, item_storage, item );

	if ( item->attr_order->size() <= pass ){
		return rb_ary_new();
	}

	set_value_t *attributes = &(*(item->attr_order))[pass];

	VALUE ret = rb_ary_new2( attributes->size() );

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

		// now that we've found the skus, we need to narrow the attributes returned to only the one's held by the remaining skus
		for ( attribute_values_sku_t::const_iterator sku=skus.first; skus.second != sku; ++sku ){

			// look up the attributes that the sku holds
			std::set<VALUE> skus_attributes = item->sku_attributes( sku->second );

			// find the intersection of the attributes already found and the attributes held by the sku
			std::set_intersection( attributes->begin(), attributes->end(), skus_attributes.begin(),skus_attributes.end(),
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

void
validate_combo( int pass, 
		item_storage *item,
		std::list< attribute_storage >::iterator attribute,
		std::list< attribute_storage >::iterator end,
		set_value_t values,
		VALUE rb_ary )
{

	bool is_end = false;
	std::list< attribute_storage >::iterator next_attribute = attribute;

	if ( ++next_attribute == end ){
		is_end = true;
	}

	//	std::cout <<  "Testing: " << STR2CSTR( rb_funcall( attribute->attribute, rb_method_to_s,0 ) ) << "   is_end: " << is_end << std::endl;

	for ( set_value_t::iterator attr_val = attribute->values.begin(); attr_val != attribute->values.end(); ++attr_val ){

		//		std::cout <<  "          " << STR2CSTR( rb_funcall( *attr_val, rb_method_to_s,0  ) ) << std::endl;


		if ( is_end ){
			size_t hash = 0;

			for ( set_value_t::iterator val=values.begin(); values.end() != val; ++val ){
				compute_hash( *val, &hash );
			}
			compute_hash( *attr_val, &hash );

			size_t num_skus = item->attribute_values_sku->count( hash );

			if ( ! num_skus ) {
			
				std::stringstream msg;

				msg << "Pass " << pass << ": No sku matches:\n";
				values.insert( *attr_val );
				for ( set_value_t::iterator val=values.begin(); values.end() != val; ++val ){
					VALUE a=rb_funcall( *val, rb_method_attribute,0 );
					msg << "    " << STR2CSTR( rb_funcall( a, rb_method_to_s,0 ) )
					    << "->" << STR2CSTR( rb_funcall( *val, rb_method_to_s,0 ) ) << "\n";
				}
				rb_ary_push( rb_ary, rb_str_new2( msg.str().c_str() ) );
			} else if ( num_skus > 1 ){
				++pass;
				// do we have any valid passes left
				if ( pass < item->attr_order->size() ) {
					std::list< attribute_storage > attr_values;
		
					// get all the attributes that are possible for the next pass
					set_value_t attributes = (*(item->attr_order))[pass];
					std::set<VALUE> tmp_attributes;

					// now find all the skus that have the remaining attribute values 

					std::pair<attribute_values_sku_t::const_iterator,attribute_values_sku_t::const_iterator> skus =
						item->attribute_values_sku->equal_range( hash );

					// now that we've found the skus, we need to narrow the attributes returned to only the one's held by the remaining skus
					for ( attribute_values_sku_t::const_iterator sku=skus.first; skus.second != sku; ++sku ){

						// look up the attributes that the sku holds
						std::set<VALUE> skus_attributes = item->sku_attributes( sku->second );

						// find the intersection of the attributes already found and the attributes held by the sku
						std::set_intersection( attributes.begin(), attributes.end(), skus_attributes.begin(),skus_attributes.end(),
								       std::insert_iterator<std::set<VALUE> >( tmp_attributes, tmp_attributes.begin() ) );
						// swap them for the next sku loop
						attributes = tmp_attributes;
						tmp_attributes.clear();

						for ( set_value_t::iterator attr = attributes.begin(); attributes.end() != attr; ++attr ){
						
							set_value_t *avset;
							bool found = false;
							for ( std::list< attribute_storage >::iterator it=attr_values.begin(); attr_values.end() != it; ++it ){
								if ( it->attribute == *attr ){
									avset = &(it->values);
									found = true;
									break;
								}
							}
							if ( ! found ) {
								attr_values.push_back( attribute_storage( *attr ) );
								avset=&( attr_values.back().values );
							}
							VALUE attr_val = item->sku_attribute_value_for_attribute( sku->second, *attr );
							if ( attr_val && ! avset->count( attr_val )  ) {
								avset->insert( attr_val );
							}
						}
					}

					if ( attr_values.empty() ) {
						std::stringstream msg;
						msg << "Pass " << pass << ": Did not find any attributes in common between remaining skus after selection of:\n";
						values.insert( *attr_val );
						for ( set_value_t::iterator val=values.begin(); values.end() != val; ++val ){
							VALUE a=rb_funcall( *val, rb_method_attribute,0 );
							msg << "    " << STR2CSTR( rb_funcall( a, rb_method_to_s,0 ) )
							    << "->" << STR2CSTR( rb_funcall( *val, rb_method_to_s,0 ) ) << "\n";
						}
						rb_ary_push( rb_ary, rb_str_new2( msg.str().c_str() ) );	
					} else {
						set_value_t tmp_values( values );
						//	tmp_values.insert( *attr_val );
						validate_combo(pass, item, attr_values.begin(),attr_values.end(),tmp_values, rb_ary ); 
					}
					
				} else {
					std::stringstream msg;
					msg << "Pass " << pass << ": No more passes, but more than one sku remains for attributes:\n";
					values.insert( *attr_val );
					for ( set_value_t::iterator val=values.begin(); values.end() != val; ++val ){
						VALUE a=rb_funcall( *val, rb_method_attribute,0 );
						msg << "    " << STR2CSTR( rb_funcall( a, rb_method_to_s,0 ) )
						    << "->" << STR2CSTR( rb_funcall( *val, rb_method_to_s,0 ) ) << "\n";
					}
					rb_ary_push( rb_ary, rb_str_new2( msg.str().c_str() ) );	
				}
				
				// get all the attributes that are possible for the next pass
				set_value_t *attributes = &(*(item->attr_order))[pass];
			}

		} else {
			set_value_t tmp_values( values );
			tmp_values.insert( *attr_val );
			validate_combo(pass, item, next_attribute, end, tmp_values, rb_ary );

		}
	}
	
}

static VALUE
ItemBase_error_messages( VALUE obj )
{
	item_storage *item;
	Data_Get_Struct(obj, item_storage, item );

	VALUE ret = rb_ary_new();
	
	std::list<VALUE> skus;

	std::list< attribute_storage > attr_values;
	
	// get all the attributes that are possible for the first pass
	set_value_t *attributes = &(*(item->attr_order))[1];

	// loop through each sku.
	for ( sku_attribute_values_t::iterator sku = item->sku_attribute_values->begin(); item->sku_attribute_values->end() != sku; ++sku ) {

		set_value_t sku_attribs = item->sku_attributes( sku );
		// if sku doesn't have all the attributes it should have in order to qualify for the first pass, then it's invalid
		if ( ! std::includes( sku_attribs.begin(), sku_attribs.end(), attributes->begin(), attributes->end() ) ){
			std::stringstream msg;
			msg << "Pass 1: " << STR2CSTR( rb_funcall( sku->first, rb_method_to_s,0 ) )
			    << " Doesn't have all attributes needed to be included.\n";
			rb_ary_push(ret,rb_str_new2(msg.str().c_str() ) );
		} else {
			for ( set_value_t::iterator attr = attributes->begin(); attributes->end() != attr; ++attr ){
				set_value_t *avset;
				bool found = false;
				for ( std::list< attribute_storage >::iterator it=attr_values.begin(); attr_values.end() != it; ++it ){
					if ( it->attribute == *attr ){
						avset = &(it->values);
						found = true;
						break;
					}
				}
				if ( ! found ) {
					attr_values.push_back( attribute_storage( *attr ) );
					avset=&( attr_values.back().values );
				}
				VALUE attr_val = item->sku_attribute_value_for_attribute( sku->first, *attr );
				if ( attr_val && ! avset->count( attr_val )  ) {
					avset->insert( attr_val );
				}
			}
		}
	}


// 			for ( std::list< attribute_storage >::iterator it = attr_values.begin(); attr_values.end() != it; ++it ){
// 				std::cout << STR2CSTR( rb_funcall( it->attribute, rb_method_to_s,0 ) ) << std::endl;
// 				for ( set_value_t::iterator val=it->values.begin(); it->values.end() != val; ++val ){
// 					std::cout << "          " << STR2CSTR( rb_funcall( *val, rb_method_to_s,0 ) ) << std::endl;
// 				}
// 			}

	if ( ! attr_values.empty() ) {
		validate_combo(1, item, attr_values.begin(),attr_values.end(),set_value_t(), ret ); 
	}
	
	return ret;
}



static VALUE
ItemBase_skus( VALUE obj )
{
	item_storage *item;
	Data_Get_Struct(obj, item_storage, item );

	return item->skus;
}

static VALUE
ItemBase_get_attribute_order( VALUE obj, VALUE attr ){
	item_storage *item;
	Data_Get_Struct(obj, item_storage, item );

	int ret=1;
	for ( int pass=2; pass < item->attr_order->size(); ++pass ){
		set_value_t *attributes = &(*(item->attr_order))[pass];
		if ( attributes->count( attr ) ) {
			ret=pass;
			break;
		}
	}
	return INT2FIX(ret);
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
	rb_define_method(cItemBase, "sku_attributes", RB_METHOD(ItemBase_sku_attributes), 0 );
	rb_define_method(cItemBase, "skus_with_values", RB_METHOD(ItemBase_skus_with_values ), 1 );
	rb_define_method(cItemBase, "attributes_for_pass", RB_METHOD(ItemBase_attributes_for_pass), 2 );
	rb_define_method(cItemBase, "attribute_values_for_attribute", RB_METHOD(ItemBase_attribute_values_for_attribute), 2 );
	rb_define_method(cItemBase, "error_messages", RB_METHOD(ItemBase_error_messages), 0 );
	rb_define_method(cItemBase, "skus",RB_METHOD(ItemBase_skus), 0 );
	rb_define_method(cItemBase, "get_attribute_order", RB_METHOD(ItemBase_get_attribute_order), 1 );
}




void
read_skus( item_storage *item )
{
	item->skus = rb_ary_new();
	PGconn *conn;
	VALUE db = rb_eval_string("DB.instance");
	Data_Get_Struct(db, PGconn, conn);

	int i,row,field;
	char dest[10];

	snprintf( dest,10,"%i",item->id );

	VALUE 	cur_attr;

	gnu::hash_map<int,VALUE> attributes;
	gnu::hash_map<int,VALUE> attribute_values;

	VALUE 	hash_c 	    = rb_eval_string("Hash");
	VALUE 	inv 	    = rb_eval_string("INV");
	ID 	sku_id 	    = rb_intern("SKU");
	ID 	attr_val_id = rb_intern("AttributeValue");
	ID 	attr_id     = rb_intern("Attribute");

	VALUE 	sku = rb_const_get(inv,sku_id);
	VALUE 	attr 	 = rb_const_get(inv,attr_id);
	VALUE 	attr_val = rb_const_get(inv,attr_val_id);


	ID 	new_method 	   = rb_intern("new");
	ID 	find_method 	   = rb_intern("find");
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
	set_value_t *cur_attr_set;
	set_value_t *sku_attr_vals;
 	char *aid="";
 	char *sid="";

 	rb_hash_aset( hash,id, rb_str_new2("1" ) );
 	rb_hash_aset( hash,name, rb_str_new2("test" ) );
 	rb_hash_aset( hash,type_id, INT2FIX(1) );

	gnu::hash_map<int,bool> dup_check;

	std::list<size_t> sku_values;

 	for ( row=0; row<PQntuples(res); ++row ){
 	       	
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

		// create sku if the sku id column has changed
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

			rb_ary_push(item->skus,cur_sku);
    		}


		// if the attribute value field is not null then we need to add
		// the attribute value to the sku
		if (! PQgetisnull( res,row,2) ) {

			int avid =  atoi( PQgetvalue(res,row,2) );
			VALUE av;
			// we now find or create the attribute value that the id refers to.
			gnu::hash_map<int,VALUE>::iterator attr_v_it =  attribute_values.find( avid );
			if ( attribute_values.end() == attr_v_it ){
				rb_hash_aset( hash,id, INT2FIX( avid ) );
				av = rb_funcall( attr_val, new_method,1,hash );	
				attribute_values.insert( gnu::hash_map<int,VALUE>::value_type( avid,av ) );
			} else {
				av = attr_v_it->second;
			}
			// convert attribute id to int
			int i_aid = atoi( PQgetvalue(res,row,1) );

			// we now find or create the attribute that the value refers to.
			gnu::hash_map<int,VALUE>::iterator attr_it =  attributes.find( i_aid );

			if ( attributes.end() == attr_it ){
				
				// set our hash id for the use of the new attribute
				rb_hash_aset( hash,id, INT2FIX( i_aid ) );

				// and create it
				cur_attr=rb_funcall( attr, find_method,1,hash );

				// insert it into our hash so we don't recreate it later
				attributes.insert( gnu::hash_map<int,VALUE>::value_type( i_aid,cur_attr ) );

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
				
				std::pair<attribute_values_t::iterator,bool> ret = item->attribute_values->insert( attribute_values_t::value_type( cur_attr, set_value_t() ) );
				cur_attr_set = &(ret.first->second);

				// and insert it into the vector
				(*(item->attr_order))[element].insert( cur_attr );
			} else {
				cur_attr = attr_it->second;
				cur_attr_set =  &(item->attribute_values->find( cur_attr )->second);
				
			}

			// insert the mapping between the attribute value and the attribute
			item->values_attribute->insert( values_attribute_t::value_type( av,cur_attr ) );

			sku_values.push_back( avid );
			cur_attr_set->insert( av );
			sku_attr_vals->insert( av );

			rb_funcall( av, set_attribute,1,cur_attr );

			rb_funcall( cur_sku, push_attribute_val,1,av );
   		}

	}

	PQclear(res);

}
