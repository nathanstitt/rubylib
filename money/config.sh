#!/bin/sh

rm Money.so
rm money.o

ruby extconf.rb
#--with-pgsql-include-dir=/usr/include/postgresql --with-pgsql-lib-dir=/usr/lib/

perl -pi -e "s/gcc/g\+\+/g" Makefile
