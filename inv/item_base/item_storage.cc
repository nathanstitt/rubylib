/* -*- Mode: C++; tab-width: 8; indent-tabs-mode: t; c-basic-offset: 8 -*- */
/*
 * $Id$ 
 * Copyright (C) 2002 Nathan Stitt  
 * See file COPYING for use and distribution permission.
 */

#include "item_base.h"

#include "combo_gen.h"

#include <sstream>
#include <assert.h>

using namespace std;

static char sql[] = "select " \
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
"sku.isbn," \
"attribute.name,  attribute.type_id, " \
"attribute_value.attribute_id, attribute_value.value, attribute_value.present_order," \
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



extern ID rb_method_db_pk;
extern ID rb_method_eq;
extern ID rb_method_to_s;
extern ID rb_method_type;
extern ID rb_method_sort;


enum sql_order {
	sql_sid,
	sql_aid,
	sql_avid,
	sql_sku_webonly,
	sql_sku_code,
	sql_sku_descrip,
	sql_sku_um,
	sql_sku_price1,
	sql_sku_level1,
	sql_sku_price2,
	sql_sku_level2,
	sql_sku_price3,
	sql_sku_level3,
	sql_sku_price4,
	sql_sku_level4,
	sql_sku_price5,
	sql_sku_level5,
	sql_sku_price6,
	sql_sku_level6,
	sql_sku_isbn,
	sql_attr_name,
	sql_attr_type_id,
	sql_attr_val_attr_id,
	sql_attr_val_value,
	sql_attr_val_present_order,
	sql_attr_order_display_order
};

item_storage::item_storage() :
	skus( rb_ary_new() ),
	attr_order( new attr_order_t ),
	attribute_values ( new attribute_values_t ),
	sku_attribute_values ( new sku_attribute_values_t ),
	values_attribute ( new values_attribute_t ),
	attribute_values_sku ( new attribute_values_sku_t )
{ }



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

void
item_storage::sku_values_for_attributes( sku_attribute_values_t::iterator &sku_it, set_value_t &attributes, attribute_storage_list_t &attr_values ){

	set_value_t tmp_attributes;

	// look up the attributes that the sku holds
	set_value_t skus_attributes = sku_attributes( sku_it );

	// find the intersection of the attributes already found and the attributes held by the sku
	std::set_intersection( attributes.begin(), attributes.end(), skus_attributes.begin(),skus_attributes.end(),
			       std::insert_iterator<std::set<VALUE> >( tmp_attributes, tmp_attributes.begin() ) );

	// swap them for the next sku loop
	attributes = tmp_attributes;

	for ( set_value_t::iterator attr = attributes.begin(); attributes.end() != attr; ++attr ){
		set_value_t *avset=0;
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
		VALUE attr_val = sku_attribute_value_for_attribute( sku_it->first, *attr );
		if ( attr_val && ! avset->count( attr_val )  ) {
			avset->insert( attr_val );
		}
	}
}


void
item_storage::set_attribute_order( size_t aid, size_t order ){

	std::stringstream sql;
	if ( order > 1 ){
		sql << "insert into attribute_order (item,attribute_id,display_order) values ( " << id << "," << aid << "," << order << ")";
		PGresult *res = PQexec(conn, sql.str().c_str() );
		if ( PQresultStatus(res) != PGRES_COMMAND_OK ) {
			sql.str("");
			sql << "update attribute_order set display_order = " <<  order << " where item=" << id << " and attribute_id=" << aid;
			PGresult *res = PQexec(conn, sql.str().c_str() );
			if ( PQresultStatus(res) != PGRES_COMMAND_OK ) {
				sql << "\nFailed!";
				rb_raise(rb_eStandardError,sql.str().c_str() );
			}
		}
	} else {
		sql << "delete from attribute_order where item=" << id << " and attribute_id=" << aid;
		PGresult *res = PQexec(conn, sql.str().c_str() );
		if ( PQresultStatus(res) != PGRES_COMMAND_OK ) {
			sql << "\nFailed!";
			rb_raise(rb_eStandardError,sql.str().c_str() );
		}
	}
}


