#!/usr/bin/ruby

require 'nas/xbase/XBase'
require 'test/unit'

class Money_test < Test::Unit::TestCase


    def setup 
	@d = XBase.new( '/home/nas/sbt/ARINVT01.DBF' )
    end
    
     def test_size
 	i = 0
 	@d.each_row do | row |
 	    i+=1 
	     row.each{ |fld | puts fld if fld.is_a? Time }
	     break if i > 100
 	end
# 	assert_equal( @d.size, i )
     end

    def test_rows
	i=0
 	@d.each_field{ | type,field |
# 	    puts type + ': ' + field
 	    i+=1
 	}
    end

    def test_seek
	@d.record=23
    end

    def test_update
	@d.record=3
#	@d[9]='MONF'
    end

end

if __FILE__ == $0

end
