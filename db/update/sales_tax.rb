#!/usr/bin/ruby

require 'nas/db/update'

module NAS
class DB
module Update


    class SalesTax < Master


	FILES = Array.new
	
	def rename_dbf_columns
	    RENAME_COLS
	end

	def initialize
	    super
	end

	def files
	    FILES
	end

	def export

	end


	def sql
	    yield 'make temp', 'create table tax_tmp ( zip int, rate numeric, def boolean, state text )'
	    File.open( NAS::LocalConfig::TAX_UPDATE_FILE ) do | file |
		file.each_line do | line |
		    default= 'Y' == line[61..61]
		    yield [ 'insert' , "insert into tax_tmp ( zip, rate,def,state ) values ( #{line[0...5]}, #{line[107...115]}, '#{default}','#{line[59...60]} )" ]
		end
	    end
	    yield 'make index', 'create index tax_tmp_indx1 on tax_tmp(zip)'
	    yield 'clear tax_rates','delete from tax_rates'
	    yield 'move over', "INSERT into tax_rates ( select a.zip, a.rate, a.state from tax_tmp a where ( select count(*) from tax_tmp b where a.zip = b.zip ) = 1 or a.def = 't' )"
	    yield 'drop temp', 'drop table tax_tmp'
	end

    end # class SalesTax
    


end # module Update
end # class DB
end # module NAS



if __FILE__ == $0
    cu = NAS::DB::Update::SalesTax.new
    cu.do( :custom_sql ) { | success,msg | 
	puts msg if ! success
    }
end