attribute_storage_list_t
item_storage::attribute_storage_list( unsigned int pass, set_value_t selected_values ){

	std::list< attribute_storage > list;


	if ( attr_order->size() >= pass ){
		// get all the attributes that are possible for this pass
		set_value_t attributes = (*(attr_order))[pass];

		// did we recieve any selected_values to narrow the attributes with?
		if ( selected_values.empty() ){
			for ( sku_attribute_values_t::iterator sku_it=sku_attribute_values->begin(); sku_attribute_values->end() != sku_it; ++sku_it ){
				sku_values_for_attributes( sku_it, attributes, list );
			}
		} else {

			// first we compute the hash of the selected values
			hash_value_t hash = 0;
			for ( set_value_t::iterator val=selected_values.begin(); selected_values.end() != val; ++val ){
				compute_hash( *val, &hash );
			}

			// now find all the skus that have the remaining attribute values 
			std::pair<attribute_values_sku_t::const_iterator,attribute_values_sku_t::const_iterator> skus =	attribute_values_sku->equal_range( hash );
	
			// now that we've found the skus, we need to narrow the attributes returned to only the one's held by the remaining skus
			for ( attribute_values_sku_t::const_iterator sku=skus.first; skus.second != sku; ++sku ){

				sku_attribute_values_t::iterator sku_it = sku_attribute_values->find( sku->second );

				assert ( sku_it != sku_attribute_values->end() );

				sku_values_for_attributes( sku_it, attributes,list );
			}
		}
	}
	return list;
}

void
item_storage::validate_combo( unsigned int pass, 
		item_storage *item,
		std::list< attribute_storage >::iterator attribute,
		std::list< attribute_storage >::iterator end,
		set_value_t our_values,
		VALUE rb_ary )
{

	bool is_end = false;
	std::list< attribute_storage >::iterator next_attribute = attribute;

	if ( ++next_attribute == end ){
		is_end = true;
	}

	for ( set_value_t::iterator attr_val = attribute->values.begin(); attr_val != attribute->values.end(); ++attr_val ){
		set_value_t values( our_values );
		values.insert( *attr_val );

		if ( is_end ){
			// first we compute the hash of the selected values
			hash_value_t hash = 0;
			for ( set_value_t::iterator val=values.begin(); values.end() != val; ++val ){
				compute_hash( *val, &hash );
			}
			set_value_t sku_count;

			// find how many skus have the attributes selected
			std::pair<attribute_values_sku_t::const_iterator,attribute_values_sku_t::const_iterator> skus =	item->attribute_values_sku->equal_range( hash );
			for ( attribute_values_sku_t::const_iterator sku=skus.first; skus.second != sku; ++sku ){
				sku_count.insert( sku->second );
			}

			size_t num_skus = sku_count.size();

			// do any skus match the selected_values?
			if ( ! num_skus ) {
				std::stringstream msg;
				msg << "Pass " << pass << ": No sku matches:\n";
				dump_values( msg, values );
				rb_ary_push( rb_ary, rb_str_new2( msg.str().c_str() ) );
			
			// do we have any passes remaining?
			} else if (  ( num_skus != 1 ) && ( ( pass+1 ) < item->attr_order->size() ) ) {

				// now find all the skus that have the remaining attribute values 
				if ( num_skus > 1 ){

					// get the list of remaining attributes that can be selected
					attribute_storage_list_t attr_values = item->attribute_storage_list( ( pass+1) , values );

 					if ( attr_values.empty() ) {
 						std::stringstream msg;
 						msg << "Pass " << pass << ": Did not find any attributes in common between remaining " << num_skus << " skus ( ";
						dump_skus( msg, sku_count );
						msg << " ) after selection of:\n";
 						dump_values( msg, values );
 						rb_ary_push( rb_ary, rb_str_new2( msg.str().c_str() ) );	
 					} else {
 						validate_combo( (pass+1), item, attr_values.begin(),attr_values.end(),values, rb_ary ); 
 					}

 				} else if ( num_skus < 1 ){
					std::stringstream msg;
					msg << "Pass " << pass << ": No skus match selection:\n";
					dump_values( msg, values );
					rb_ary_push( rb_ary, rb_str_new2( msg.str().c_str() ) );
				}

			// if we don't have any more passess but more than one sku remaining, that's also an error
			} else if  ( num_skus > 1 ){
				std::stringstream msg;
				msg << "Pass " << pass << ": No more passes, but " << num_skus << " skus ( ";
				dump_skus( msg, sku_count );
				msg << ") match attributes:\n";
				dump_values( msg, values );
				rb_ary_push( rb_ary, rb_str_new2( msg.str().c_str() ) );
			}
		} else {
			validate_combo(pass, item, next_attribute, end, values, rb_ary );
		}
	}
}

