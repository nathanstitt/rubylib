/* -*- Mode: C++; tab-width: 8; indent-tabs-mode: t; c-basic-offset: 8 -*- */
/*
 * $Id$ 
 * Copyright (C) 2002 Nathan Stitt  
 * See file COPYING for use and distribution permission.
 */

#include <ruby.h>
#include <math.h>
#include <stdlib.h>


static VALUE rb_cMoney;

typedef long int Dollars_t;
typedef int Cents_t;

typedef struct _money_struct {
	Dollars_t dollars;
	Cents_t cents;
} Money;



inline void
make_cents_positive( Money *m ){
	if ( m->cents < 0 ){
		m->cents = m->cents * -1;
	}

}



static VALUE
Money_init( self, argc,argv ){
	return self;
}


// static VALUE
// create_money_obj( dollars, cents )
// 	Dollars_t dollars;
// Cents_t cents;
// {

// 	Money *money;
// 	VALUE r_val;
// 	VALUE self = Data_Make_Struct(rb_cMoney, Money, 0, free, money );

// 	rb_obj_call_init(self, 1, argv);

// }



static VALUE
Money_new( argc, argv, x)
	int argc;
VALUE *argv;
VALUE x;
{
	Money *money;
	VALUE r_val;
	VALUE self = Data_Make_Struct(rb_cMoney, Money, 0, free, money );
	
	double f, i; 
	rb_scan_args(argc, argv, "01", &r_val);

	if (argc == 0){
		money->dollars=0;
		money->cents=0;
	} else if ( rb_obj_is_kind_of(r_val, rb_cMoney ) ) {
		Money *m;
		Data_Get_Struct(r_val, Money, m );
		money->dollars=m->dollars;
		money->cents=m->cents;
	} else {
		switch (TYPE(r_val)) {
		case T_FIXNUM:
			money->dollars=FIX2INT(r_val);
			money->cents=0;
			break;
		case T_FLOAT:
			f = modf( RFLOAT(r_val)->value, &i);
			money->dollars = i;
			money->cents   = rint(f*100);
			break;
		case T_STRING:
			f = modf( atof( RSTRING(r_val)->ptr ) , &i);
			money->dollars = i;
			money->cents   = rint(f*100);
			break;
		default:
			/* raise exception */
			rb_raise(rb_eTypeError, "invalid type");
			break;
		}
	}

	rb_obj_call_init(self, argc, argv);

	return self;
}


static VALUE
Money_to_s( self )
	VALUE self;
{
	char buf[32];
	Money *money;
	Data_Get_Struct(self, Money, money );
	snprintf(buf,32,"%li.%02i",money->dollars,money->cents);
	return rb_str_new2(buf);
}

static VALUE
Money_plus( self, value )
VALUE self;
VALUE value;
{
	Money *our,*other,*res;
	if ( ! rb_obj_is_kind_of(value, rb_cMoney ) ){
		rb_raise(rb_eTypeError, "Only Money may be added to Money.");
	}
	VALUE new_obj = Data_Make_Struct(rb_cMoney, Money, 0, free, res );
	Data_Get_Struct(self, Money, our );
	Data_Get_Struct(value, Money,other ); 

	res->cents = our->cents + other->cents;

	res->dollars = our->dollars + other->dollars;

	//	printf("%i.%i\n",res->dollars,res->cents);

	//	make_cents_positive( res );
	if(res->dollars<0 && res->cents>0)
	  {res->dollars += 1; res->cents -= 100;}
	if(res->dollars>0 && res->cents<0)
	  {res->dollars -= 1; res->cents += 100;}
	if(res->cents >= 100)
	  {res->dollars += 1; res->cents -= 100;}
	if(res->cents <= -100)
	  {res->dollars -= 1; res->cents += 100;}

	//printf("%i.%i + %i.%i = %i.%i\n",our->dollars,our->cents,other->dollars,other->cents,res->dollars,res->cents);

	return new_obj;
}

