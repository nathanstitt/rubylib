#!/usr/bin/ruby

require "benchmark"
include Benchmark


require 'postgres'


pghost = nil
pgport = nil
pgoptions = nil
pgtty = nil
dbname = "nas"

conn = PGconn.connect(pghost,pgport,pgoptions,pgtty,dbname)

conn.exec( 'create sequence test_seq');
conn.exec( 'create table test ( id int default nextval(\'test_seq\'),test1 numeric, test2 text,test3 int )');




n = 3000

bm do |x|
    x.report("                       insert: ")  { 
	for i in 1..n
	    conn.exec( 'insert into test( test1,test2,test3 ) values ( ' + ( i / 0.31 ).to_s + ',\'a\','+i.to_s+')')
	end 
    }

    x.report("      select w/out type check: "){  
	for i in 1..n
	    res = conn.exec( 'select test.test1, test.test2, test.test3 from test where id = ' + rand(n).to_s )
	    if res.result.size == 1
		nColumns = res.num_tuples
		if nColumns > 0
		    for i in 0..nColumns-1
			for i in 0..res.num_tuples-1
			    
			end
		    end
		end
	    end
	end
    }

    x.report("      select  with type check: "){
	for i in 1..n
	    res = conn.exec( 'select test.test1, test.test2, test.test3 from test where id = ' + rand(n).to_s )
	    if res.result.size == 1
		nColumns = res.num_tuples
		if nColumns > 0
		    for i in 0..nColumns-1
			for i in 0..res.num_tuples-1
			    res.type( i )
			end
		    end
		end
	    end
	end
    }

    x.report("      select w/out type check: "){  
	for i in 1..n
	    res = conn.exec( 'select test.test1, test.test2, test.test3 from test where id = ' + rand(n).to_s )
	    if res.result.size == 1
		nColumns = res.num_tuples
		if nColumns > 0
		    for i in 0..nColumns-1
			for i in 0..res.num_tuples-1
			    
			end
		    end
		end
	    end
	end
    }

    x.report("      select  with type check: "){
	for i in 1..n
	    res = conn.exec( 'select test.test1, test.test2, test.test3 from test where id = ' + rand(n).to_s )
	    if res.result.size == 1
		nColumns = res.num_tuples
		if nColumns > 0
		    for i in 0..nColumns-1
			for i in 0..res.num_tuples-1
			    res.type( i )
			end
		    end
		end
	    end
	end
    }
end





conn.exec( 'drop table test' )
conn.exec( 'drop  sequence test_seq')
