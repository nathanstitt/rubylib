/* -*- Mode: C++; tab-width: 8; indent-tabs-mode: t; c-basic-offset: 8 -*- */
/*
 * $Id$ 
 * Copyright (C) 2002 Nathan Stitt  
 * See file COPYING for use and distribution permission.
 */

#include <ruby.h>
#include <math.h>
#include <stdlib.h>
#include "money.h"
#include <sstream>

#define RB_METHOD(func) ((VALUE (*)(...))func)

static VALUE rb_cMoney;

typedef long int Dollars_t;
typedef int Cents_t;




static VALUE
Money_init( int argc, VALUE *argv, VALUE self ){
	Money *money;
	VALUE r_val;
 	Data_Get_Struct(self, Money, money );
	
	rb_scan_args(argc, argv, "01", &r_val);

	if (argc == 0){
		money->value=0;
	} else if ( rb_obj_is_kind_of(r_val, rb_cMoney ) ) {
		Money *m;
 		Data_Get_Struct(r_val, Money, m );
		money->value = m->value;
	} else {
		switch (TYPE(r_val)) {
		case T_FIXNUM:
			*money=FIX2INT(r_val);
			break;
		case T_FLOAT:
			*money=RFLOAT(r_val)->value;
			break;
		case T_STRING:
			*money=atof( RSTRING(r_val)->ptr );
			break;
		default:
			/* raise exception */
			rb_raise(rb_eTypeError, "invalid type");
			break;
		}
	}
	return self;
}



static void delete_money(Money *ptr){ delete ptr; }
static void mark_money(Money *storage ) { }


static VALUE
Money_new( int argc, VALUE *argv, VALUE self ) {
	Money *money=new Money(0);
	VALUE obj = Data_Wrap_Struct(rb_cMoney, mark_money, delete_money, money );
	rb_obj_call_init( obj,argc,argv);
	return obj;
}


static VALUE
Money_to_s( VALUE self ) {
	std::stringstream str;
	Money *money;
	Data_Get_Struct(self, Money, money );
	money->to_s( str );
	return rb_str_new2(str.str().c_str());
}

static VALUE
Money_pretty_s( VALUE self ) {
	std::stringstream str;
	Money *money;
	Data_Get_Struct(self, Money, money );
	str << *money;
	return rb_str_new2(str.str().c_str());
}



static VALUE
Money_to_f( VALUE self ) {
	Money *money;
	Data_Get_Struct(self, Money, money );
 	return rb_float_new( money->value / money->scale );
}



static VALUE
Money_ratio( VALUE self, VALUE value ){
	Money *our,*other;
	if ( ! rb_obj_is_kind_of(value, rb_cMoney ) ){
		rb_raise(rb_eTypeError, "Only Money can be compared.");
	}
	Data_Get_Struct(self, Money, our );
	Data_Get_Struct(value, Money,other ); 
	double dif = 0;
 dif = round( ( *our / *other ) * 100 ) / 100;


	return rb_float_new( dif );

}



static VALUE
Money_plus( VALUE self, VALUE value ){
	Money *our,*other,*res;
	if ( ! rb_obj_is_kind_of(value, rb_cMoney ) ){
		rb_raise(rb_eTypeError, "Only Money may be added to Money.");
	}
	res = new Money(0);
	VALUE new_obj = Data_Wrap_Struct(rb_cMoney, mark_money, delete_money, res );
	Data_Get_Struct(self, Money, our );
	Data_Get_Struct(value, Money,other ); 
	*res = our->operator+( *other );
	return new_obj;
}


static VALUE
Money_minus( VALUE self, VALUE value ) {
	Money *our,*other,*res;
	if ( ! rb_obj_is_kind_of(value, rb_cMoney ) ){
		rb_raise(rb_eTypeError, "Only Money may be subracted from Money.");
	}
	res = new Money(0);
	VALUE new_obj = Data_Wrap_Struct(rb_cMoney, mark_money, delete_money, res );
	Data_Get_Struct(self, Money, our );
	Data_Get_Struct(value, Money,other ); 
	*res = our->operator-( *other );
	return new_obj;
}



