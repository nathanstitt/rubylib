#!/bin/sh



rbmake () {
	echo -----------------------
	echo Now Building $1
	echo -----------------------
	cd $1
	ruby extconf.rb
	make clean all
	cd -
}


rbmake dbtables
rbmake money
rbmake payment/credit_card/
rbmake payment/credit_card/charge/
rbmake inv/item_base
rbmake display_pole 
rbmake xbase

cd util
gcc -o scale-prog scale.c
cd ..