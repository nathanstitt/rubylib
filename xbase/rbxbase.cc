/* -*- Mode: C++; tab-width: 8; indent-tabs-mode: t; c-basic-offset: 8 -*- */
/*
 * $Id$ 
 * Copyright (C) 2002 Nathan Stitt  
 * See file COPYING for use and distribution permission.
 */

#include "ccxbase.h"
#include <ruby.h>
#include <xbase/xbase.h>
#include <iostream>
#include <sstream>

static VALUE rb_cXBase;

#define RB_METHOD(func) ((VALUE (*)(...))func)

static VALUE
XBase_init( VALUE self, VALUE rbfile ){
	return self;
}

typedef DBF& dbf_t;

inline dbf_t
get_dbf( VALUE dbf ){
	DBF *d;
	Data_Get_Struct(dbf, DBF, d );
	return  *d;
}

static void delete_xbase(DBF *ptr){ delete ptr; }
static void mark_xbase(DBF *storage ) { }


static VALUE
XBase_new( VALUE self, VALUE rbfile ) {
	if ( TYPE(rbfile) != T_STRING ){
		rb_raise(rb_eTypeError, "need String containing file name" );
	}
	DBF &d = *(new DBF( RSTRING(rbfile)->ptr ));

	if ( XB_NO_ERROR != d.err ){
		rb_raise( rb_eRuntimeError, "XBase error %i ( %s)", d.err, DBF::error_msg( d.err ) );
	}

	VALUE obj = Data_Wrap_Struct(rb_cXBase, mark_xbase, delete_xbase, &d );
	VALUE argv[1];
	argv[0]=obj;
	rb_obj_call_init( obj,1, argv );
	return obj;
}


static VALUE
XBase_update( VALUE self, VALUE i, VALUE val ) {
	int index = NUM2INT( i );
	dbf_t dbf = get_dbf( self );
	int res;
	switch (TYPE(val)) {
	case T_FIXNUM:
		if  ( 'N' == dbf->xbDbf::GetFieldType( index ) )
			res = dbf->PutLongField (index, FIX2INT( val ) );
		else
			rb_raise( rb_eTypeError, "column %i has type of %c - Fixnum cannot be stored there",index, dbf->xbDbf::GetFieldType( index ) );
		break;
	case T_FLOAT:
		if  ( 'D' == dbf->xbDbf::GetFieldType( index ) )
			res = dbf->PutLongField (index, NUM2LONG( val ) );
		else
			rb_raise( rb_eTypeError, "column %i has type of %c - Float cannot be stored there",index, dbf->xbDbf::GetFieldType( index ) );
		break;
	case T_STRING:
		if  ( 'C' == dbf->xbDbf::GetFieldType( index ) )
			res = dbf->PutField (index, STR2CSTR( val ) );
		else
			rb_raise( rb_eTypeError, "column %i has type of %c - String cannot be stored there",index, dbf->xbDbf::GetFieldType( index ) );
		break;
	default:
		/* raise exception */
		rb_raise(rb_eTypeError, "invalid type");
		break;
	}
	if  ( XB_NO_ERROR == res ){
		res = dbf->PutRecord();
	}
	if  ( XB_NO_ERROR != res ){
		rb_raise( rb_eRuntimeError, "error %i ( %s ) encountered while storing value in column %i",res,DBF::error_msg( res ),index );
	}
	return val;
}


