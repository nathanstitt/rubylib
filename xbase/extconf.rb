
require 'mkmf'




 if have_library("xbase", "")
     create_makefile("XBase")
     `perl -pi -e "s/gcc/g\+\+/g" Makefile`
  else
    puts "Could not find XBase libraries: Makefile not created"    
  end