static VALUE
Money_minus( self, value )
VALUE self;
VALUE value;
{
	Money *our,*other,*res;
	if ( ! rb_obj_is_kind_of(value, rb_cMoney ) ){
		rb_raise(rb_eTypeError, "Only Money may be subtracted from Money.");
	}
	VALUE new_obj = Data_Make_Struct(rb_cMoney, Money, 0, free, res );
	Data_Get_Struct(self, Money, our );
 	Data_Get_Struct(value, Money,other );


	res->dollars = our->dollars - other->dollars;
	res->cents = our->cents - other->cents;
	if(res->dollars>0 && res->cents<0){
		res->dollars -= 1;
		res->cents += 100;
	}
	if(res->dollars<0 && res->cents>0) {
		res->dollars += 1;
		res->cents -= 100;
	}

	if(res->cents >= 100){
		res->dollars += 1; res->cents -= 100;
	}

	if(res->cents <= -100){
		res->dollars -= 1; res->cents += 100;
	}
	make_cents_positive( res );
	return new_obj;
}



static VALUE
Money_mult( self, value )
VALUE self;
VALUE value;
{
	Money *our,*res;
	VALUE new_obj = Data_Make_Struct(rb_cMoney, Money, 0, free, res );
	double amount,f,i;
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
	f = modf( ( our->dollars+((float)our->cents/100)) * amount, &i);
	res->dollars = i;
	res->cents   = rint(f*100);
	make_cents_positive( res );
	return new_obj;
}


static VALUE
Money_div( self, value )
VALUE self;
VALUE value;
{
	Money *our,*res;
	VALUE new_obj = Data_Make_Struct(rb_cMoney, Money, 0, free, res );

	Data_Get_Struct(self, Money, our );
	double f,i,amount;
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

	f = modf( (our->dollars+((float)our->cents/100))/amount , &i);
	res->dollars = i;
	res->cents = rint(f*100);

	make_cents_positive( res );

	while ( res->cents > 99 ){
		res->dollars+=1;
		res->cents-=100;
	}

	return new_obj;
}

static VALUE
Money_disc( self, value )
VALUE self;
VALUE value;
{
	if ( TYPE(value) != T_FIXNUM ){
		rb_raise(rb_eTypeError, "Only fixnum percentage discounts are supported");
	}
	Money *our;
	long int amount;
	double f,i;
	amount = FIX2LONG(value);

	Data_Get_Struct(self, Money, our );

	if ( amount > 99 ){
		rb_raise(rb_eRangeError, "cowardly refusing to apply a discount >= 100 percent");
	}

	float divisor = (double)(100-amount)/100;
	f = modf( (our->dollars+((float)our->cents/100))*divisor, &i);
	our->dollars = i;
	our->cents = rint(f*100);
	make_cents_positive( our );
	while ( our->cents > 99 ){
		our->dollars+=1;
		our->cents-=100;
	}

	return self;
}


static VALUE
Money_disc_ret( self, value )
VALUE self;
VALUE value;
{
	Money *res,*our;
	VALUE new_obj = Data_Make_Struct(rb_cMoney, Money, 0, free, res );
	Data_Get_Struct(self, Money, our );
	res->cents = our->cents;
	res->dollars= our->dollars;
	return Money_disc( new_obj, value );
}


static VALUE
Money_zero( self, value )
VALUE self;
VALUE value;
{



	Money *our;
	Data_Get_Struct(self, Money, our );

	if ( 0 == our->dollars && 0 == our->cents ){
		return Qtrue;
	} else {
		return Qfalse;
	}
}