void
item_storage::check_for_empty_attributes( VALUE rb_ary ){
	for ( unsigned int pass=1; pass < this->attr_order->size(); ++pass ){
		set_value_t attributes = (*this->attr_order)[ pass ];
		bool more_than_one = false;
 		for ( set_value_t::const_iterator attr = attributes.begin(); attributes.end() != attr; ++attr ){
 			attribute_values_t::const_iterator attr_v_it = attribute_values->find( *attr );
 			if ( attr_v_it != attribute_values->end()  ){
 				if ( attr_v_it->second.size() > 1 ){
 					more_than_one = true;
 					break;
 				}
 			}
 		}
 		if ( ! more_than_one ){
 			std::stringstream msg;
 			msg << "All attributes on pass " << pass << " have only one selection.";
			rb_ary_push( rb_ary, rb_str_new2( msg.str().c_str() ) );
 		}
	}
}

set_value_t*
item_storage::values_for_attribute( VALUE attr ){
	set_value_t *ret = NULL;
	attribute_values_t::iterator attr_v_it =  attribute_values->find( attr );
	if ( attr_v_it != attribute_values->end()  ){
		ret = &(attr_v_it->second);
	}
	return ret;
}
void
item_storage::read_skus()
{

	VALUE 	money = rb_path2class("Money");
	VALUE 	sku = rb_path2class("NAS::INV::SKU");
	VALUE 	attr 	 = rb_path2class("NAS::INV::Attribute");
	VALUE 	attr_val = rb_path2class("NAS::INV::AttributeValue");

	ID 	new_method 	   = rb_intern("new");
	ID 	find_method 	   = rb_intern("find");
	ID 	set_attribute 	   = rb_intern("attribute=");
	ID 	push_attribute_val = rb_intern("push_attribute_value");

	VALUE 	db_pk	     = rb_str_new2("id");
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
	VALUE 	price4	     = rb_str_new2("price4");
	VALUE 	level4	     = rb_str_new2("level4");
	VALUE 	price5	     = rb_str_new2("price5");
	VALUE 	level5	     = rb_str_new2("level5");
	VALUE 	price6	     = rb_str_new2("price6");
	VALUE 	level6	     = rb_str_new2("level6");
	VALUE 	isbn 	     = rb_str_new2("isbn");
	VALUE 	name	     = rb_str_new2("name");
	VALUE 	type_id	     = rb_str_new2("type_id");
	VALUE 	attribute_id = rb_str_new2("attribute_id");
	VALUE 	value	     = rb_str_new2("value");
	VALUE   present_order= rb_str_new2("present_order");

	VALUE db = rb_eval_string("NAS::DB.instance.conn");
	Data_Get_Struct(db, PGconn, this->conn);

	int i,row;
	char dest[10];

	snprintf( dest,10,"%i",id );

	VALUE 	cur_attr;

	gnu::hash_map<int,VALUE> attributes;
	gnu::hash_map<int,VALUE> attribute_values;


	std::list<size_t> sku_values;
	VALUE hash = rb_hash_new();
	bool end = false;
 	for ( i=0; i<10; ++i ){
 		if ( ! end && dest[i] != '\0' ) {
 			sql[606+i] = dest[i];
		} else {
			end = true;
 			sql[606+i] = ' ';
		}
 	}

	end = false;
 	for ( i=0; i<10; ++i ){
 		if ( ! end && dest[i] != '\0' )
 			sql[852+i] = dest[i];
 		else {
			end = true;
 			sql[852+i] = ' ';
		}
 	}

 	PGresult *res = PQexec(conn, sql );
 	if ( PQresultStatus(res) != PGRES_TUPLES_OK ) {
		std::string msg ( sql );		msg += "\nFailed.  Erorr is: ";
		msg +=  PQerrorMessage( conn );
 		rb_raise( rb_eStandardError,msg.c_str() );
	}

 	VALUE cur_sku;
	set_value_t *cur_attr_set;
	set_value_t *sku_attr_vals=0;
 	char *sid="";

	for ( row=0; row<PQntuples(res); ++row ){

   		if ( PQgetvalue(res, row, sql_sku_webonly )[0] == 'f' ) {
			rb_hash_aset( hash,webonly,Qfalse );
 		} else {
			rb_hash_aset( hash,webonly,Qtrue );
  		}

 		rb_hash_aset( hash,code, rb_str_new2(PQgetvalue(res,row,sql_sku_code ) ) );

 		rb_hash_aset( hash,descrip,rb_str_new2(PQgetvalue(res,row,sql_sku_descrip ) ) );

 		rb_hash_aset( hash,um,rb_str_new2(PQgetvalue(res,row,sql_sku_um ) ) );

		rb_hash_aset( hash,price1, rb_funcall( money, new_method,1, rb_float_new( strtod( PQgetvalue(res,row,sql_sku_price1 ),NULL) ) ) );
		rb_hash_aset( hash,level1,INT2FIX( atoi( PQgetvalue(res,row,sql_sku_level1 ) ) ) );
		rb_hash_aset( hash,price2, rb_funcall( money, new_method,1, rb_float_new( strtod( PQgetvalue(res,row,sql_sku_price2 ),NULL) ) ) );
		rb_hash_aset( hash,level2,INT2FIX( atoi( PQgetvalue(res,row,sql_sku_level2 ) ) ) );
		rb_hash_aset( hash,price3, rb_funcall( money, new_method,1, rb_float_new( strtod( PQgetvalue(res,row,sql_sku_price3 ),NULL) ) ) );
		rb_hash_aset( hash,level3,INT2FIX( atoi( PQgetvalue(res,row,sql_sku_level3 ) ) ) );
		rb_hash_aset( hash,price4, rb_funcall( money, new_method,1, rb_float_new( strtod( PQgetvalue(res,row,sql_sku_price4 ),NULL) ) ) );
		rb_hash_aset( hash,level4,INT2FIX( atoi( PQgetvalue(res,row,sql_sku_level4 ) ) ) );
		rb_hash_aset( hash,price5, rb_funcall( money, new_method,1, rb_float_new( strtod( PQgetvalue(res,row,sql_sku_price5 ),NULL) ) ) );
		rb_hash_aset( hash,level5,INT2FIX( atoi( PQgetvalue(res,row,sql_sku_level5 ) ) ) );
		rb_hash_aset( hash,price6, rb_funcall( money, new_method,1, rb_float_new( strtod( PQgetvalue(res,row,sql_sku_price6 ),NULL) ) ) );
		rb_hash_aset( hash,level6,INT2FIX( atoi( PQgetvalue(res,row,sql_sku_level6 ) ) ) );

 		rb_hash_aset( hash,isbn,rb_str_new2(PQgetvalue(res,row,sql_sku_isbn ) ) );

		rb_hash_aset( hash,name,rb_str_new2(PQgetvalue(res,row,sql_attr_name ) ) );
		rb_hash_aset( hash,type_id,INT2FIX( atoi( PQgetvalue(res,row,sql_attr_type_id ) ) ) );
		rb_hash_aset( hash,attribute_id,INT2FIX( atoi( PQgetvalue(res,row,sql_attr_val_attr_id ) ) ) );
		rb_hash_aset( hash,value,rb_str_new2(PQgetvalue(res,row,sql_attr_val_value ) ) );

		// create sku if the sku id column has changed
  		if ( strncmp( PQgetvalue(res,row, sql_sid ), sid, 15 ) ) {
 			if ( ! sku_values.empty() ){
				std::vector<size_t> elements( sku_values.begin(), sku_values.end() );
				std::vector<size_t> results( sku_values.size() + 1, 0);

				for ( unsigned int num = 1; num < sku_values.size()+1; ++num ){
					combo_gen<size_t> CG(elements, num);
					while (CG.NextCombination(results)) {
						hash_value_t h = 0;
						for ( std::vector<size_t>::const_iterator val = results.begin(); results.end() != val; ++val ){
							compute_hash( *val, &h );
							this->attribute_values_sku->insert( attribute_values_sku_t::value_type( h,cur_sku ) );
						}
					}
					results.clear();
				}
 				sku_values.clear();
 			}

   			sid=PQgetvalue(res,row,sql_sid);
			rb_hash_aset( hash,db_pk, INT2FIX( atoi( sid ) ) );
  			cur_sku=rb_funcall( sku, new_method,1,hash );

			// create an entry in our sku_attribute_values hash
			std::pair<sku_attribute_values_t::iterator, bool> tmp1 = 
				this->sku_attribute_values->insert( sku_attribute_values_t::value_type( cur_sku,set_value_t() ) );
			sku_attr_vals = &(tmp1.first->second);

			rb_ary_push(this->skus,cur_sku);
    		}


		// if the attribute value field is not null then we need to add
		// the attribute value to the sku
		if (! PQgetisnull( res,row,sql_avid) ) {

			int avid =  atoi( PQgetvalue(res,row,sql_avid) );
			VALUE av;

			// we now find or create the attribute value that the id refers to.
			gnu::hash_map<int,VALUE>::iterator attr_v_it =  attribute_values.find( avid );

			if ( attribute_values.end() == attr_v_it ){

				// if this attribute_value has an order associated with it
				// add it to hash
				if ( ! PQgetisnull( res,row,sql_attr_val_present_order ) ) {
					rb_hash_aset( hash, present_order, INT2FIX( atoi( PQgetvalue(res,row,sql_attr_val_present_order ) ) ) );
				}

				rb_hash_aset( hash,db_pk, INT2FIX( avid ) );

				av = rb_funcall( attr_val, new_method,1,hash );	

				attribute_values.insert( gnu::hash_map<int,VALUE>::value_type( avid,av ) );
			} else {
				av = attr_v_it->second;
			}

			// convert attribute id to int
			int i_aid = atoi( PQgetvalue(res,row,sql_aid) );

			// we now find or create the attribute that the value refers to.
			gnu::hash_map<int,VALUE>::iterator attr_it =  attributes.find( i_aid );

			if ( attributes.end() == attr_it ){
				
				// set our hash id for the use of the new attribute
				rb_hash_aset( hash,db_pk, INT2FIX( i_aid ) );

				// and create it
				cur_attr=rb_funcall( attr, find_method,1,hash );

				// insert it into our hash so we don't recreate it later
				attributes.insert( gnu::hash_map<int,VALUE>::value_type( i_aid,cur_attr ) );

				// see if this attribute has an order associated with it
				// if it does not then we default to one
				unsigned int element=1;
				// yes it does so reset our element varible to the proper order
				if ( ! PQgetisnull( res,row, sql_attr_order_display_order ) ) {
					element = atoi( PQgetvalue(res,row,sql_attr_order_display_order ) );
				}
				// check and see if we need to enlarge our attr_order vector
				if ( this->attr_order->size() <= element ) {
					this->attr_order->resize( element+1 );
				}
				
				std::pair<attribute_values_t::iterator,bool> ret = this->attribute_values->insert( attribute_values_t::value_type( cur_attr, set_value_t() ) );
				cur_attr_set = &(ret.first->second);

				// and insert it into the vector
				(*(this->attr_order))[element].insert( cur_attr );
			} else {
				cur_attr = attr_it->second;
				cur_attr_set =  &(this->attribute_values->find( cur_attr )->second);
				
			}
			// insert the mapping between the attribute value and the attribute
			this->values_attribute->insert( values_attribute_t::value_type( av,cur_attr ) );

			sku_values.push_back( av );
			cur_attr_set->insert( av );
			sku_attr_vals->insert( av );

			rb_funcall( av, set_attribute,1,cur_attr );
			rb_funcall( cur_sku, push_attribute_val,1,av );
   		}

	}
	PQclear(res);
	if ( ! sku_values.empty() ){
		std::vector<size_t> elements( sku_values.begin(), sku_values.end() );
		std::vector<size_t> results( sku_values.size() + 1, 0);
		for ( unsigned int num = 1; num < sku_values.size()+1; ++num ){
			combo_gen<size_t> CG(elements, num);
			while (CG.NextCombination(results)) {
				hash_value_t h = 0;
				for ( std::vector<size_t>::const_iterator val = results.begin(); results.end() != val; ++val ){
					compute_hash( *val, &h );
					this->attribute_values_sku->insert( attribute_values_sku_t::value_type( h, cur_sku ) );
				}
			}
			results.clear();
		}
	}

}
