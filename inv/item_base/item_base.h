/* -*- Mode: C++; tab-width: 8; indent-tabs-mode: t; c-basic-offset: 8 -*- */
/*
 * $Id$ 
 * Copyright (C) 2002 Nathan Stitt  
 * See file COPYING for use and distribution permission.
 */
 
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


#include <vector>

char sql[] = "select " \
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
"attribute_value.attribute_id, attribute_value.value, " \
"attribute_order.display_order as order " \
"from "  \
"attribute_order right join ( " \
"attribute right join ( " \
"attribute_value right join ( " \
"sku_attribute_value right join ( " \
"sku join sku_items on ( " \
"sku.id=sku_items.sku and sku_items.item =            ) ) " \
"on " \
"( sku_attribute_value.sku = sku.id ) ) " \
"on " \
"( attribute_value.id=sku_attribute_value.attribute_value ) ) " \
"on " \
"( attribute.id=attribute_value.attribute_id ) ) " \
"on " \
"( attribute_order.attribute_id=attribute.id and attribute_order.item =            ) "\
"order by sku.code,attribute.id" ;

#define RB_METHOD(func) ((VALUE (*)(...))func)

// a set that holds values.. duh :)
typedef std::set<VALUE>  set_value_t;

// map of pass number to attributes in that pass
typedef std::vector<set_value_t> attr_order_t;

// map of sku object to the attribute_value objects it has
typedef gnu::hash_map<VALUE,set_value_t> sku_attribute_values_t;

// map of attribute value objects to the attribute object they have
typedef gnu::hash_map<VALUE,VALUE> values_attribute_t;

// map of each attribute value combination to the skus that contain them
typedef gnu::hash_multimap<size_t,VALUE> 	attribute_values_sku_t;

// map of attribute objects to the attribute value object they have
typedef gnu::hash_map<VALUE,set_value_t> attribute_values_t;

struct item_storage
{
	item_storage();
	~item_storage();
	
	set_value_t 	sku_attributes( VALUE sku );
	set_value_t 	sku_attributes( const sku_attribute_values_t::iterator &sku );
	VALUE           sku_attribute_value_for_attribute( VALUE sku, VALUE attribute );

	// array holding our skus
	VALUE 	skus;

	// id of item
	int 	id;

	attr_order_t 	        *attr_order;

	attribute_values_t      *attribute_values;

	sku_attribute_values_t 	*sku_attribute_values;

	values_attribute_t      *values_attribute;

	attribute_values_sku_t  *attribute_values_sku;
};

struct attribute_storage {
	attribute_storage( VALUE val ){
		attribute=val;
	}
	VALUE attribute;
	set_value_t values;
};

void read_skus( item_storage *item );

// char sql[800] = "select " \
// "sku.id as sid, " \
// "attribute.id as aid, " \
// "attribute_value.id as avid, " \
// "sku.webonly, " \
// "sku.code, " \
// "sku.descrip, " \
// "sku.um, " \
// "sku.price1, sku.level1," \
// "sku.price2, sku.level2," \
// "sku.price3, sku.level3," \
// "sku.price4, sku.level4," \
// "sku.price5, sku.level5," \
// "sku.price6, sku.level6," \
// "attribute.name,  attribute.type_id, " \
// "attribute_value.attribute_id, attribute_value.value " \
// "from "  \
// "attribute right join (attribute_value " \
// "  right join (sku_attribute_value " \
// "  right join (sku " \
// "  join sku_items on ( " \
// "sku.id=sku_items.sku and sku_items.item =            ) ) " \
// "on " \
// "( sku_attribute_value.sku = sku.id ) ) " \
// "on " \
// "( attribute_value.id=sku_attribute_value.attribute_value ) ) " \
// "on " \
// "( attribute.id=attribute_value.attribute_id ) order by sku.code,attribute.id" ;
