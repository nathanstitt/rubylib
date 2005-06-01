/* -*- Mode: C++; tab-width: 8; indent-tabs-mode: t; c-basic-offset: 8 -*- */
/*
 * $Id$ 
 * Copyright (C) 2002 Nathan Stitt  
 * See file COPYING for use and distribution permission.
 */

#include <math.h>

#include <iostream>
#include <map>
#include <sstream>

#include "item_base.h"

static const size_t HASH_M = 3;
static const ID rb_method_db_pk = rb_intern("db_pk");
static const ID rb_method_eq = rb_intern("==");
static const ID rb_method_to_s = rb_intern("to_s");
static const ID rb_method_type = rb_intern("type");
static const ID rb_method_sort = rb_intern("sort");
static const ID rb_method_attribute = rb_intern("attribute");

static VALUE cItemBase;

using namespace std;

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
	item->id = NUM2INT(obj);
	item->read_skus();
	return self;
}

static VALUE
ItemBase_refresh_skus( VALUE self )
{
	item_storage *item;
 	Data_Get_Struct(self, item_storage, item);
	item->read_skus();
	return Qtrue;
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
	return rb_funcall( ret, rb_method_sort,0 );
}

static VALUE
ItemBase_num_passes( VALUE obj )
{
	item_storage *item;
	Data_Get_Struct(obj, item_storage, item );
	return INT2FIX( item->attr_order->size()-1 );
}




