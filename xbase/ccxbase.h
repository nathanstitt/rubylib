/* -*- Mode: C++; tab-width: 8; indent-tabs-mode: t; c-basic-offset: 8 -*- */
/*
 * $Id$ 
 * Copyright (C) 2002 Nathan Stitt  
 * See file COPYING for use and distribution permission.
 */


#ifndef __CCXBASE_H_
#define __CCXBASE_H_

#include <string>

class xbXBase;
class xbDbf;

struct DBF {
	DBF( const char *file );
	~DBF();
	xbDbf * operator->() const;
	int err;
	xbXBase *x;
	xbDbf *d;
	static const char* error_msg( int err );
};


#endif // __CCXBASE_H_
