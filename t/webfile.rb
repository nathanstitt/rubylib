require 'webfile'


class WebFile_test < Test::Unit::TestCaes

    def test_file_type
	res = DB.instance.exec( 'select id,name from file_type limit 1' )

	id = res.getvalue( 0,0 )
	name = res.getvalue( 0,1 )



    end





end