static VALUE
Money_mult( VALUE self, VALUE value ) {
	Money *our,*res;
	double amount;
	res = new Money(0);
	VALUE new_obj = Data_Wrap_Struct(rb_cMoney, mark_money, delete_money, res );
	Data_Get_Struct(self, Money, our );

	switch (TYPE(value)) {
	case T_FIXNUM:
		amount = FIX2LONG(value);
		break;
	case T_FLOAT:
		amount = RFLOAT(value)->value;
		break;
	default:
		rb_raise(rb_eTypeError, "not valid multiplication type");
	}
	*res = our->operator*( amount );
	return new_obj;
}


static VALUE
Money_div( VALUE self, VALUE value ) {
	Money *our,*res;
	double amount;
	res = new Money(0);
	VALUE new_obj = Data_Wrap_Struct(rb_cMoney, mark_money, delete_money, res );
	Data_Get_Struct(self, Money, our );

	switch (TYPE(value)) {
	case T_FIXNUM:
		amount = FIX2LONG(value);
		break;
	case T_FLOAT:
		amount = RFLOAT(value)->value;
		break;
	default:
		rb_raise(rb_eTypeError, "not valid divisor type");
	}
	*res = our->operator/( amount );
	return new_obj;
}

static VALUE
Money_disc( VALUE self, VALUE value ) {
	Money *our;
	unsigned int amount = NUM2UINT(value);
	Data_Get_Struct(self, Money, our );
	if ( amount > 99 ){
		rb_raise(rb_eRangeError, "cowardly refusing to apply a discount >= 100 percent");
	}
	float divisor = ((float)(100-amount))/100;
	Money &m = *our;
	m*=divisor;
	return self;
}


static VALUE
Money_disc_ret( VALUE self, VALUE value ) {
	Money *res,*our;
	Data_Get_Struct(self, Money, our );
	res = new Money(*our);
	VALUE new_obj = Data_Wrap_Struct(rb_cMoney, mark_money, delete_money, res );
	return Money_disc( new_obj, value );
}


static VALUE
Money_zero( VALUE self, VALUE value ) {
	Money *our;
	Data_Get_Struct(self, Money, our );
	if ( our->value == 0 ){
		return Qtrue;
	} else {
		return Qfalse;
	}
}


static VALUE
Money_cmp( VALUE self, VALUE value ) {
	if ( ! rb_obj_is_kind_of(value, rb_cMoney ) ){
		return Qfalse;
	}
	Money *our,*other;
	Data_Get_Struct(self, Money, our );
	Data_Get_Struct(value, Money, other );

	if ( *our == *other )
		return INT2FIX(0);
	if ( *our > *other ) 
		return INT2FIX(1);
	if ( *our < *other ) 
		return INT2FIX(-1);
	return Qfalse;
}



static VALUE
Money_eql( VALUE self, VALUE value ) {
	if ( ! rb_obj_is_kind_of(value, rb_cMoney ) ){
		return Qfalse;
	}

	Money *our,*other;
	Data_Get_Struct(self, Money, our );
	Data_Get_Struct(value, Money, other );

	if (TYPE(self) != TYPE(value)){
		return Qfalse;
	}
	if ( *our == *other )
		return Qtrue;
	else
		return Qfalse;
}


static VALUE
Money_lt( VALUE self, VALUE value ) {
	bool result;
	Money *our,*other;
	Data_Get_Struct(self, Money, our );
	if  ( TYPE( value ) == T_FIXNUM )
		result =  *our < (double)FIX2LONG(value);
	else if ( TYPE( value ) == T_BIGNUM )
		result = *our < rb_big2dbl(value);
	else if ( TYPE( value ) == T_FLOAT )
		result = *our < RFLOAT(value)->value;
	else if  ( rb_obj_is_kind_of(value, rb_cMoney ) ) {
		Data_Get_Struct(value, Money, other );
		result = *our < *other;
	} else 
		rb_raise(rb_eTypeError, "incorrect type for comparison");
	
	if ( result )
		return Qtrue;
	else
		return Qfalse;
}