static VALUE
XBase_each_row( VALUE self ) {
      if (rb_block_given_p() == Qfalse ) {
	      rb_raise(rb_eTypeError, "each_row requires a block");
      }
      VALUE num;
      dbf_t dbf = get_dbf( self );
      int rowlen =  dbf->FieldCount();
      xbShort rc = dbf.d->GetFirstRecord();
      while( rc == XB_NO_ERROR ) {
	      VALUE row = rb_ary_new2( rowlen );
	      for ( xbShort i = 0; i < rowlen; ++i ){
		      const char *fld = dbf->GetField( i );
		      std::stringstream d;
		      switch ( dbf->xbDbf::GetFieldType( i )  ){
		      case 'C':
			      rb_ary_push( row, rb_str_new2( fld ) );
			      break;
		      case 'N':
			      switch ( dbf->GetFieldDecimal ( i ) ) {
			      case 1:
				      num=rb_float_new( round ( dbf->GetFloatField( i ) * 10 ) / 10 );
				      break;
			      case 2:
				      num=rb_float_new( round ( dbf->GetFloatField( i ) * 100 ) / 100 );
				      break;
			      case 3:
				      num=rb_float_new( round ( dbf->GetFloatField( i ) * 1000 ) / 1000 );
				      break;
			      default:
				      num=INT2NUM( dbf->GetLongField( i ) );
			      }
			      rb_ary_push( row, num );
			      break;
		      case 'L':
			      if ( fld[0] == 'T' ){
				      rb_ary_push( row,  Qtrue );
			      } else {
				       rb_ary_push( row,  Qfalse );
			      }
			      break;
		      case 'D':
			      d << "Time.local('" << fld[6] << fld[7] << "','" <<  fld[3] << fld[4] << "','" << fld[0] << fld[1] << "')";
			      rb_ary_push( row, rb_eval_string( d.str().c_str() ) );
			      break;
		      default:
			      rb_raise(rb_eTypeError, "column %i has unknown type %c - value is: ",i, dbf->xbDbf::GetFieldType( i ),  dbf->GetField( i ) );
		      }
	      }
	      rb_yield( row );
	      rc=dbf->GetNextRecord();
      }
      return self;
}

static VALUE
XBase_seek( VALUE self, VALUE pos ) {
	int index = NUM2INT( pos );
	int res = get_dbf( self )->GetRecord( index );
	if  ( XB_NO_ERROR != res ){
		rb_raise( rb_eRuntimeError, "error %i ( %s ) encountered while seeking to record %i",res,DBF::error_msg( res ),index );
	}
	return Qtrue;
}

static VALUE
XBase_size( VALUE self ) {
	return  INT2NUM( get_dbf( self )->NoOfRecords() );
}


static VALUE
XBase_each_field( VALUE self ) {
	if (rb_block_given_p() == Qfalse ) {
		rb_raise(rb_eTypeError, "each_row requires a block");
	}
	dbf_t dbf = get_dbf( self );
	for ( int i=0; i < dbf->FieldCount(); i++ ){
		VALUE type;
		switch ( dbf->xbDbf::GetFieldType( i )  ){
		case 'C':
			type=rb_str_new2("text");
			break;
		case 'N':
			if ( dbf->GetFieldDecimal ( i ) ){
				type=rb_str_new2("numeric");
			} else {
				type=rb_str_new2("integer");
			}
			break;
		case 'L':
			type=rb_str_new2("boolean");
			break;
		case 'D':
			type=rb_str_new2("date");
			break;
		default:
			rb_raise(rb_eTypeError, "column %i has unknown type %c - value is: ",i, dbf->xbDbf::GetFieldType( i ),  dbf->GetField( i ) );
		}
		rb_yield( rb_ary_new3(2, type,rb_str_new2( dbf->GetFieldName(i) ) ) );
	}

	return Qtrue;
}



extern "C"
void
Init_XBase(){
	rb_cXBase = rb_define_class("XBase", rb_cObject );
	rb_define_singleton_method(rb_cXBase, "new", RB_METHOD(XBase_new), 1);
	rb_define_method(rb_cXBase, "initialize", RB_METHOD(XBase_init), 1);
	rb_define_method(rb_cXBase, "each_row",  RB_METHOD(XBase_each_row), 0);
	rb_define_method(rb_cXBase, "[]=",  RB_METHOD(XBase_update), 2);
	rb_define_method(rb_cXBase, "each_field",  RB_METHOD(XBase_each_field), 0);
	rb_define_method(rb_cXBase, "record=",  RB_METHOD(XBase_seek), 1);
	rb_define_method(rb_cXBase, "size",  RB_METHOD(XBase_size), 0);
}

