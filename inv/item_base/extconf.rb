
require 'mkmf'

#CC="g++"
#LDSHARED = "g++ -shared "

dir_config('pgsql')

if have_func("socket") or have_func("cygwin32_socket")
  have_func("hsterror")
  unless have_func("gethostname")
    have_func("uname")
  end
  if ENV["SOCKS_SERVER"]  # test if SOCKSsocket needed
    if have_library("socks", "Rconnect")
      $CFLAGS+="-DSOCKS"
    end
  end
  incdir = ENV["POSTGRES_INCLUDE"]
  incdir ||= with_config("pgsql-include-dir")
  if incdir
    $CFLAGS += "-I#{incdir}"
    puts "Using PostgreSQL include directory: #{incdir}"
  end
  libdir = ENV["POSTGRES_LIB"]
  libdir ||= with_config("pgsql-lib-dir")
  if libdir
    $LDFLAGS += "-L#{libdir} "
    puts "Using PostgreSQL lib directory: #{libdir}"
  end
  if have_library("pq", "PQsetdbLogin")
    have_func("PQsetClientEncoding")
    have_func("pg_encoding_to_char")
    have_func("PQescapeString")
    create_makefile("ItemBase")
  else
    puts "Could not find PostgreSQL libraries: Makefile not created"    
  end
end

puts "Don't forget to edit the makefile and change all occurances of gcc to g++"
