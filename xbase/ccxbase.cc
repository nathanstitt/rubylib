/* -*- Mode: C++; tab-width: 8; indent-tabs-mode: t; c-basic-offset: 8 -*- */
/*
 * $Id$ 
 * Copyright (C) 2002 Nathan Stitt  
 * See file COPYING for use and distribution permission.
 */


#include "ccxbase.h"
#include <xbase/xbase.h>
#include <iostream>


DBF::DBF( const char *file ) :
	x( new xbXBase ),
	d( new xbDbf( x ) )
{
	err=d->OpenDatabase( file );
}


DBF::~DBF(){
	d->CloseDatabase();
	delete d;
	delete x;
}


xbDbf *
DBF::operator->() const{
	return d;
}


const char*
DBF::error_msg( int err ){
	switch( err ){
	case XB_NO_ERROR:
		return "No error";
	case XB_LOCK_FAILED:
		return "Couldn't lock file";
	case XB_NOT_OPEN:
		return "File is not open";
	case XB_INVALID_RECORD:
		return "Invalid record number";
	case XB_SEEK_ERROR:
		return "Error seeking file";
	case XB_WRITE_ERROR:
		return "Error writing to file";
	case XB_OPEN_ERROR:
		return "File Not Open Error";
	default:
		return "unkown error";
	}
}