static VALUE
Money_cmp( self, value )
VALUE self;
VALUE value;
{
	if ( ! rb_obj_is_kind_of(value, rb_cMoney ) ){
		return Qfalse;
	}

	Money *our,*other;
	Data_Get_Struct(self, Money, our );
	Data_Get_Struct(value, Money, other );

	if ( our->dollars == other->dollars && our->cents == other->cents )
		return INT2FIX(0);
	if ( (our->dollars > other->dollars ) || ( our->dollars == other->dollars && our->cents > other->cents ) ) 
		return INT2FIX(1);
	if ( (our->dollars < other->dollars ) || ( our->dollars == other->dollars && our->cents < other->cents ) ) 
		return INT2FIX(-1);
	return Qfalse;
}



static VALUE
Money_eql( self, value )
VALUE self;
VALUE value;
{
	Money *our,*other;
	Data_Get_Struct(self, Money, our );
	Data_Get_Struct(value, Money, other );

	if (TYPE(self) != TYPE(value)){
		return Qfalse;
	}
	if ( our->dollars == other->dollars && our->cents == other->cents )
		return Qtrue;
	else
		return Qfalse;
}


static VALUE
Money_lt( self, value )
VALUE self;
VALUE value;
{
	if ( ! rb_obj_is_kind_of(value, rb_cMoney ) ){
		return Qfalse;
	}
	Money *our,*other;
	Data_Get_Struct(self, Money, our );
	Data_Get_Struct(value, Money, other );
	//printf("lt: %i.%i < %i.%i\n", our->dollars , our->cents, other->dollars , other->cents );
	if ( (our->dollars < other->dollars ) || ( our->dollars == other->dollars && our->cents < other->cents ) ){
		return Qtrue;
	} else {
		return Qfalse;
	}
}


static VALUE
Money_lte( self, value )
VALUE self;
VALUE value;
{
	if ( ! rb_obj_is_kind_of(value, rb_cMoney ) ){
		return Qfalse;
	}
	Money *our,*other;
	Data_Get_Struct(self, Money, our );
	Data_Get_Struct(value, Money, other );

	if ( (our->dollars < other->dollars ) || ( our->dollars == other->dollars && our->cents <= other->cents ) ){
		return Qtrue;
	} else {
		return Qfalse;
	}
}

static VALUE
Money_gt( self, value )
VALUE self;
VALUE value;
{
	if ( ! rb_obj_is_kind_of(value, rb_cMoney ) ){
		return Qfalse;
	}
	return Money_lt( value, self );
}

static VALUE
Money_gte( self, value )
VALUE self;
VALUE value;
{
	if ( ! rb_obj_is_kind_of(value, rb_cMoney ) ){
		return Qfalse;
	}
	return Money_lte( value, self );
}

void
Init_Money(){
	rb_cMoney = rb_define_class("Money", rb_cObject );

	rb_define_singleton_method(rb_cMoney, "new", Money_new, -1);
	rb_define_method(rb_cMoney, "initialize", Money_init, -1);

	rb_define_method(rb_cMoney, "to_s", Money_to_s, 0);
	rb_define_method(rb_cMoney, "<=>",  Money_cmp, 1);
	rb_define_method(rb_cMoney, "eql?", Money_eql, 1);
	rb_define_method(rb_cMoney, "==",   Money_eql, 1);

	rb_define_method(rb_cMoney, ">",  Money_gt, 1);
	rb_define_method(rb_cMoney, ">=", Money_gte, 1);
	rb_define_method(rb_cMoney, "<",  Money_lt, 1);
	rb_define_method(rb_cMoney, "<=", Money_lte, 1);


	rb_define_method(rb_cMoney, "+", Money_plus, 1);
	rb_define_method(rb_cMoney, "-", Money_minus, 1);
	rb_define_method(rb_cMoney, "*", Money_mult, 1);
	rb_define_method(rb_cMoney, "/", Money_div, 1);
	rb_define_method(rb_cMoney, "discount!", Money_disc, 1);
	rb_define_method(rb_cMoney, "discount", Money_disc_ret, 1);
	rb_define_method(rb_cMoney, "zero?", Money_zero, 0);
}





