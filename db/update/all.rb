#!/usr/bin/ruby

require 'nas/db/update'
require 'nas/db/update/tables'
require 'nas/db/update/customers'
require 'nas/db/update/skus'
require 'optparse'

module NAS
class DB
module Update


    class All

	def do

	    objs = Array[ Tables.new, Customers.new, SKUS.new ]

	    objs.each{  | obj |	obj.do{ | res | yield res } }

	end
	
    end # class All

end # module Update
end # class DB
end # module NAS



if __FILE__ == $0
    quiet = false

    ARGV.options do |q|p
	q.def_option('--help', 'show this message') { puts q; puts ARGV; exit(0) }
	q.def_option('--quiet','only display error messages'){ quiet = true }
	q.parse!
    end or exit(1)

    all = NAS::DB::Update::All.new

    if quiet
	all.do { | success,msg | 
	    puts msg if ! success
	}
    else
	all.do { | success,msg | 
	    puts msg
	}
    end

end
