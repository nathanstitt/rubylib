
require 'mkmf'

create_makefile("Money")

`perl -pi -e "s/gcc/g\+\+/g" Makefile`