static VALUE
Money_lte( VALUE self, VALUE value ) {
	bool result;
	Money *our,*other;
	Data_Get_Struct(self, Money, our );
	if  ( TYPE( value ) == T_FIXNUM )
		result =  *our <= (double)FIX2LONG(value);
	else if ( TYPE( value ) == T_BIGNUM )
		result = *our <= rb_big2dbl(value);
	else if ( TYPE( value ) == T_FLOAT )
		result = *our <= RFLOAT(value)->value;
	else if  ( rb_obj_is_kind_of(value, rb_cMoney ) ) {
		Data_Get_Struct(value, Money, other );
		result = *our <= *other;
	} else 
		rb_raise(rb_eTypeError, "incorrect type for comparison");
	
	if ( result )
		return Qtrue;
	else
		return Qfalse;
}

static VALUE
Money_gt( VALUE self, VALUE value ) {
	bool result;
	Money *our,*other;
	Data_Get_Struct(self, Money, our );
	if  ( TYPE( value ) == T_FIXNUM )
		result =  *our > (double)FIX2LONG(value);
	else if ( TYPE( value ) == T_BIGNUM )
		result = *our > rb_big2dbl(value);
	else if ( TYPE( value ) == T_FLOAT )
		result = *our > RFLOAT(value)->value;
	else if  ( rb_obj_is_kind_of(value, rb_cMoney ) ) {
		Data_Get_Struct(value, Money, other );
		result = *our > *other;
	} else 
		rb_raise(rb_eTypeError, "incorrect type for comparison");
	
	if ( result )
		return Qtrue;
	else
		return Qfalse;
}

static VALUE
Money_gte( VALUE self, VALUE value ){
	bool result;
	Money *our,*other;
	Data_Get_Struct(self, Money, our );
	if  ( TYPE( value ) == T_FIXNUM )
		result =  *our >= (double)FIX2LONG(value);
	else if ( TYPE( value ) == T_BIGNUM )
		result = *our >= rb_big2dbl(value);
	else if ( TYPE( value ) == T_FLOAT )
		result = *our >= RFLOAT(value)->value;
	else if  ( rb_obj_is_kind_of(value, rb_cMoney ) ) {
		Data_Get_Struct(value, Money, other );
		result = *our >= *other;
	} else 
		rb_raise(rb_eTypeError, "incorrect type for comparison");
	
	if ( result )
		return Qtrue;
	else
		return Qfalse;
}



extern "C"
void
Init_Money(){
	rb_cMoney = rb_define_class("Money", rb_cObject );

	rb_define_singleton_method(rb_cMoney, "new", RB_METHOD(Money_new), -1);
	rb_define_method(rb_cMoney, "initialize", RB_METHOD(Money_init), -1);

	rb_define_method(rb_cMoney, "pretty_s", RB_METHOD(Money_pretty_s), 0);
	rb_define_method(rb_cMoney, "to_s", RB_METHOD(Money_to_s), 0);
	rb_define_method(rb_cMoney, "to_f", RB_METHOD(Money_to_f), 0);

	rb_define_method(rb_cMoney, "<=>",  RB_METHOD(Money_cmp), 1);
	rb_define_method(rb_cMoney, "eql?", RB_METHOD(Money_eql), 1);
	rb_define_method(rb_cMoney, "==",   RB_METHOD(Money_eql), 1);

	rb_define_method(rb_cMoney, ">",  RB_METHOD(Money_gt), 1);
	rb_define_method(rb_cMoney, ">=", RB_METHOD(Money_gte), 1);
	rb_define_method(rb_cMoney, "<",  RB_METHOD(Money_lt), 1);
	rb_define_method(rb_cMoney, "<=", RB_METHOD(Money_lte), 1);

	rb_define_method(rb_cMoney, "ratio", RB_METHOD(Money_ratio), 1);

	rb_define_method(rb_cMoney, "+", RB_METHOD(Money_plus), 1);
	rb_define_method(rb_cMoney, "-", RB_METHOD(Money_minus), 1);
	rb_define_method(rb_cMoney, "*", RB_METHOD(Money_mult), 1);
	rb_define_method(rb_cMoney, "/", RB_METHOD(Money_div), 1);
	rb_define_method(rb_cMoney, "discount!", RB_METHOD(Money_disc), 1);
	rb_define_method(rb_cMoney, "discount", RB_METHOD(Money_disc_ret), 1);
	rb_define_method(rb_cMoney, "zero?", RB_METHOD(Money_zero), 0);
}





