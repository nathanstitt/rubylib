#!/usr/bin/ruby

require 'nas/db/update'
require 'nas/db/update/tables'
require 'nas/db/update/customers'
require 'nas/db/update/skus'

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
    all = NAS::DB::Update::All.new
    all.do { | success,msg | 
	puts msg
    }
end
