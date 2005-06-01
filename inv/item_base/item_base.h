/* -*- Mode: C++; tab-width: 8; indent-tabs-mode: t; c-basic-offset: 8 -*- */
/*
 * $Id$ 
 * Copyright (C) 2002 Nathan Stitt  
 * See file COPYING for use and distribution permission.
 */

#ifndef _ITEM_BASE_H_
#define _ITEM_BASE_H_


#include <ext/hash_map>
#include <set>

#ifdef __GNUC__
#if __GNUC__ < 3
#include <hash_map.h>
namespace gnu { using ::hash_map; }; // inherit globals
#else
#include <ext/hash_map>
#if __GNUC_MINOR__ == 0
namespace gnu = std;               // GCC 3.0
#else
namespace gnu = ::__gnu_cxx;       // GCC 3.1 and later
#endif
#endif
#else      // ...  there are other compilers, right?
namespace gnu = std;
#endif

#include <list>
#include <vector>
#include <ruby.h>
#include <postgresql/libpq-fe.h>

#define RB_METHOD(func) ((VALUE (*)(...))func)

typedef VALUE hash_value_t;

// a set that holds values.. duh :)
typedef std::set<VALUE>  set_value_t;

// map of pass number to attributes in that pass
typedef std::vector<set_value_t> attr_order_t;

// map of sku object to the attribute_value objects it has
typedef gnu::hash_map<VALUE,set_value_t> sku_attribute_values_t;

// map of attribute value objects to the attribute object they have
typedef gnu::hash_map<VALUE,VALUE> values_attribute_t;

// map of each attribute value combination to the skus that contain them
typedef gnu::hash_multimap<hash_value_t,VALUE> 	attribute_values_sku_t;

// map of attribute objects to the attribute value objects they have
typedef gnu::hash_map<VALUE,set_value_t> attribute_values_t;

extern void dump_skus( std::ostream &msg, set_value_t &skus );
extern void dump_values( std::ostream &msg, set_value_t &skus );
extern VALUE compute_hash(VALUE attr_val,hash_value_t *hash );



struct attribute_storage {
	attribute_storage( VALUE val ){
		attribute=val;
	}
	VALUE attribute;
	set_value_t values;
};

typedef std::list<attribute_storage> attribute_storage_list_t;

struct item_storage
{
	item_storage();
	~item_storage();

	set_value_t 			sku_attributes( VALUE sku );
	set_value_t 			sku_attributes( const sku_attribute_values_t::iterator &sku );
	VALUE           		sku_attribute_value_for_attribute( VALUE sku, VALUE attribute );
	attribute_storage_list_t 	attribute_storage_list( unsigned int pass, set_value_t selected_values );
	void 				sku_values_for_attributes(
								  sku_attribute_values_t::iterator &sku_it,
								  set_value_t &attributes,
								  attribute_storage_list_t &attr_values
								  );
	set_value_t* values_for_attribute( VALUE attr );

	void 	validate_combo( unsigned int pass,
				item_storage *item, 
				std::list< attribute_storage >::iterator attribute,
				std::list< attribute_storage >::iterator end,
				set_value_t our_values, VALUE rb_ary 
				);
	void check_for_empty_attributes( VALUE rb_ary );
	void 	read_skus();
	void    set_attribute_order( size_t aid, size_t order );
	// array holding our skus
	VALUE 				skus;
	PGconn *conn;
	// id of item
	int 	id;


	attr_order_t 	        *attr_order;

	attribute_values_t      *attribute_values;

	sku_attribute_values_t 	*sku_attribute_values;

	values_attribute_t      *values_attribute;

	attribute_values_sku_t  *attribute_values_sku;
};


#endif // __ITEM_BASE__