static VALUE
ItemBase_attribute_values_for_attribute( VALUE obj, VALUE attribute, VALUE selected_values ){
	item_storage *item;
	Data_Get_Struct(obj, item_storage, item );

	VALUE ret = rb_ary_new();
	std::pair<attribute_values_sku_t::const_iterator,attribute_values_sku_t::const_iterator> skus;

	if ( RARRAY(selected_values)->len ){
		//  compute our hash by looking at each attribute values id
		hash_value_t hash = 0;
		VALUE (*m1)(...);// = RB_METHOD(compute_hash);
		VALUE (*m2)(long unsigned int);
		m2 = (VALUE (*)(long unsigned int))RB_METHOD(rb_each);
		m1 = (VALUE (*)(...))RB_METHOD(compute_hash);
		rb_iterate(
			   m2,
			   selected_values,
			   m1,
			   (hash_value_t)&hash );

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
	return rb_funcall( ret, rb_method_sort,0 );
		//	return ret;
}


static VALUE
ItemBase_attributes_for_pass( VALUE obj, VALUE pass_num, VALUE selected_values )
{
	item_storage *item;
	unsigned int pass = FIX2INT( pass_num );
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
		VALUE (*m1)(...);// = RB_METHOD(compute_hash);
		VALUE (*m2)(long unsigned int);
		m2 = (VALUE (*)(long unsigned int))RB_METHOD(rb_each);
		m1 = (VALUE (*)(...))RB_METHOD(compute_hash);
		// find all the attributes that are possible for the given pass
		
		//  compute our hash by looking at each attribute values id
		hash_value_t hash = 0;
		
		rb_iterate( m2, selected_values, m1, (hash_value_t)&hash );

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
	return rb_funcall( ret, rb_method_sort,0 );

}


void dump_skus( std::ostream &msg, set_value_t &skus ){
	size_t cnt = 0;
	for ( set_value_t::iterator sku=skus.begin(); skus.end() != sku; ++sku ){
		if ( cnt > 4 ) {
			msg << " ..... " << ( skus.size() - cnt ) << " more ";
			break;
		}
		msg << STR2CSTR( rb_funcall( *sku, rb_method_to_s,0 ) ) << " ";
	}
}


void dump_values( std::ostream &msg, set_value_t &vals ){
	for ( set_value_t::iterator val=vals.begin(); vals.end() != val; ++val ){
		VALUE a=rb_funcall( *val, rb_method_attribute,0 );
		msg << "    " << STR2CSTR( rb_funcall( a, rb_method_to_s,0 ) )
		    << "->" << STR2CSTR( rb_funcall( *val, rb_method_to_s,0 ) ) << "\n";
	}
}


static VALUE
ItemBase_error_messages( VALUE obj )
{
	item_storage *item;
	Data_Get_Struct(obj, item_storage, item );

 	VALUE ret = rb_ary_new();

 	set_value_t tmp;
 	attribute_storage_list_t attr_values=item->attribute_storage_list( 1, tmp );

 	if ( ! attr_values.empty() ) {
		item->validate_combo(1, item, attr_values.begin(),attr_values.end(), tmp, ret ); 
	}
	item->check_for_empty_attributes(ret);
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
ItemBase_has_attributes( VALUE obj )
{
	item_storage *item;
	Data_Get_Struct(obj, item_storage, item );
 	set_value_t tmp;
 	attribute_storage_list_t attr_values = item->attribute_storage_list( 1, tmp );
	if ( attr_values.empty() ) {
		return Qfalse;
	} else {
		return Qtrue;
	}
}


static VALUE
ItemBase_get_attribute_order( VALUE obj, VALUE attr ){
	item_storage *item;
	Data_Get_Struct(obj, item_storage, item );

	int ret=1;
	for ( unsigned int pass=2; pass < item->attr_order->size(); ++pass ){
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
	hash_value_t hash = 0;

	VALUE (*m1)(...);
	VALUE (*m2)(long unsigned int);
	m2 = (VALUE (*)(long unsigned int))RB_METHOD(rb_each);
	m1 = (VALUE (*)(...))RB_METHOD(compute_hash);

	rb_iterate( m2, values, m1, (VALUE)&hash );
	std::pair<attribute_values_sku_t::const_iterator,attribute_values_sku_t::const_iterator> 
		skus = item->attribute_values_sku->equal_range( hash );
	VALUE ret=rb_ary_new();
	set_value_t retskus;
	for ( attribute_values_sku_t::const_iterator sku=skus.first; skus.second != sku; ++sku ){
		retskus.insert( sku->second );
	}
	for ( set_value_t::const_iterator sku=retskus.begin(); sku!=retskus.end(); ++sku ){
		rb_ary_push( ret, *sku );
	}
	return ret;
}

static VALUE
ItemBase_set_attribute_order( VALUE obj, VALUE attr, VALUE order )
{
	item_storage *item;
	Data_Get_Struct(obj, item_storage, item );

	size_t aid = FIX2INT( rb_funcall( attr, rb_method_db_pk,0 ) );
	size_t ord=FIX2INT( order );
	bool found=false;
	for ( attr_order_t::iterator it = item->attr_order->begin(); item->attr_order->end() != it; ++it ){
		for ( set_value_t::iterator oattr = it->begin(); it->end() != oattr; ++oattr ){
			if ( rb_funcall( attr, rb_method_eq,1,*oattr ) ){
				it->erase( oattr );
				found = true;
			}
		}
	}
	if ( found ){
		if ( ord >= item->attr_order->size() ) {
			item->attr_order->resize( ord+1 );
		}
		set_value_t *attributes = &(*(item->attr_order))[ord];
		attributes->insert( attr );
		item->set_attribute_order( aid,ord );
		return Qtrue;
	} else {
		return Qnil;
	}
}

extern "C"
void
Init_ItemBase(){
	cItemBase = rb_define_class("ItemBase", rb_cObject);
	rb_define_singleton_method(cItemBase, "new", RB_METHOD(ItemBase_new),-1);
	rb_define_method(cItemBase, "initialize", RB_METHOD(ItemBase_init), 1 );
	rb_define_method(cItemBase, "has_attributes?", RB_METHOD(ItemBase_has_attributes), 0 );
	rb_define_method(cItemBase, "sku_attributes", RB_METHOD(ItemBase_sku_attributes), 0 );
	rb_define_method(cItemBase, "num_passes", RB_METHOD(ItemBase_num_passes), 0 );
	rb_define_method(cItemBase, "refresh_skus", RB_METHOD(ItemBase_refresh_skus), 0 );
	rb_define_method(cItemBase, "skus_with_values", RB_METHOD(ItemBase_skus_with_values ), 1 );
	rb_define_method(cItemBase, "attributes_for_pass", RB_METHOD(ItemBase_attributes_for_pass), 2 );
	rb_define_method(cItemBase, "attribute_values_for_attribute", RB_METHOD(ItemBase_attribute_values_for_attribute), 2 );
	rb_define_method(cItemBase, "error_messages", RB_METHOD(ItemBase_error_messages), 0 );
	rb_define_method(cItemBase, "skus",RB_METHOD(ItemBase_skus), 0 );
	rb_define_method(cItemBase, "get_attribute_order", RB_METHOD(ItemBase_get_attribute_order), 1 );
	rb_define_method(cItemBase, "set_attribute_order", RB_METHOD(ItemBase_set_attribute_order), 2 );
}



VALUE
compute_hash(VALUE attr_val,hash_value_t *hash ){
	(*hash) += static_cast<hash_value_t>( pow ( (double)FIX2INT( rb_funcall( attr_val, rb_method_db_pk,0 ) ), (int)HASH_M ) );
	return Qnil;
}



